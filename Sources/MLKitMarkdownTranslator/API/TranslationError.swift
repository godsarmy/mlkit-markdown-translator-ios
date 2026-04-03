import Foundation

public enum TranslationErrorCode: String, Error {
    case invalidOptions
    case invalidLanguage
    case modelNotDownloaded
    case modelUnavailable
    case engineFailure
    case translatorClosed
    case translationInFlight
}

public struct TranslationError: Error, Equatable {
    public let code: TranslationErrorCode
    public let description: String

    public init(code: TranslationErrorCode, description: String) {
        self.code = code
        self.description = description
    }
}
