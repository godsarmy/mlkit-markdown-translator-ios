import Foundation
import MLKitMarkdownTranslator

enum MLKitAdapterError: Error {
    case invalidLanguageTag(tag: String)
    case modelNotDownloaded(pair: NormalizedLanguagePair)
    case engineFailure(reason: String)
}

struct AdapterErrorMapper {
    static func translationError(from error: Error, fallback: String? = nil) -> TranslationError {
        if let adapterError = error as? MLKitAdapterError {
            switch adapterError {
            case .invalidLanguageTag(let tag):
                return TranslationError(
                    code: .invalidLanguage,
                    description: "Invalid language tag provided: \(tag)"
                )
            case .modelNotDownloaded(let pair):
                return TranslationError(
                    code: .modelNotDownloaded,
                    description: "Model not downloaded for \(pair.description)"
                )
            case .engineFailure(let reason):
                return TranslationError(
                    code: .engineFailure,
                    description: reason
                )
            }
        }

        return TranslationError(
            code: .engineFailure,
            description: fallback ?? String(describing: error)
        )
    }
}
