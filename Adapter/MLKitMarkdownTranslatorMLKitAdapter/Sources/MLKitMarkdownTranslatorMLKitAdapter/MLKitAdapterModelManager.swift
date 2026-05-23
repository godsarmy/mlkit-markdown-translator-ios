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
        let model = TranslateRemoteModel.translateRemoteModel(language: targetLanguage)
        if MLKit.ModelManager.modelManager().isModelDownloaded(model) {
          return
        }

        try await withCheckedThrowingContinuation { continuation in
          let completion = DownloadCompletion(continuation: continuation, expectedModel: model)
          completion.successObserver = NotificationCenter.default.addObserver(
            forName: .mlkitModelDownloadDidSucceed,
            object: nil,
            queue: .main
          ) { notification in
            completion.completeIfMatching(notification: notification, error: nil)
          }
          completion.failureObserver = NotificationCenter.default.addObserver(
            forName: .mlkitModelDownloadDidFail,
            object: nil,
            queue: .main
          ) { notification in
            let error = notification.userInfo?[ModelDownloadUserInfoKey.error.rawValue] as? Error
            completion.completeIfMatching(notification: notification, error: error)
          }

          _ = MLKit.ModelManager.modelManager().download(model, conditions: conditions)
        }
      }

      private final class DownloadCompletion {
        let continuation: CheckedContinuation<Void, Error>
        let expectedModel: TranslateRemoteModel
        var successObserver: NSObjectProtocol?
        var failureObserver: NSObjectProtocol?

        private let lock = NSLock()
        private var completed = false

        init(continuation: CheckedContinuation<Void, Error>, expectedModel: TranslateRemoteModel) {
          self.continuation = continuation
          self.expectedModel = expectedModel
        }

        func completeIfMatching(notification: Notification, error: Error?) {
          guard
            let model = notification.userInfo?[ModelDownloadUserInfoKey.remoteModel.rawValue]
              as? TranslateRemoteModel,
            model == expectedModel
          else {
            return
          }

          lock.lock()
          guard !completed else {
            lock.unlock()
            return
          }
          completed = true
          lock.unlock()

          if let successObserver {
            NotificationCenter.default.removeObserver(successObserver)
          }
          if let failureObserver {
            NotificationCenter.default.removeObserver(failureObserver)
          }

          if let error {
            continuation.resume(throwing: error)
          } else {
            continuation.resume()
          }
        }

        deinit {
          if let successObserver {
            NotificationCenter.default.removeObserver(successObserver)
          }
          if let failureObserver {
            NotificationCenter.default.removeObserver(failureObserver)
          }
        }
      }

      private func downloadWithTranslatorFallback(
        sourceLanguage: TranslateLanguage,
        targetLanguage: TranslateLanguage,
        conditions: ModelDownloadConditions
      ) async throws {
        try await withCheckedThrowingContinuation { continuation in
          let options = TranslatorOptions(sourceLanguage: sourceLanguage, targetLanguage: targetLanguage)
          Translator.translator(options: options).downloadModelIfNeeded(with: conditions) { error in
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
