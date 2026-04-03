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

    public init(processingDuration: TimeInterval) {
        self.processingDuration = processingDuration
    }
}

public enum ProcessingMode: String, Equatable {
    case astTokenStream
    case regexFallback
}

public struct ExplainMarkdownResult: Equatable {
    public let preparedMarkdown: String
    public let mode: ProcessingMode
    public let timing: TranslationTimingReport?

    public init(
        preparedMarkdown: String,
        mode: ProcessingMode,
        timing: TranslationTimingReport? = nil
    ) {
        self.preparedMarkdown = preparedMarkdown
        self.mode = mode
        self.timing = timing
    }
}
