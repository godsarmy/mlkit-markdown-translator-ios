import Foundation
import MLKitMarkdownTranslator

import protocol MLKitMarkdownTranslator.ModelManager

#if !SWIFT_PACKAGE
  import MLKitCommon
  import MLKitTranslate
#endif

public final class MLKitAdapterModelManager: ModelManager {
  private let normalizer: LanguageTagNormalizer
  private let registry = ModelRegistry()

  public init() {
    self.normalizer = LanguageTagNormalizer()
  }

  init(normalizer: LanguageTagNormalizer) {
    self.normalizer = normalizer
  }

  public func isModelDownloaded(options: MarkdownTranslationOptions) -> Bool {
    guard let pair = try? normalizer.normalizedPair(options: options) else {
      return false
    }

    #if !SWIFT_PACKAGE
      guard let languages = try? translateLanguages(for: pair) else { return false }
      return [languages.source, languages.target].allSatisfy { language in
        language == .english
          || MLKitCommon.ModelManager.modelManager().isModelDownloaded(remoteModel(for: language))
      }
    #else
      return registry.contains(pair)
    #endif
  }

  public func downloadModel(options: MarkdownTranslationOptions) async throws {
    let pair = try normalizer.normalizedPair(options: options)

    #if !SWIFT_PACKAGE
      let languages = try translateLanguages(for: pair)
      guard languages.source != languages.target else { return }
      let conditions = ModelDownloadConditions(
        allowsCellularAccess: false,
        allowsBackgroundDownloading: true)
      let translator = Translator.translator(
        options: TranslatorOptions(
          sourceLanguage: languages.source, targetLanguage: languages.target))
      do {
        try await withCheckedThrowingContinuation {
          (continuation: CheckedContinuation<Void, Error>) in
          translator.downloadModelIfNeeded(with: conditions) { error in
            if let error {
              continuation.resume(throwing: error)
            } else {
              continuation.resume()
            }
          }
        }
      } catch {
        throw AdapterErrorMapper.translationError(from: error)
      }
    #else
      registry.insert(pair)
    #endif
  }

  public func deleteModel(options: MarkdownTranslationOptions) async throws {
    let pair = try normalizer.normalizedPair(options: options)

    #if !SWIFT_PACKAGE
      let languages = try translateLanguages(for: pair)
      guard languages.target != .english else { return }
      do {
        try await delete(model: remoteModel(for: languages.target))
      } catch {
        throw AdapterErrorMapper.translationError(from: error)
      }
    #else
      registry.remove(pair)
    #endif
  }

  internal func downloadedPairCount() -> Int {
    registry.count()
  }

  #if !SWIFT_PACKAGE
    private func translateLanguages(for pair: NormalizedLanguagePair) throws
      -> (source: TranslateLanguage, target: TranslateLanguage)
    {
      guard let source = nativeTranslateLanguage(pair.source) else {
        throw AdapterErrorMapper.translationError(
          from: MLKitAdapterError.invalidLanguageTag(tag: pair.source))
      }
      guard let target = nativeTranslateLanguage(pair.target) else {
        throw AdapterErrorMapper.translationError(
          from: MLKitAdapterError.invalidLanguageTag(tag: pair.target))
      }
      return (source, target)
    }

    private func remoteModel(for language: TranslateLanguage) -> TranslateRemoteModel {
      TranslateRemoteModel.translateRemoteModel(language: language)
    }

    private func delete(model: TranslateRemoteModel) async throws {
      try await withCheckedThrowingContinuation {
        (continuation: CheckedContinuation<Void, Error>) in
        MLKitCommon.ModelManager.modelManager().deleteDownloadedModel(model) { error in
          if let error {
            continuation.resume(throwing: error)
          } else {
            continuation.resume()
          }
        }
      }
    }
  #endif
}

private final class ModelRegistry {
  private let lock = NSLock()
  private var pairs: Set<NormalizedLanguagePair> = []

  func contains(_ pair: NormalizedLanguagePair) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return pairs.contains(pair)
  }

  func insert(_ pair: NormalizedLanguagePair) {
    lock.lock()
    defer { lock.unlock() }
    pairs.insert(pair)
  }

  func remove(_ pair: NormalizedLanguagePair) {
    lock.lock()
    defer { lock.unlock() }
    pairs.remove(pair)
  }

  func count() -> Int {
    lock.lock()
    defer { lock.unlock() }
    return pairs.count
  }
}
