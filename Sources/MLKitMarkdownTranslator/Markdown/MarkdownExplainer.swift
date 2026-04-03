import Foundation

public struct MarkdownExplainer {
    public static func explain(markdown: String, options: MarkdownTranslationOptions) -> ExplainMarkdownResult {
        let normalizedMarkdown = markdown.trimmingCharacters(in: .whitespacesAndNewlines)
        let tokens = extractTokens(from: normalizedMarkdown)
        let chunks = buildChunks(from: tokens, fallbackText: normalizedMarkdown, options: options)
        let protectedSegments = extractProtectedSegments(from: normalizedMarkdown)

        return ExplainMarkdownResult(
            preparedMarkdown: normalizedMarkdown,
            mode: .astTokenStream,
            timing: TranslationTimingReport(processingDuration: 0),
            tokens: tokens,
            chunks: chunks,
            protectedSegments: protectedSegments
        )
    }

    private static func extractTokens(from markdown: String) -> [ExplainToken] {
        guard !markdown.isEmpty else {
            return [ExplainToken(id: "T1", text: "", type: .structural)]
        }

        let words = markdown
            .split { $0.isWhitespace || $0.isNewline }
            .map(String.init)

        guard !words.isEmpty else {
            return [ExplainToken(id: "T1", text: markdown, type: .structural)]
        }

        return words.enumerated().map { index, word in
            ExplainToken(id: "T\(index + 1)", text: word, type: .translatable)
        }
    }

    private static func buildChunks(from tokens: [ExplainToken], fallbackText: String, options: MarkdownTranslationOptions) -> [ExplainChunk] {
        _ = options
        guard !tokens.isEmpty else {
            return [ExplainChunk(id: "C1", tokenIDs: [], text: fallbackText)]
        }

        let tokenIDs = tokens.map { $0.id }
        let chunkText = tokens.map { $0.text }.joined(separator: " ")
        let chunkID = "C1"

        return [ExplainChunk(id: chunkID, tokenIDs: tokenIDs, text: chunkText)]
    }

    private static func extractProtectedSegments(from markdown: String) -> [ExplainProtectedSegment] {
        // Placeholder logic: no protected segments yet
        return []
    }
}
