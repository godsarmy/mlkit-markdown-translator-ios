import Foundation
import MLKitMarkdownTranslator

struct NormalizedLanguagePair: Hashable, CustomStringConvertible {
    let source: String
    let target: String

    var description: String {
        "\(source)->\(target)"
    }
}

struct LanguageTagNormalizer {
    func normalizedPair(options: MarkdownTranslationOptions) throws -> NormalizedLanguagePair {
        let source = try normalize(tag: options.sourceLanguage)
        let target = try normalize(tag: options.targetLanguage)
        return NormalizedLanguagePair(source: source, target: target)
    }

    func normalize(tag: String) throws -> String {
        let trimmed = tag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw MLKitAdapterError.invalidLanguageTag(tag: tag)
        }

        let separators = CharacterSet(charactersIn: "-_")
        let segments = trimmed
            .split { character in
                guard let scalar = character.unicodeScalars.first else {
                    return false
                }
                return separators.contains(scalar)
            }
            .map { String($0) }
            .filter { !$0.isEmpty }

        guard let language = segments.first else {
            throw MLKitAdapterError.invalidLanguageTag(tag: tag)
        }

        let normalizedSegments = [language.lowercased()] + segments.dropFirst()
        return normalizedSegments.joined(separator: "-")
    }
}
