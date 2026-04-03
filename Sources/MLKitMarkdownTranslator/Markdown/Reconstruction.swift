import Foundation

/// Utility helpers that can reconstruct markdown from token streams, optionally applying translations.
public enum MarkdownReconstructor {
    /// Reconstructs markdown from tokens while optionally applying translations for translatable segments.
    /// - Parameters:
    ///   - tokens: The token stream to serialize.
    ///   - translations: Optional map of token IDs to translated text.
    /// - Returns: The reconstructed markdown string.
    public static func reconstruct(tokens: [Token], translations: [TokenID: String]? = nil) -> String {
        return tokens.map { token in
            if let translations = translations, token.kind == .translatable, let translated = translations[token.id] {
                return translated
            }
            return token.text
        }.joined()
    }
}
