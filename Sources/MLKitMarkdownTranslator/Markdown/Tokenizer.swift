import Foundation
import Markdown

/// Responsible for splitting markdown text into a deterministic stream of tokens.
public final class MarkdownTokenizer {
  public init() {}

  /// Splits the provided markdown string into tokens, applying preprocessing before parsing.
  public func tokenize(
    _ markdown: String,
    options: MarkdownTranslationOptions = .init(sourceLanguage: "en", targetLanguage: "es")
  ) -> [Token] {
    let normalized = MarkdownPreprocessor.normalizeLineEndings(markdown)
    let document = Document(parsing: normalized)
    let lineIndex = UTF8LineIndex(normalized)
    var collector = ASTSpanCollector(source: normalized, lineIndex: lineIndex, options: options)
    let spans = collector.visit(document)
    return TokenStreamBuilder(source: normalized, spans: spans, options: options).build()
  }
}

private enum ASTSpanKind {
  case translatable
  case protected
}

private struct ASTSpan {
  let kind: ASTSpanKind
  let range: Range<Int>
}

private struct ASTSpanCollector: MarkupVisitor {
  typealias Result = [ASTSpan]

  let source: String
  let lineIndex: UTF8LineIndex
  let options: MarkdownTranslationOptions

  mutating func defaultVisit(_ markup: Markup) -> [ASTSpan] {
    var spans: [ASTSpan] = []
    for child in markup.children {
      spans.append(contentsOf: visit(child))
    }
    return spans
  }

  mutating func visitText(_ text: Text) -> [ASTSpan] {
    span(kind: .translatable, range: text.range)
  }

  mutating func visitInlineCode(_ inlineCode: InlineCode) -> [ASTSpan] {
    span(kind: .protected, range: inlineCode.range)
  }

  mutating func visitCodeBlock(_ codeBlock: CodeBlock) -> [ASTSpan] {
    span(kind: .protected, range: codeBlock.range)
  }

  mutating func visitInlineHTML(_ inlineHTML: InlineHTML) -> [ASTSpan] {
    span(kind: .protected, range: inlineHTML.range)
  }

  mutating func visitHTMLBlock(_ htmlBlock: HTMLBlock) -> [ASTSpan] {
    span(kind: .protected, range: htmlBlock.range)
  }

  mutating func visitLink(_ link: Link) -> [ASTSpan] {
    var spans = defaultVisit(link)
    if options.protectAutolinks, isAutolink(link), let range = link.range {
      spans.append(contentsOf: span(kind: .protected, range: range))
    }
    return spans
  }

  private func isAutolink(_ link: Link) -> Bool {
    guard link.childCount == 1,
      let destination = link.destination,
      let text = link.child(at: 0) as? Text
    else {
      return false
    }
    return text.string == destination
  }

  private func span(kind: ASTSpanKind, range: SourceRange?) -> [ASTSpan] {
    guard let range else {
      return []
    }
    return [ASTSpan(kind: kind, range: lineIndex.absoluteUTF8Range(of: range))]
  }
}

private struct TokenStreamBuilder {
  let source: String
  let spans: [ASTSpan]
  let options: MarkdownTranslationOptions

  func build() -> [Token] {
    let normalizedSpans = mergeSortedSpans(spans + escapedMarkdownSpans())
    var boundaries = Set<Int>()
    boundaries.insert(0)
    boundaries.insert(source.utf8.count)
    for span in normalizedSpans {
      boundaries.insert(span.range.lowerBound)
      boundaries.insert(span.range.upperBound)
    }

    let sortedBoundaries = boundaries.sorted()
    var builder = TokenBuilder()
    for index in 0..<(sortedBoundaries.count - 1) {
      let start = sortedBoundaries[index]
      let end = sortedBoundaries[index + 1]
      guard end > start, let text = source.substring(utf8Offsets: start..<end) else {
        continue
      }
      builder.append(kind: tokenKind(for: start..<end, spans: normalizedSpans), text: text)
    }
    return builder.tokens
  }

  private func tokenKind(for range: Range<Int>, spans: [ASTSpan]) -> TokenKind {
    if spans.contains(where: { $0.kind == .protected && range.isCovered(by: $0.range) }) {
      return .protected
    }
    if spans.contains(where: { $0.kind == .translatable && range.isCovered(by: $0.range) }) {
      return .translatable
    }
    return .structural
  }

  private func escapedMarkdownSpans() -> [ASTSpan] {
    let protectedCharacters = Set(escapedCharacters)
    let bytes = Array(source.utf8)
    var result: [ASTSpan] = []
    var index = 0
    while index < bytes.count - 1 {
      if bytes[index] == UInt8(ascii: "\\"),
        let scalar = UnicodeScalar(Int(bytes[index + 1])),
        protectedCharacters.contains(Character(scalar))
      {
        result.append(ASTSpan(kind: .protected, range: index..<(index + 2)))
        index += 2
      } else {
        index += 1
      }
    }
    return result
  }

  private var escapedCharacters: [Character] {
    Array(options.escapedMarkdownCharactersToProtect)
  }

  private func mergeSortedSpans(_ spans: [ASTSpan]) -> [ASTSpan] {
    let sorted = spans.sorted {
      if $0.range.lowerBound == $1.range.lowerBound {
        return $0.range.upperBound < $1.range.upperBound
      }
      return $0.range.lowerBound < $1.range.lowerBound
    }

    var merged: [ASTSpan] = []
    for span in sorted {
      if let previous = merged.last,
        previous.kind == span.kind,
        previous.range.upperBound >= span.range.lowerBound
      {
        merged[merged.count - 1] = ASTSpan(
          kind: previous.kind,
          range: previous.range.lowerBound..<max(previous.range.upperBound, span.range.upperBound))
      } else {
        merged.append(span)
      }
    }
    return merged
  }
}

private struct UTF8LineIndex {
  let source: String
  let lineStarts: [String.UTF8View.Index]

  init(_ source: String) {
    self.source = source
    var starts = [source.utf8.startIndex]
    var index = source.utf8.startIndex
    while index < source.utf8.endIndex {
      if source.utf8[index] == 0x0A {
        starts.append(source.utf8.index(after: index))
      }
      index = source.utf8.index(after: index)
    }
    self.lineStarts = starts
  }

  func absoluteUTF8Range(of range: SourceRange) -> Range<Int> {
    absoluteUTF8Offset(of: range.lowerBound)..<inclusiveUpperUTF8Offset(of: range.upperBound)
  }

  private func absoluteUTF8Offset(of location: SourceLocation) -> Int {
    let lineStart = lineStarts[max(location.line - 1, 0)]
    let index = source.utf8.index(lineStart, offsetBy: location.column - 1)
    return source.utf8.distance(from: source.utf8.startIndex, to: index)
  }

  private func inclusiveUpperUTF8Offset(of location: SourceLocation) -> Int {
    min(absoluteUTF8Offset(of: location) + 1, source.utf8.count)
  }
}

private struct TokenBuilder {
  private let idGenerator = TokenIDGenerator()
  private(set) var tokens: [Token] = []

  mutating func append(kind: TokenKind, text: String) {
    guard !text.isEmpty else {
      return
    }

    if let previous = tokens.last,
      previous.kind == kind
    {
      let merged = Token(
        id: previous.id,
        kind: previous.kind,
        text: previous.text + text,
        order: previous.order
      )
      tokens[tokens.count - 1] = merged
      return
    }

    let id = kind == .translatable ? idGenerator.nextTokenID() : TokenID(rawValue: "")
    let token = Token(id: id, kind: kind, text: text, order: tokens.count + 1)
    tokens.append(token)
  }
}

extension Range where Bound == Int {
  fileprivate func isCovered(by other: Range<Int>) -> Bool {
    lowerBound >= other.lowerBound && upperBound <= other.upperBound
  }
}

extension String {
  fileprivate func substring(utf8Offsets range: Range<Int>) -> String? {
    guard
      let start = utf8.index(utf8.startIndex, offsetBy: range.lowerBound, limitedBy: utf8.endIndex),
      let end = utf8.index(utf8.startIndex, offsetBy: range.upperBound, limitedBy: utf8.endIndex),
      let stringStart = String.Index(start, within: self),
      let stringEnd = String.Index(end, within: self)
    else {
      return nil
    }
    return String(self[stringStart..<stringEnd])
  }
}
