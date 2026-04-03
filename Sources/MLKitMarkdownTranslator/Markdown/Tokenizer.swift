import Foundation

/// Responsible for splitting markdown text into a deterministic stream of tokens.
public final class MarkdownTokenizer {
    public init() {}

    /// Splits the provided markdown string into tokens, applying preprocessing before parsing.
    public func tokenize(_ markdown: String) -> [Token] {
        let normalized = MarkdownPreprocessor.normalizeLineEndings(markdown)
        let lines = normalized.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var builder = TokenBuilder()
        var inFencedCode = false

        for (index, line) in lines.enumerated() {
            processLine(line, builder: &builder, inFencedCode: &inFencedCode)
            if index < lines.count - 1 {
                builder.append(kind: .structural, text: "\n")
            }
        }

        return builder.tokens
    }

    private func processLine(_ line: String, builder: inout TokenBuilder, inFencedCode: inout Bool) {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        let isFenceLine = trimmed.hasPrefix("```")

        if isFenceLine {
            builder.append(kind: .protected, text: line)
            inFencedCode.toggle()
            return
        }

        if inFencedCode {
            builder.append(kind: .protected, text: line)
            return
        }

        var remainder = line
        remainder = consumeBlockquotePrefix(from: remainder, builder: &builder)
        remainder = consumeHeadingPrefix(from: remainder, builder: &builder)
        remainder = consumeListPrefix(from: remainder, builder: &builder)

        if !remainder.isEmpty {
            tokenizeInlineText(remainder, builder: &builder)
        }
    }

    private func consumeBlockquotePrefix(from line: String, builder: inout TokenBuilder) -> String {
        var index = line.startIndex
        var structuralRangeEnd = index
        var seen = false

        while structuralRangeEnd < line.endIndex {
            let character = line[structuralRangeEnd]
            if character == ">" {
                seen = true
                structuralRangeEnd = line.index(after: structuralRangeEnd)
                if structuralRangeEnd < line.endIndex, line[structuralRangeEnd].isWhitespace {
                    structuralRangeEnd = line.index(after: structuralRangeEnd)
                }
            } else {
                break
            }
            index = structuralRangeEnd
        }

        if seen {
            let prefix = String(line[line.startIndex..<index])
            builder.append(kind: .structural, text: prefix)
            return String(line[index...])
        }

        return line
    }

    private func consumeHeadingPrefix(from line: String, builder: inout TokenBuilder) -> String {
        var index = line.startIndex
        var marker = ""
        while index < line.endIndex, line[index] == "#", marker.count < 6 {
            marker.append("#")
            index = line.index(after: index)
        }

        if marker.isEmpty {
            return line
        }

        var trailingWhitespace = ""
        while index < line.endIndex, line[index].isWhitespace {
            trailingWhitespace.append(line[index])
            index = line.index(after: index)
        }

        let prefix = marker + trailingWhitespace
        builder.append(kind: .structural, text: prefix)
        return String(line[index...])
    }

    private func consumeListPrefix(from line: String, builder: inout TokenBuilder) -> String {
        var index = line.startIndex
        var structural = ""

        while index < line.endIndex, line[index].isWhitespace {
            structural.append(line[index])
            index = line.index(after: index)
        }

        guard index < line.endIndex, ["-", "+", "*"].contains(line[index]) else {
            return line
        }

        structural.append(line[index])
        index = line.index(after: index)

        if index < line.endIndex, line[index].isWhitespace {
            structural.append(line[index])
            index = line.index(after: index)
        }

        builder.append(kind: .structural, text: structural)
        return String(line[index...])
    }

    private func tokenizeInlineText(_ text: String, builder: inout TokenBuilder) {
        var current = ""
        var index = text.startIndex
        var inInlineCode = false

        while index < text.endIndex {
            let character = text[index]
            if character == "`" {
                if inInlineCode {
                    current.append(character)
                    builder.append(kind: .protected, text: current)
                    current = ""
                    inInlineCode = false
                    index = text.index(after: index)
                } else {
                    if !current.isEmpty {
                        tokenizeTranslatableSegment(current, builder: &builder)
                        current = ""
                    }
                    inInlineCode = true
                    current.append(character)
                    index = text.index(after: index)
                }
            } else {
                current.append(character)
                index = text.index(after: index)
            }
        }

        guard !current.isEmpty else {
            return
        }

        if inInlineCode {
            builder.append(kind: .protected, text: current)
        } else {
            tokenizeTranslatableSegment(current, builder: &builder)
        }
    }

    private func tokenizeTranslatableSegment(_ text: String, builder: inout TokenBuilder) {
        var index = text.startIndex
        var buffer = ""

        func flushBuffer() {
            if !buffer.isEmpty {
                builder.append(kind: .translatable, text: buffer)
                buffer = ""
            }
        }

        while index < text.endIndex {
            let character = text[index]
            if character == "[" {
                if let link = parseLink(from: text, start: index) {
                    flushBuffer()
                    builder.append(kind: .structural, text: "[")
                    builder.append(kind: .translatable, text: link.label)
                    builder.append(kind: .structural, text: "]")
                    builder.append(kind: .structural, text: "(")
                    builder.append(kind: .protected, text: link.url)
                    builder.append(kind: .structural, text: ")")
                    index = link.endIndex
                    continue
                }
            }

            buffer.append(character)
            index = text.index(after: index)
        }

        flushBuffer()
    }

    private func parseLink(from text: String, start: String.Index) -> (label: String, url: String, endIndex: String.Index)? {
        guard text[start] == "[" else {
            return nil
        }

        guard let closingBracket = text[start...].firstIndex(of: "]") else {
            return nil
        }

        let labelRange = text.index(after: start)..<closingBracket
        let afterBracket = text.index(after: closingBracket)
        guard afterBracket < text.endIndex, text[afterBracket] == "(" else {
            return nil
        }

        let urlStart = text.index(after: afterBracket)
        guard let closingParen = text[urlStart...].firstIndex(of: ")") else {
            return nil
        }

        let urlRange = urlStart..<closingParen
        let endIndex = text.index(after: closingParen)
        let label = String(text[labelRange])
        let url = String(text[urlRange])
        return (label: label, url: url, endIndex: endIndex)
    }
}

private struct TokenBuilder {
    private let idGenerator = TokenIDGenerator()
    private(set) var tokens: [Token] = []

    mutating func append(kind: TokenKind, text: String) {
        guard !text.isEmpty else {
            return
        }
        let id = idGenerator.nextTokenID()
        let token = Token(id: id, kind: kind, text: text, order: idGenerator.lastOrder)
        tokens.append(token)
    }
}
