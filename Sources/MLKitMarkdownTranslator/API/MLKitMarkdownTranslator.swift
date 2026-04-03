import Foundation

public actor MLKitMarkdownTranslator {
    public let engine: TranslationEngine

    public init(engine: TranslationEngine) {
        self.engine = engine
    }

    public func translateMarkdown(
        _ markdown: String,
        options: MarkdownTranslationOptions = .init(sourceLanguage: "en", targetLanguage: "es")
    ) async throws -> TranslationResult {
        try options.validate()

        if options.sourceLanguage == options.targetLanguage {
            return TranslationResult(
                translatedText: markdown,
                originalText: markdown,
                mode: .astTokenStream,
                timing: TranslationTimingReport(processingDuration: 0)
            )
        }

        return try await engine.translate(source: markdown, options: options)
    }

    public func explainMarkdown(
        _ markdown: String,
        options: MarkdownTranslationOptions
    ) async throws -> ExplainMarkdownResult {
        try options.validate()
        return try await engine.explain(source: markdown, options: options)
    }
}
