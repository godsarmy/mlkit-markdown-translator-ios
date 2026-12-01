import MLKitMarkdownTranslator

import protocol MLKitMarkdownTranslator.ModelManager

#if !SWIFT_PACKAGE
  import MLKitTranslate
#endif

public final class MLKitTranslationEngine: TranslationEngine {
  private let modelManager: ModelManager
  private let normalizer: LanguageTagNormalizer
  private let translatorCache = TranslatorCache()

  public init(modelManager: ModelManager) {
    self.modelManager = modelManager
    self.normalizer = LanguageTagNormalizer()
  }

  internal init(modelManager: ModelManager, normalizer: LanguageTagNormalizer) {
    self.modelManager = modelManager
    self.normalizer = normalizer
  }

  public func translate(source: String, options: MarkdownTranslationOptions) async throws
    -> TranslationResult
  {
    do {
      return try await translateInternal(source: source, options: options)
    } catch {
      throw AdapterErrorMapper.translationError(from: error, fallback: "ML Kit translation failed")
    }
  }

  public func explain(source: String, options: MarkdownTranslationOptions) async throws
    -> ExplainMarkdownResult
  {
    do {
      _ = try normalizedPair(from: options)
      return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
    } catch {
      throw AdapterErrorMapper.translationError(from: error, fallback: "ML Kit explain failed")
    }
  }

  #if SWIFT_PACKAGE
    internal func translatorCacheCount() async -> Int {
      await translatorCache.count()
    }
  #endif

  private func translateInternal(source: String, options: MarkdownTranslationOptions) async throws
    -> TranslationResult
  {
    let pair = try normalizedPair(from: options)
    #if SWIFT_PACKAGE
      await translatorCache.register(pair)
    #endif

    if pair.source == pair.target {
      return shortCircuitResult(source: source)
    }

    guard modelManager.isModelDownloaded(options: options) else {
      throw MLKitAdapterError.modelNotDownloaded(pair: pair)
    }

    #if SWIFT_PACKAGE
      let translatedText = "[mlkit-adapter-stub \(pair.source)->\(pair.target)]\n\(source)"
    #else
      let translatedText = try await translateWithMLKit(source: source, pair: pair)
    #endif
    let timing = TranslationTimingReport(processingDuration: 0, processingMode: .astTokenStream)

    return TranslationResult(
      translatedText: translatedText,
      originalText: source,
      mode: .astTokenStream,
      timing: timing
    )
  }

  private func shortCircuitResult(source: String) -> TranslationResult {
    TranslationResult(
      translatedText: source,
      originalText: source,
      mode: .astTokenStream,
      timing: TranslationTimingReport(processingDuration: 0, processingMode: .astTokenStream)
    )
  }

  private func normalizedPair(from options: MarkdownTranslationOptions) throws
    -> NormalizedLanguagePair
  {
    try normalizer.normalizedPair(options: options)
  }

  #if !SWIFT_PACKAGE
    private func translateWithMLKit(source: String, pair: NormalizedLanguagePair) async throws
      -> String
    {
      let translator = try await translatorCache.translator(for: pair)

      return try await withCheckedThrowingContinuation { continuation in
        translator.translate(source) { translatedText, error in
          if let error {
            continuation.resume(throwing: error)
          } else if let translatedText {
            continuation.resume(returning: translatedText)
          } else {
            continuation.resume(
              throwing: MLKitAdapterError.engineFailure(reason: "ML Kit returned no translation")
            )
          }
        }
      }
    }
  #endif
}

private actor TranslatorCache {
  #if SWIFT_PACKAGE
    private var pairs: Set<NormalizedLanguagePair> = []

    func register(_ pair: NormalizedLanguagePair) {
      pairs.insert(pair)
    }

    func count() -> Int {
      pairs.count
    }
  #else
    private var cached: (pair: NormalizedLanguagePair, translator: Translator)?

    func translator(for pair: NormalizedLanguagePair) throws -> Translator {
      if let cached, cached.pair == pair {
        return cached.translator
      }
      guard let source = nativeTranslateLanguage(pair.source) else {
        throw MLKitAdapterError.invalidLanguageTag(tag: pair.source)
      }
      guard let target = nativeTranslateLanguage(pair.target) else {
        throw MLKitAdapterError.invalidLanguageTag(tag: pair.target)
      }
      let translator = Translator.translator(
        options: TranslatorOptions(sourceLanguage: source, targetLanguage: target))
      cached = (pair, translator)
      return translator
    }
  #endif
}

#if !SWIFT_PACKAGE
  func nativeTranslateLanguage(_ tag: String) -> TranslateLanguage? {
    let code = tag.split(separator: "-").first.map(String.init) ?? tag
    let language = TranslateLanguage(rawValue: code)
    return TranslateLanguage.allLanguages().contains(language) ? language : nil
  }
#endif
