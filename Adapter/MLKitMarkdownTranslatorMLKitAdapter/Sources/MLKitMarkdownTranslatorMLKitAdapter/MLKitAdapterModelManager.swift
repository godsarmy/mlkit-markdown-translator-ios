import Foundation
import MLKitMarkdownTranslator

#if canImport(MLKit)
  import MLKit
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

        #if canImport(MLKit)
          guard let model = translateRemoteModel(languageCode: pair.target) else {
            return false
          }

          return MLKit.ModelManager.modelManager().isModelDownloaded(model)
        #else
        return registry.contains(pair)
        #endif
    }

    public func downloadModel(options: MarkdownTranslationOptions) async throws {
        let pair = try normalizer.normalizedPair(options: options)

        #if canImport(MLKit)
          guard let sourceLanguage = translateLanguage(languageCode: pair.source) else {
            throw MLKitAdapterError.invalidLanguageTag(tag: pair.source)
          }
          guard let targetLanguage = translateLanguage(languageCode: pair.target) else {
            throw MLKitAdapterError.invalidLanguageTag(tag: pair.target)
          }

          let conditions = ModelDownloadConditions(
            allowsCellularAccess: false,
            allowsBackgroundDownloading: true
          )

          try await download(
            sourceLanguage: sourceLanguage,
            targetLanguage: targetLanguage,
            conditions: conditions
          )
        #else
        registry.insert(pair)
        #endif
    }

    public func deleteModel(options: MarkdownTranslationOptions) async throws {
        let pair = try normalizer.normalizedPair(options: options)

        #if canImport(MLKit)
          guard let model = translateRemoteModel(languageCode: pair.target) else {
            throw MLKitAdapterError.invalidLanguageTag(tag: pair.target)
          }

          try await delete(model: model)
        #else
        registry.remove(pair)
        #endif
    }

    internal func downloadedPairCount() -> Int {
        registry.count()
    }

    #if canImport(MLKit)
      private func translateLanguage(languageCode: String) -> TranslateLanguage? {
        TranslateLanguage.fromLanguageTag(languageCode)
      }

      private func translateRemoteModel(languageCode: String) -> TranslateRemoteModel? {
        guard let language = translateLanguage(languageCode: languageCode) else { return nil }
        return TranslateRemoteModel.translateRemoteModel(language: language)
      }

      private func download(
        sourceLanguage: TranslateLanguage,
        targetLanguage: TranslateLanguage,
        conditions: ModelDownloadConditions
      ) async throws {
        try await withCheckedThrowingContinuation { continuation in
          let options = TranslatorOptions(sourceLanguage: sourceLanguage, targetLanguage: targetLanguage)
          let translator = Translator.translator(options: options)
          translator.downloadModelIfNeeded(with: conditions) { error in
            if let error {
              continuation.resume(throwing: error)
            } else {
              continuation.resume()
            }
          }
        }
      }

      private func delete(model: TranslateRemoteModel) async throws {
        try await withCheckedThrowingContinuation { continuation in
          MLKit.ModelManager.modelManager().deleteDownloadedModel(model) { error in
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
        lock.lock(); defer { lock.unlock() }
        return pairs.contains(pair)
    }

    func insert(_ pair: NormalizedLanguagePair) {
        lock.lock(); defer { lock.unlock() }
        pairs.insert(pair)
    }

    func remove(_ pair: NormalizedLanguagePair) {
        lock.lock(); defer { lock.unlock() }
        pairs.remove(pair)
    }

    func count() -> Int {
        lock.lock(); defer { lock.unlock() }
        return pairs.count
    }
}
