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
}

private final class StubTranslationEngine: TranslationEngine {
    var translateCalled = false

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
        return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
    }
}
