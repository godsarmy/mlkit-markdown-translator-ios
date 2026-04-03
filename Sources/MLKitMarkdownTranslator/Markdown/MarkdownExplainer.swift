import Foundation

public struct MarkdownExplainer {
    public static func explain(markdown: String, options: MarkdownTranslationOptions, forceRegexFallback: Bool = false) -> ExplainMarkdownResult {
        let preparation = MarkdownPreparation.prepare(markdown: markdown, options: options, forceRegexFallback: forceRegexFallback)
        let tokens = preparation.tokens.map { token in
            ExplainToken(
                id: token.id.rawValue,
                text: token.text,
                type: explainTokenType(from: token.kind)
            )
        }
        let chunks = preparation.chunks.map { chunk in
            ExplainChunk(
                id: chunk.id,
                tokenIDs: chunk.tokenIDs.map { $0.rawValue },
                text: chunk.payload
            )
        }

        let timing = TranslationTimingReport(
            processingDuration: 0,
            processingMode: preparation.processingMode,
            chunkCount: preparation.processingMode == .astTokenStream ? preparation.chunks.count : nil,
            recoveryCount: preparation.processingMode == .astTokenStream && preparation.markerCollisionDetected ? 1 : nil,
            parseFailureCount: preparation.processingMode == .astTokenStream && preparation.markerCollisionDetected ? 1 : nil
        )

        return ExplainMarkdownResult(
            preparedMarkdown: preparation.preparedMarkdown,
            mode: preparation.processingMode,
            timing: timing,
            tokens: tokens,
            chunks: chunks,
            protectedSegments: preparation.protectedSegments
        )
    }

    private static func explainTokenType(from kind: TokenKind) -> ExplainTokenType {
        switch kind {
        case .translatable:
            return .translatable
        case .protected:
            return .protected
        case .structural:
            return .structural
        }
    }
}
