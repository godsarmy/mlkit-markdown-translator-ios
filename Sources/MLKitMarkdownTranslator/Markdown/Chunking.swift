import Foundation

public struct TranslationChunk: Hashable {
    public let id: String
    public let tokenIDs: [TokenID]
    public let payload: String

    public init(id: String, tokenIDs: [TokenID], payload: String) {
        self.id = id
        self.tokenIDs = tokenIDs
        self.payload = payload
    }
}

public struct ChunkingResult {
    public let chunks: [TranslationChunk]
    public let markerCollisionDetected: Bool

    public init(chunks: [TranslationChunk], markerCollisionDetected: Bool) {
        self.chunks = chunks
        self.markerCollisionDetected = markerCollisionDetected
    }
}

public enum MarkerParseIssue: Equatable {
    case missingMarker(tokenID: TokenID)
    case duplicateMarker(tokenID: TokenID)
    case reorderedMarkers(expected: TokenID, found: TokenID)
    case malformedMarker(details: String)
}

public enum MarkerFallbackMode: Equatable {
    case none
    case perToken([TokenID])
}

public struct MarkerParseResult {
    public let translations: [TokenID: String]
    public let issues: [MarkerParseIssue]
    public let fallbackMode: MarkerFallbackMode

    public init(
        translations: [TokenID: String],
        issues: [MarkerParseIssue],
        fallbackMode: MarkerFallbackMode
    ) {
        self.translations = translations
        self.issues = issues
        self.fallbackMode = fallbackMode
    }
}

public struct ChunkingEngine {
    private struct Builder {
        let maxCharsPerChunk: Int
        let markerWrapper: String

        var collectedTokens: [Token] = []
        var currentLength: Int = 0
        var chunks: [TranslationChunk] = []
        var chunkCounter: Int = 0
        var markerCollisionDetected: Bool = false

        init(maxCharsPerChunk: Int, markerWrapper: String) {
            self.maxCharsPerChunk = maxCharsPerChunk
            self.markerWrapper = markerWrapper
        }

        mutating func append(_ token: Token) {
            guard token.kind == .translatable else {
                return
            }

            let marker = Self.markerText(for: token.id, wrapper: markerWrapper)
            let segmentLength = marker.count * 2 + token.text.count
            if !collectedTokens.isEmpty && currentLength + segmentLength > maxCharsPerChunk {
                flushChunk()
            }

            if token.text.contains(markerSignature()) {
                markerCollisionDetected = true
            }

            collectedTokens.append(token)
            currentLength += segmentLength
        }

        mutating func flushIfNeeded(for token: Token) {
            if token.kind == .structural, token.text.contains("\n") {
                flushChunk()
            }
        }

        mutating func finalize() -> ChunkingResult {
            flushChunk()
            return ChunkingResult(chunks: chunks, markerCollisionDetected: markerCollisionDetected)
        }

        private mutating func flushChunk() {
            guard !collectedTokens.isEmpty else {
                return
            }

            chunkCounter += 1
            let chunkID = "C\(chunkCounter)"
            let payload = collectedTokens.map { token -> String in
                let marker = Self.markerText(for: token.id, wrapper: markerWrapper)
                return marker + token.text + marker
            }.joined()
            let chunk = TranslationChunk(
                id: chunkID,
                tokenIDs: collectedTokens.map { $0.id },
                payload: payload
            )
            chunks.append(chunk)
            collectedTokens.removeAll()
            currentLength = 0
        }

        private func markerSignature() -> String {
            return "\(markerWrapper)MLMD_TOKEN_"
        }

        private static func markerText(for tokenID: TokenID, wrapper: String) -> String {
            return wrapper + "MLMD_TOKEN_" + tokenID.rawValue + wrapper
        }
    }

    public static func chunk(tokens: [Token], options: MarkdownTranslationOptions) -> ChunkingResult {
        var builder = Builder(maxCharsPerChunk: options.maxCharsPerChunk, markerWrapper: options.tokenMarkerWrapper)
        for token in tokens {
            if token.kind == .translatable {
                builder.append(token)
            }
            builder.flushIfNeeded(for: token)
        }
        return builder.finalize()
    }
}

public struct MarkerParser {
    private struct MarkerOccurrence {
        let tokenID: TokenID
        let range: Range<String.Index>
    }

    public static func parse(
        chunk: TranslationChunk,
        translatedText: String,
        markerWrapper: String
    ) -> MarkerParseResult {
        let scan = scanMarkers(in: translatedText, wrapper: markerWrapper)
        var issues = scan.issue.map { [$0] } ?? []
        let occurrences = scan.occurrences
        let expectedSequence = chunk.tokenIDs.flatMap { [$0, $0] }

        if occurrences.count != expectedSequence.count {
            if occurrences.count < expectedSequence.count {
                let missingIndex = min(occurrences.count / 2, chunk.tokenIDs.count - 1)
                let missingToken = chunk.tokenIDs[missingIndex]
                issues.append(.missingMarker(tokenID: missingToken))
            } else if occurrences.count > expectedSequence.count, let exceededToken = occurrences.dropFirst(expectedSequence.count).first?.tokenID {
                issues.append(.duplicateMarker(tokenID: exceededToken))
            }
        }

        if issues.isEmpty {
            for (index, expectedToken) in chunk.tokenIDs.enumerated() {
                let startIndex = index * 2
                let endIndex = startIndex + 1
                guard occurrences.indices.contains(startIndex), occurrences.indices.contains(endIndex) else {
                    issues.append(.missingMarker(tokenID: expectedToken))
                    continue
                }

                let startMarker = occurrences[startIndex]
                let endMarker = occurrences[endIndex]
                if startMarker.tokenID != expectedToken {
                    issues.append(.reorderedMarkers(expected: expectedToken, found: startMarker.tokenID))
                }
                if endMarker.tokenID != expectedToken {
                    issues.append(.reorderedMarkers(expected: expectedToken, found: endMarker.tokenID))
                }

                if issues.isEmpty && startMarker.range.upperBound > endMarker.range.lowerBound {
                    issues.append(.malformedMarker(details: "Marker order invalid for \(expectedToken.rawValue)"))
                }
            }
        }

        if issues.isEmpty {
            let translations = extractTranslations(from: occurrences, chunk: chunk, translatedText: translatedText)
            return MarkerParseResult(translations: translations, issues: [], fallbackMode: .none)
        } else {
            return MarkerParseResult(translations: [:], issues: issues, fallbackMode: .perToken(chunk.tokenIDs))
        }
    }

    private static func extractTranslations(
        from occurrences: [MarkerOccurrence],
        chunk: TranslationChunk,
        translatedText: String
    ) -> [TokenID: String] {
        var result: [TokenID: String] = [:]
        for (index, token) in chunk.tokenIDs.enumerated() {
            let startIndex = index * 2
            let endIndex = startIndex + 1
            let startMarker = occurrences[startIndex]
            let endMarker = occurrences[endIndex]
            let textRange = startMarker.range.upperBound..<endMarker.range.lowerBound
            result[token] = String(translatedText[textRange])
        }
        return result
    }

    private static func scanMarkers(in text: String, wrapper: String) -> (occurrences: [MarkerOccurrence], issue: MarkerParseIssue?) {
        var occurrences: [MarkerOccurrence] = []
        var currentIndex = text.startIndex
        while currentIndex < text.endIndex {
            guard let startWrapper = text.range(of: wrapper, range: currentIndex..<text.endIndex) else {
                break
            }
            let contentStart = startWrapper.upperBound
            guard let endWrapper = text.range(of: wrapper, range: contentStart..<text.endIndex) else {
                return (occurrences, .malformedMarker(details: "Incomplete marker near \(text[contentStart...])"))
            }
            let content = String(text[contentStart..<endWrapper.lowerBound])
            guard content.hasPrefix("MLMD_TOKEN_") else {
                return (occurrences, .malformedMarker(details: "Unsupported marker content: \(content)"))
            }
            let idRaw = String(content.dropFirst("MLMD_TOKEN_".count))
            let tokenID = TokenID(rawValue: idRaw)
            let fullRange = startWrapper.lowerBound..<endWrapper.upperBound
            occurrences.append(MarkerOccurrence(tokenID: tokenID, range: fullRange))
            currentIndex = endWrapper.upperBound
        }
        return (occurrences, nil)
    }
}

public struct MarkdownPreparation {
    public let preparedMarkdown: String
    public let tokens: [Token]
    public let chunks: [TranslationChunk]
    public let protectedSegments: [ExplainProtectedSegment]
    public let markerCollisionDetected: Bool
    public let processingMode: ProcessingMode
    public let fallbackPlaceholders: [RegexFallbackProtection.Placeholder]

    public static func prepare(markdown: String, options: MarkdownTranslationOptions, forceRegexFallback: Bool = false) -> MarkdownPreparation {
        let normalized = MarkdownPreprocessor.normalizeLineEndings(markdown)

        if forceRegexFallback {
            let fallback = RegexFallbackProtection.protect(markdown: normalized)
            return MarkdownPreparation(
                preparedMarkdown: fallback.processedMarkdown,
                tokens: [],
                chunks: [],
                protectedSegments: fallback.protectedSegments,
                markerCollisionDetected: false,
                processingMode: .regexFallback,
                fallbackPlaceholders: fallback.placeholders
            )
        }

        let tokenizer = MarkdownTokenizer()
        let tokens = tokenizer.tokenize(normalized)
        let chunkResult = ChunkingEngine.chunk(tokens: tokens, options: options)
        let protectedSegments = tokens
            .filter { $0.kind == .protected }
            .map { token in
                ExplainProtectedSegment(
                    id: token.id.rawValue,
                    text: token.text,
                    reason: "Protected token"
                )
            }

        return MarkdownPreparation(
            preparedMarkdown: normalized,
            tokens: tokens,
            chunks: chunkResult.chunks,
            protectedSegments: protectedSegments,
            markerCollisionDetected: chunkResult.markerCollisionDetected,
            processingMode: .astTokenStream,
            fallbackPlaceholders: []
        )
    }
}
