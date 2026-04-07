import Foundation
import MLKitMarkdownTranslator

public enum MLKitMarkdownTranslatorAdapterFactory {
    /// Linux-safe scaffold until the Pod-backed ML Kit adapter is wired in the macOS workspace.
    public static func makeTranslator() -> MLKitMarkdownTranslator {
        MLKitMarkdownTranslator(engine: AdapterStubTranslationEngine())
    }
}

private struct AdapterStubTranslationEngine: TranslationEngine {
    func translate(source: String, options: MarkdownTranslationOptions) async throws -> TranslationResult {
        let translatedText = "[adapter-stub \(options.sourceLanguage)->\(options.targetLanguage)]\n\(source)"
        let timing = TranslationTimingReport(processingDuration: 0, processingMode: .astTokenStream)
        return TranslationResult(
            translatedText: translatedText,
            originalText: source,
            mode: .astTokenStream,
            timing: timing
        )
    }

    func explain(source: String, options: MarkdownTranslationOptions) async throws -> ExplainMarkdownResult {
        ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
    }
}
