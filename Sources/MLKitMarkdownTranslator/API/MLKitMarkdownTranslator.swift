import Foundation

public actor MLKitMarkdownTranslator {
    public let engine: TranslationEngine
    public let modelManager: ModelManager?

    private enum State {
        case open
        case closed
    }

    private var state: State = .open
    private var inFlightTranslationCount = 0

    public init(engine: TranslationEngine, modelManager: ModelManager? = nil) {
        self.engine = engine
        self.modelManager = modelManager
    }

    public func close() {
        state = .closed
    }

    public func translateMarkdown(
        _ markdown: String,
        options: MarkdownTranslationOptions = .init(sourceLanguage: "en", targetLanguage: "es"),
        forceRegexFallback: Bool = false
    ) async throws -> TranslationResult {
        try ensureOpen()
        try options.validate()

        if options.sourceLanguage == options.targetLanguage {
            return TranslationResult(
                translatedText: markdown,
                originalText: markdown,
                mode: .astTokenStream,
                timing: TranslationTimingReport(processingDuration: 0)
            )
        }

        if let manager = modelManager, !manager.isModelDownloaded(options: options) {
            throw TranslationError(
                code: .modelNotDownloaded,
                description: "Model not downloaded for \(options.sourceLanguage)->\(options.targetLanguage)"
            )
        }

        inFlightTranslationCount += 1
        defer { inFlightTranslationCount -= 1 }

        let start = Date()
        let preparation = MarkdownPreparation.prepare(
            markdown: markdown,
            options: options,
            forceRegexFallback: forceRegexFallback
        )

        switch preparation.processingMode {
        case .regexFallback:
            let engineResult = try await engine.translate(source: preparation.preparedMarkdown, options: options)
            let restored = RegexFallbackProtection.restore(
                processedMarkdown: engineResult.translatedText,
                placeholders: preparation.fallbackPlaceholders
            )
            let timing = TranslationTimingReport(
                processingDuration: Date().timeIntervalSince(start),
                processingMode: .regexFallback,
                chunkCount: 0,
                recoveryCount: 0,
                parseFailureCount: 0
            )
            return TranslationResult(
                translatedText: restored,
                originalText: markdown,
                mode: .regexFallback,
                timing: timing
            )

        case .astTokenStream:
            var translations: [TokenID: String] = [:]
            let tokenLookup = Dictionary(uniqueKeysWithValues: preparation.tokens.map { ($0.id, $0) })
            var parseFailureCount = 0
            var recoveryCount = 0

            for chunk in preparation.chunks {
                let chunkResult = try await engine.translate(source: chunk.payload, options: options)
                let parseResult = MarkerParser.parse(
                    chunk: chunk,
                    translatedText: chunkResult.translatedText,
                    markerWrapper: options.tokenMarkerWrapper
                )

                if parseResult.fallbackMode == .none {
                    translations.merge(parseResult.translations) { _, new in new }
                    continue
                }

                parseFailureCount += 1
                recoveryCount += 1
                for tokenID in chunk.tokenIDs {
                    guard let token = tokenLookup[tokenID] else {
                        continue
                    }
                    let tokenResult = try await engine.translate(source: token.text, options: options)
                    translations[tokenID] = tokenResult.translatedText
                }
            }

            let reconstructed = MarkdownReconstructor.reconstruct(tokens: preparation.tokens, translations: translations)
            let timing = TranslationTimingReport(
                processingDuration: Date().timeIntervalSince(start),
                processingMode: .astTokenStream,
                chunkCount: preparation.chunks.count,
                recoveryCount: recoveryCount,
                parseFailureCount: parseFailureCount
            )
            return TranslationResult(
                translatedText: reconstructed,
                originalText: markdown,
                mode: .astTokenStream,
                timing: timing
            )
        }
    }

    public func explainMarkdown(
        _ markdown: String,
        options: MarkdownTranslationOptions
    ) async throws -> ExplainMarkdownResult {
        try ensureOpen()
        try options.validate()
        return MarkdownExplainer.explain(markdown: markdown, options: options)
    }

    public func downloadModel(for options: MarkdownTranslationOptions) async throws {
        try ensureOpen()
        try options.validate()
        try ensureNoTranslationInFlight()
        let manager = try requireModelManager()
        try await manager.downloadModel(options: options)
    }

    public func deleteModel(for options: MarkdownTranslationOptions) async throws {
        try ensureOpen()
        try options.validate()
        try ensureNoTranslationInFlight()
        let manager = try requireModelManager()
        try await manager.deleteModel(options: options)
    }

    public func isModelDownloaded(for options: MarkdownTranslationOptions) throws -> Bool {
        try ensureOpen()
        try options.validate()
        let manager = try requireModelManager()
        return manager.isModelDownloaded(options: options)
    }

    private func requireModelManager() throws -> ModelManager {
        guard let manager = modelManager else {
            throw TranslationError(
                code: .modelUnavailable,
                description: "Model manager is not configured"
            )
        }

        return manager
    }

    private func ensureOpen() throws {
        guard state == .open else {
            throw TranslationError(
                code: .translatorClosed,
                description: "Translator has been closed"
            )
        }
    }

    private func ensureNoTranslationInFlight() throws {
        guard inFlightTranslationCount == 0 else {
            throw TranslationError(
                code: .translationInFlight,
                description: "Model download/delete cannot run while translation is in progress"
            )
        }
    }
}
