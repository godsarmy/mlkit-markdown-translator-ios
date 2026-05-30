import Foundation

/// A lightweight utility used to normalize incoming markdown before tokenization.
public enum MarkdownPreprocessor {
  /// Returns a normalized markdown string that uses LF-only line endings.
  /// - Parameter markdown: The raw markdown input that may contain CRLF line endings.
  /// - Returns: The markdown text with CRLF sequences normalized to LF while leaving other characters untouched.
  public static func normalizeLineEndings(_ markdown: String) -> String {
    return markdown.replacingOccurrences(of: "\r\n", with: "\n")
  }

  public static func normalizeCustomBlockTags(_ markdown: String) -> String {
    guard
      let regex = try? NSRegularExpression(
        pattern: #"^\s*:::[^\n]*$"#, options: [.anchorsMatchLines])
    else {
      return markdown
    }
    let fullRange = NSRange(markdown.startIndex..., in: markdown)
    return regex.stringByReplacingMatches(
      in: markdown, options: [], range: fullRange, withTemplate: ":::")
  }
}
