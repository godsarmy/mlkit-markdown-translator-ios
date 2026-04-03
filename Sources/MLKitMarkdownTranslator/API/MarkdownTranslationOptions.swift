import Foundation

public struct MarkdownTranslationOptions: Equatable {
    public let sourceLanguage: String
    public let targetLanguage: String
    public let maxCharsPerChunk: Int
    public let tokenMarkerWrapper: String

    public init(
        sourceLanguage: String,
        targetLanguage: String,
        maxCharsPerChunk: Int = 400,
        tokenMarkerWrapper: String = "@@"
    ) {
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.maxCharsPerChunk = maxCharsPerChunk
        self.tokenMarkerWrapper = tokenMarkerWrapper
    }

    public func validate() throws {
        if maxCharsPerChunk <= 0 {
            throw TranslationError(
                code: .invalidOptions,
                description: "maxCharsPerChunk must be greater than zero"
            )
        }

        if tokenMarkerWrapper.isEmpty {
            throw TranslationError(
                code: .invalidOptions,
                description: "tokenMarkerWrapper cannot be empty"
            )
        }

        if sourceLanguage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw TranslationError(
                code: .invalidLanguage,
                description: "sourceLanguage must be provided"
            )
        }

        if targetLanguage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw TranslationError(
                code: .invalidLanguage,
                description: "targetLanguage must be provided"
            )
        }
    }
}
