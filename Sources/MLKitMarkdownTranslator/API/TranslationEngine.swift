import Foundation

public protocol TranslationEngine {
  func translate(source: String, options: MarkdownTranslationOptions) async throws
    -> TranslationResult
  func explain(source: String, options: MarkdownTranslationOptions) async throws
    -> ExplainMarkdownResult
}
