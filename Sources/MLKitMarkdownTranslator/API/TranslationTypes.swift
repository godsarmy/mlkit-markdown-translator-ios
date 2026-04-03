import Foundation

public struct TranslationResult: Equatable {
    public let translatedText: String
    public let originalText: String
    public let mode: ProcessingMode
    public let timing: TranslationTimingReport?

    public init(
        translatedText: String,
        originalText: String,
        mode: ProcessingMode,
        timing: TranslationTimingReport?
    ) {
        self.translatedText = translatedText
        self.originalText = originalText
        self.mode = mode
        self.timing = timing
    }
}

public struct TranslationTimingReport: Equatable {
    public let processingDuration: TimeInterval
    public let processingMode: ProcessingMode?
    public let chunkCount: Int?
    public let recoveryCount: Int?
    public let parseFailureCount: Int?

    public init(
        processingDuration: TimeInterval,
        processingMode: ProcessingMode? = nil,
        chunkCount: Int? = nil,
        recoveryCount: Int? = nil,
        parseFailureCount: Int? = nil
    ) {
        self.processingDuration = processingDuration
        self.processingMode = processingMode
        self.chunkCount = chunkCount
        self.recoveryCount = recoveryCount
        self.parseFailureCount = parseFailureCount
    }
}

public enum ProcessingMode: String, Equatable {
    case astTokenStream
    case regexFallback
}

public enum ExplainTokenType: String, Equatable {
    case translatable
    case protected
    case structural
}

public struct ExplainToken: Equatable {
    public let id: String
    public let text: String
    public let type: ExplainTokenType

    public init(id: String, text: String, type: ExplainTokenType) {
        self.id = id
        self.text = text
        self.type = type
    }
}

public struct ExplainChunk: Equatable {
    public let id: String
    public let tokenIDs: [String]
    public let text: String

    public init(id: String, tokenIDs: [String], text: String) {
        self.id = id
        self.tokenIDs = tokenIDs
        self.text = text
    }
}

public struct ExplainProtectedSegment: Equatable {
    public let id: String
    public let text: String
    public let reason: String

    public init(id: String, text: String, reason: String) {
        self.id = id
        self.text = text
        self.reason = reason
    }
}

public struct ExplainMarkdownResult: Equatable {
    public let preparedMarkdown: String
    public let mode: ProcessingMode
    public let timing: TranslationTimingReport?
    public let tokens: [ExplainToken]
    public let chunks: [ExplainChunk]
    public let protectedSegments: [ExplainProtectedSegment]

    public init(
        preparedMarkdown: String,
        mode: ProcessingMode,
        timing: TranslationTimingReport? = nil,
        tokens: [ExplainToken] = [],
        chunks: [ExplainChunk] = [],
        protectedSegments: [ExplainProtectedSegment] = []
    ) {
        self.preparedMarkdown = preparedMarkdown
        self.mode = mode
        self.timing = timing
        self.tokens = tokens
        self.chunks = chunks
        self.protectedSegments = protectedSegments
    }
}
