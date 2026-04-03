import Foundation

public struct MarkdownExplainer {
    public static func explain(markdown: String, options: MarkdownTranslationOptions) -> ExplainMarkdownResult {
        let preparation = MarkdownPreparation.prepare(markdown: markdown, options: options)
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
            processingMode: .astTokenStream,
            chunkCount: preparation.chunks.count,
            recoveryCount: preparation.markerCollisionDetected ? 1 : 0,
            parseFailureCount: preparation.markerCollisionDetected ? 1 : 0
        )

        return ExplainMarkdownResult(
            preparedMarkdown: preparation.preparedMarkdown,
            mode: .astTokenStream,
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
