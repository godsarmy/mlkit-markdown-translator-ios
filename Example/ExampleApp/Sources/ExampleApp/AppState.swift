import Foundation
import MLKitMarkdownTranslator
import MLKitMarkdownTranslatorMLKitAdapter
import SwiftUI

@MainActor
final class AppState: ObservableObject {
  struct Language: Identifiable, Hashable {
    let code: String
    let name: String

    var id: String { code }
    var displayName: String { "\(name) (\(code))" }
  }

  struct ModelStatus: Identifiable, Hashable {
    let source: Language
    let target: Language
    var isDownloaded: Bool

    var id: String { "\(source.code)-\(target.code)" }
    var title: String { "\(source.name) → \(target.name)" }
  }

  static let supportedLanguages: [Language] = [
    Language(code: "en", name: "English"),
    Language(code: "es", name: "Spanish"),
    Language(code: "fr", name: "French"),
    Language(code: "de", name: "German"),
    Language(code: "it", name: "Italian"),
    Language(code: "ja", name: "Japanese"),
    Language(code: "ko", name: "Korean"),
    Language(code: "pt", name: "Portuguese"),
    Language(code: "zh", name: "Chinese"),
  ]

  @Published var sourceMarkdown = SampleMarkdown.document
  @Published var translatedMarkdown = ""
  @Published var selectedSampleID = SampleMarkdown.samples[0].id
  @Published var sourceLanguage = AppState.supportedLanguages[0]
  @Published var targetLanguage = AppState.supportedLanguages[1]
  @Published var maxCharsPerChunk = 400
  @Published var tokenMarkerWrapper = "@@"
  @Published var preserveNewlines = true
  @Published var preserveListPrefixes = true
  @Published var preserveBlockquotes = true
  @Published var normalizeCustomBlockTags = true
  @Published var protectAutolinks = true
  @Published var enableRegexFallbackProtection = true
  @Published var preserveWhitespaceAroundProtectedSegments = true
  @Published var escapedMarkdownCharactersToProtect = "\\`*[]()#+-.!|>"
  @Published var translateTimeoutMs = 0
  @Published var forceRegexFallback = false
  @Published var showsRenderedMarkdown = false
  @Published var isWorking = false
  @Published var statusMessage: String?
  @Published var errorMessage: String?
  @Published var explainResult: ExplainMarkdownResult?
  @Published var modelStatuses: [ModelStatus] = []
  @Published private(set) var downloadedLanguageCodes: Set<String> = ["en"]

  private let translator = MLKitMarkdownTranslatorAdapterFactory.makeTranslator()

  init() {
    modelStatuses = Self.defaultModelStatuses(
      languages: Self.supportedLanguages,
      source: sourceLanguage,
      target: targetLanguage
    )
  }

  var options: MarkdownTranslationOptions {
    MarkdownTranslationOptions(
      sourceLanguage: sourceLanguage.code,
      targetLanguage: targetLanguage.code,
      maxCharsPerChunk: maxCharsPerChunk,
      tokenMarkerWrapper: tokenMarkerWrapper,
      preserveNewlines: preserveNewlines,
      preserveListPrefixes: preserveListPrefixes,
      preserveBlockquotes: preserveBlockquotes,
      normalizeCustomBlockTags: normalizeCustomBlockTags,
      protectAutolinks: protectAutolinks,
      enableRegexFallbackProtection: enableRegexFallbackProtection,
      preserveWhitespaceAroundProtectedSegments: preserveWhitespaceAroundProtectedSegments,
      escapedMarkdownCharactersToProtect: escapedMarkdownCharactersToProtect
    )
  }

  var selectedModelStatus: ModelStatus? {
    modelStatuses.first { $0.source == sourceLanguage && $0.target == targetLanguage }
  }

  var builtInModelLanguage: Language {
    Self.supportedLanguages[0]
  }

  var availableModelLanguages: [Language] {
    Self.supportedLanguages.filter { language in
      language != builtInModelLanguage && !downloadedLanguageCodes.contains(language.code)
    }
  }

  var downloadedModelLanguages: [Language] {
    let downloaded = Self.supportedLanguages.filter { language in
      downloadedLanguageCodes.contains(language.code)
    }

    return downloaded.sorted { $0.code < $1.code }
  }

  var languageSelectionOptions: [Language] {
    downloadedModelLanguages
  }

  var selectedSampleTitle: String {
    SampleMarkdown.samples.first { $0.id == selectedSampleID }?.title ?? "Samples"
  }

  func translate() async {
    await runWork(status: "Translation complete") {
      let result = try await translator.translateMarkdown(
        sourceMarkdown,
        options: options,
        forceRegexFallback: forceRegexFallback
      )
      translatedMarkdown = result.translatedText
    }
  }

  func explain() async {
    await runWork(status: "Markdown explanation updated") {
      explainResult = try await translator.explainMarkdown(sourceMarkdown, options: options)
    }
  }

  func downloadSelectedModel() async {
    await downloadModel(source: sourceLanguage, target: targetLanguage)
  }

  func downloadLanguageModel(_ language: Language) async {
    guard language != builtInModelLanguage else {
      statusMessage = "English is built in"
      return
    }

    await downloadModel(source: builtInModelLanguage, target: language)
  }

  func deleteLanguageModel(_ language: Language) async {
    guard language != builtInModelLanguage else {
      errorMessage = "English is built in and cannot be deleted"
      return
    }

    await deleteModel(source: builtInModelLanguage, target: language)
  }

  func downloadModel(source: Language, target: Language) async {
    await runWork(status: "Model marked as downloaded") {
      let modelOptions = options(source: source, target: target)
      try await translator.downloadModel(for: modelOptions)
      await refreshModelStatus(source: source, target: target)
      downloadedLanguageCodes.insert(target.code)
      syncLanguageSelectionsToDownloadedModels()
    }
  }

  func deleteModel(source: Language, target: Language) async {
    await runWork(status: "Model deleted") {
      let modelOptions = options(source: source, target: target)
      try await translator.deleteModel(for: modelOptions)
      await refreshModelStatus(source: source, target: target)
      if target != builtInModelLanguage {
        downloadedLanguageCodes.remove(target.code)
      }
      syncLanguageSelectionsToDownloadedModels()
    }
  }

  func refreshAllModelStatuses() async {
    var refreshedDownloadedCodes: Set<String> = [builtInModelLanguage.code]

    for status in modelStatuses {
      await refreshModelStatus(source: status.source, target: status.target)
    }

    for language in Self.supportedLanguages where language != builtInModelLanguage {
      let downloaded =
        (try? await translator.isModelDownloaded(
          for: options(source: builtInModelLanguage, target: language)
        )) ?? false
      if downloaded {
        refreshedDownloadedCodes.insert(language.code)
      }
    }

    downloadedLanguageCodes = refreshedDownloadedCodes
    syncLanguageSelectionsToDownloadedModels()
  }

  func useSampleMarkdown() {
    loadSample(id: selectedSampleID)
  }

  func loadSample(id: String) {
    selectedSampleID = id
    guard let sample = SampleMarkdown.samples.first(where: { $0.id == id }) else {
      return
    }

    sourceMarkdown = SampleMarkdown.markdown(id: sample.id)
    statusMessage = "Loaded sample: \(sample.title)"
  }

  func swapLanguages() {
    let oldSource = sourceLanguage
    sourceLanguage = targetLanguage
    targetLanguage = oldSource
    Task { await refreshAllModelStatuses() }
  }

  private func runWork(status: String, operation: () async throws -> Void) async {
    isWorking = true
    errorMessage = nil
    statusMessage = nil
    defer { isWorking = false }

    do {
      try await operation()
      statusMessage = status
    } catch let error as TranslationError {
      errorMessage = error.description
    } catch {
      errorMessage = error.localizedDescription
    }
  }

  private func refreshModelStatus(source: Language, target: Language) async {
    let downloaded =
      (try? await translator.isModelDownloaded(for: options(source: source, target: target)))
      ?? false
    guard
      let index = modelStatuses.firstIndex(where: { $0.source == source && $0.target == target })
    else {
      modelStatuses.append(ModelStatus(source: source, target: target, isDownloaded: downloaded))
      return
    }

    modelStatuses[index].isDownloaded = downloaded
  }

  private func options(source: Language, target: Language) -> MarkdownTranslationOptions {
    MarkdownTranslationOptions(
      sourceLanguage: source.code,
      targetLanguage: target.code,
      maxCharsPerChunk: maxCharsPerChunk,
      tokenMarkerWrapper: tokenMarkerWrapper,
      preserveNewlines: preserveNewlines,
      preserveListPrefixes: preserveListPrefixes,
      preserveBlockquotes: preserveBlockquotes,
      normalizeCustomBlockTags: normalizeCustomBlockTags,
      protectAutolinks: protectAutolinks,
      enableRegexFallbackProtection: enableRegexFallbackProtection,
      preserveWhitespaceAroundProtectedSegments: preserveWhitespaceAroundProtectedSegments,
      escapedMarkdownCharactersToProtect: escapedMarkdownCharactersToProtect
    )
  }

  private func syncLanguageSelectionsToDownloadedModels() {
    let options = languageSelectionOptions
    guard let fallback = options.first else {
      return
    }

    if !options.contains(sourceLanguage) {
      sourceLanguage = fallback
    }

    if !options.contains(targetLanguage) {
      targetLanguage = fallback
    }
  }

  private static func defaultModelStatuses(
    languages: [Language],
    source: Language,
    target: Language
  ) -> [ModelStatus] {
    var pairs = [
      ModelStatus(source: source, target: target, isDownloaded: false),
      ModelStatus(source: target, target: source, isDownloaded: false),
    ]

    for language in languages where language != source {
      let pair = ModelStatus(source: source, target: language, isDownloaded: false)
      if !pairs.contains(where: { $0.id == pair.id }) {
        pairs.append(pair)
      }
    }

    return pairs
  }
}
