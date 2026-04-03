import Foundation

public actor MLKitMarkdownTranslator {
    public let engine: TranslationEngine
    public let modelManager: ModelManager?

    public init(engine: TranslationEngine, modelManager: ModelManager? = nil) {
        self.engine = engine
        self.modelManager = modelManager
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

        if let manager = modelManager, !manager.isModelDownloaded(options: options) {
            throw TranslationError(
                code: .modelNotDownloaded,
                description: "Model not downloaded for \(options.sourceLanguage)->\(options.targetLanguage)"
            )
        }

        return try await engine.translate(source: markdown, options: options)
    }

    public func explainMarkdown(
        _ markdown: String,
        options: MarkdownTranslationOptions
    ) async throws -> ExplainMarkdownResult {
        try options.validate()
        return MarkdownExplainer.explain(markdown: markdown, options: options)
    }

    public func downloadModel(for options: MarkdownTranslationOptions) async throws {
        try options.validate()
        let manager = try requireModelManager()
        try await manager.downloadModel(options: options)
    }

    public func deleteModel(for options: MarkdownTranslationOptions) async throws {
        try options.validate()
        let manager = try requireModelManager()
        try await manager.deleteModel(options: options)
    }

    public func isModelDownloaded(for options: MarkdownTranslationOptions) throws -> Bool {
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
}
