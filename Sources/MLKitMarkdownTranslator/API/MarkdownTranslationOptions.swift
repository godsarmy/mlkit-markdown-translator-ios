import Foundation

public struct MarkdownTranslationOptions: Equatable {
  public let sourceLanguage: String
  public let targetLanguage: String
  public let maxCharsPerChunk: Int
  public let tokenMarkerWrapper: String
  public let preserveNewlines: Bool
  public let preserveListPrefixes: Bool
  public let preserveBlockquotes: Bool
  public let normalizeCustomBlockTags: Bool
  public let protectAutolinks: Bool
  public let enableRegexFallbackProtection: Bool
  public let preserveWhitespaceAroundProtectedSegments: Bool
  public let escapedMarkdownCharactersToProtect: String

  public init(
    sourceLanguage: String,
    targetLanguage: String,
    maxCharsPerChunk: Int = 400,
    tokenMarkerWrapper: String = "@@",
    preserveNewlines: Bool = true,
    preserveListPrefixes: Bool = true,
    preserveBlockquotes: Bool = true,
    normalizeCustomBlockTags: Bool = true,
    protectAutolinks: Bool = true,
    enableRegexFallbackProtection: Bool = true,
    preserveWhitespaceAroundProtectedSegments: Bool = true,
    escapedMarkdownCharactersToProtect: String = "\\`*[]()#+-.!|>"
  ) {
    self.sourceLanguage = sourceLanguage
    self.targetLanguage = targetLanguage
    self.maxCharsPerChunk = maxCharsPerChunk
    self.tokenMarkerWrapper = tokenMarkerWrapper
    self.preserveNewlines = preserveNewlines
    self.preserveListPrefixes = preserveListPrefixes
    self.preserveBlockquotes = preserveBlockquotes
    self.normalizeCustomBlockTags = normalizeCustomBlockTags
    self.protectAutolinks = protectAutolinks
    self.enableRegexFallbackProtection = enableRegexFallbackProtection
    self.preserveWhitespaceAroundProtectedSegments = preserveWhitespaceAroundProtectedSegments
    self.escapedMarkdownCharactersToProtect = escapedMarkdownCharactersToProtect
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
