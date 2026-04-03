import XCTest
@testable import MLKitMarkdownTranslator

final class ChunkingTests: XCTestCase {
    func testChunkingRespectsMaxCharsPerChunk() {
        let tokens = [
            makeToken("T1", text: String(repeating: "A", count: 10)),
            makeToken("T2", text: String(repeating: "B", count: 10))
        ]
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es",
            maxCharsPerChunk: 20
        )

        let result = ChunkingEngine.chunk(tokens: tokens, options: options)
        XCTAssertEqual(result.chunks.count, 2, "Tokens should split when markers push length past limit")
    }

    func testChunkingRespectsMarkerWrapperConfiguration() {
        let token = makeToken("T1", text: "Hello")
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es",
            tokenMarkerWrapper: "##"
        )

        let result = ChunkingEngine.chunk(tokens: [token], options: options)
        XCTAssertEqual(result.chunks.count, 1)
        let payload = result.chunks.first?.payload ?? ""
        XCTAssertTrue(payload.contains("##MLMD_TOKEN_T1##"), "Marker should include configured wrapper")
    }

    func testMarkerParserSucceedsForWellFormedChunkTranslation() {
        let chunk = TranslationChunk(
            id: "C1",
            tokenIDs: [TokenID(rawValue: "T1")],
            payload: ""
        )
        let translation = "@@MLMD_TOKEN_T1@@Hola@@MLMD_TOKEN_T1@@"

        let result = MarkerParser.parse(chunk: chunk, translatedText: translation, markerWrapper: "@@")
        XCTAssertEqual(result.fallbackMode, .none)
        XCTAssertTrue(result.issues.isEmpty)
        XCTAssertEqual(result.translations[TokenID(rawValue: "T1")], "Hola")
    }

    func testMarkerParserDetectsMalformedMarkers() {
        let chunk = TranslationChunk(id: "C1", tokenIDs: [TokenID(rawValue: "T1")], payload: "")
        let translation = "@@BAD@@Hola@@BAD@@"

        let result = MarkerParser.parse(chunk: chunk, translatedText: translation, markerWrapper: "@@")
        XCTAssertEqual(result.fallbackMode, .perToken(chunk.tokenIDs))
        XCTAssertTrue(result.issues.contains(where: {
            if case .malformedMarker = $0 { return true }
            return false
        }))
    }

    func testMarkerParserDetectsMissingMarkers() {
        let chunk = TranslationChunk(id: "C1", tokenIDs: [TokenID(rawValue: "T1")], payload: "")
        let translation = "@@MLMD_TOKEN_T1@@Hola"

        let result = MarkerParser.parse(chunk: chunk, translatedText: translation, markerWrapper: "@@")
        XCTAssertEqual(result.fallbackMode, .perToken(chunk.tokenIDs))
        XCTAssertTrue(result.issues.contains(where: {
            if case .missingMarker = $0 { return true }
            return false
        }))
    }

    func testMarkerParserDetectsReorderedMarkers() {
        let chunk = TranslationChunk(
            id: "C1",
            tokenIDs: [TokenID(rawValue: "T1"), TokenID(rawValue: "T2")],
            payload: ""
        )
        let translation = "@@MLMD_TOKEN_T2@@world@@MLMD_TOKEN_T2@@@@MLMD_TOKEN_T1@@hola@@MLMD_TOKEN_T1@@"

        let result = MarkerParser.parse(chunk: chunk, translatedText: translation, markerWrapper: "@@")
        XCTAssertEqual(result.fallbackMode, .perToken(chunk.tokenIDs))
        XCTAssertTrue(result.issues.contains(where: {
            if case .reorderedMarkers = $0 { return true }
            return false
        }))
    }

    func testMarkerParserDetectsDuplicateMarkers() {
        let chunk = TranslationChunk(id: "C1", tokenIDs: [TokenID(rawValue: "T1")], payload: "")
        let translation = "@@MLMD_TOKEN_T1@@Hello@@MLMD_TOKEN_T1@@@@MLMD_TOKEN_T1@@"

        let result = MarkerParser.parse(chunk: chunk, translatedText: translation, markerWrapper: "@@")
        XCTAssertEqual(result.fallbackMode, .perToken(chunk.tokenIDs))
        XCTAssertTrue(result.issues.contains(where: {
            if case .duplicateMarker = $0 { return true }
            return false
        }))
    }

    func testMarkerParserFallbackModeReportsPerTokenRecovery() {
        let chunk = TranslationChunk(id: "C1", tokenIDs: [TokenID(rawValue: "T1")], payload: "")
        let result = MarkerParser.parse(chunk: chunk, translatedText: "", markerWrapper: "@@")
        XCTAssertEqual(result.fallbackMode, .perToken(chunk.tokenIDs))
    }

    func testExplainReflectsSharedPreparationData() {
        let markdown = "# Heading\nParagraph."
        let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
        let preparation = MarkdownPreparation.prepare(markdown: markdown, options: options)
        let explanation = MarkdownExplainer.explain(markdown: markdown, options: options)

        XCTAssertEqual(explanation.preparedMarkdown, preparation.preparedMarkdown)
        XCTAssertEqual(explanation.tokens.count, preparation.tokens.count)
        XCTAssertEqual(explanation.chunks.count, preparation.chunks.count)
        XCTAssertEqual(explanation.protectedSegments.count, preparation.protectedSegments.count)
        XCTAssertEqual(explanation.mode, preparation.processingMode)
    }

    private func makeToken(_ id: String, text: String) -> Token {
        return Token(id: TokenID(rawValue: id), kind: .translatable, text: text, order: Int(id.dropFirst()) ?? 1)
    }
}
