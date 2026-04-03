import XCTest
@testable import MLKitMarkdownTranslator

final class BootstrapTests: XCTestCase {
    func testDefaultOptionsProvideReasonableValues() {
        let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
        XCTAssertEqual(options.maxCharsPerChunk, 400)
        XCTAssertEqual(options.tokenMarkerWrapper, "@@")
    }

    func testValidationFailsForNonPositiveChunkSize() {
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es",
            maxCharsPerChunk: 0
        )
        XCTAssertThrowsError(try options.validate()) { error in
            let translationError = error as? TranslationError
            XCTAssertEqual(translationError?.code, .invalidOptions)
        }
    }

    func testValidationFailsForMissingSourceLanguage() {
        let options = MarkdownTranslationOptions(
            sourceLanguage: "",
            targetLanguage: "es"
        )
        XCTAssertThrowsError(try options.validate()) { error in
            let translationError = error as? TranslationError
            XCTAssertEqual(translationError?.code, .invalidLanguage)
        }
    }

    func testValidationFailsForMissingTargetLanguage() {
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: ""
        )
        XCTAssertThrowsError(try options.validate()) { error in
            let translationError = error as? TranslationError
            XCTAssertEqual(translationError?.code, .invalidLanguage)
        }
    }

    func testTranslateShortCircuitsWhenSourceAndTargetMatch() async throws {
        let stub = StubTranslationEngine()
        let translator = MLKitMarkdownTranslator(engine: stub)
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "en"
        )
        let input = "# Title"
        let result = try await translator.translateMarkdown(input, options: options)
        XCTAssertEqual(result.translatedText, input)
        XCTAssertFalse(stub.translateCalled)
    }

    func testExplainPathDoesNotCallEngine() async throws {
        let stub = StubTranslationEngine()
        let translator = MLKitMarkdownTranslator(engine: stub)
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es"
        )
        let result = try await translator.explainMarkdown("# Hello", options: options)

        XCTAssertFalse(stub.explainCalled)
        XCTAssertFalse(result.tokens.isEmpty)
        XCTAssertFalse(result.chunks.isEmpty)
    }

    func testModelDownloadFailsWithoutManager() async throws {
        let stub = StubTranslationEngine()
        let translator = MLKitMarkdownTranslator(engine: stub)
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es"
        )

        do {
            try await translator.downloadModel(for: options)
            XCTFail("Expected downloadModel to throw when manager is missing")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .modelUnavailable)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}

private final class StubTranslationEngine: TranslationEngine {
    var translateCalled = false
    var explainCalled = false

    func translate(source: String, options: MarkdownTranslationOptions) async throws -> TranslationResult {
        translateCalled = true
        return TranslationResult(
            translatedText: source,
            originalText: source,
            mode: .astTokenStream,
            timing: TranslationTimingReport(processingDuration: 0)
        )
    }

    func explain(source: String, options: MarkdownTranslationOptions) async throws -> ExplainMarkdownResult {
        explainCalled = true
        return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
    }
}
