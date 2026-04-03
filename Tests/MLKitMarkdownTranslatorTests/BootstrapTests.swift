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

    func testOperationsFailAfterClose() async throws {
        let stub = StubTranslationEngine()
        let translator = MLKitMarkdownTranslator(engine: stub)
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es"
        )

        await translator.close()

        do {
            _ = try await translator.translateMarkdown("# Hello", options: options)
            XCTFail("Expected translateMarkdown to fail when closed")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .translatorClosed)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        do {
            _ = try await translator.explainMarkdown("# Hello", options: options)
            XCTFail("Expected explainMarkdown to fail when closed")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .translatorClosed)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testCloseDuringTranslationCompletesAndFutureCallsFail() async throws {
        let engine = PausingTranslationEngine()
        let translator = MLKitMarkdownTranslator(engine: engine)
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es"
        )

        let translationTask = Task {
            try await translator.translateMarkdown("# Hello", options: options)
        }

        while engine.translateContinuation == nil {
            await Task.yield()
        }

        await translator.close()

        let translationResult = TranslationResult(
            translatedText: "# Hello",
            originalText: "# Hello",
            mode: .astTokenStream,
            timing: TranslationTimingReport(processingDuration: 0)
        )
        engine.resumeTranslation(with: translationResult)

        let result = try await translationTask.value
        XCTAssertEqual(result.translatedText, "# Hello")

        do {
            _ = try await translator.translateMarkdown("# Hello", options: options)
            XCTFail("Expected translateMarkdown to fail after close")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .translatorClosed)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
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

    func testModelOperationsFailDuringInFlightTranslationButRecoverAfterward() async throws {
        let engine = PausingTranslationEngine()
        let manager = StubModelManager()
        let translator = MLKitMarkdownTranslator(engine: engine, modelManager: manager)
        let options = MarkdownTranslationOptions(
            sourceLanguage: "en",
            targetLanguage: "es"
        )

        let translationTask = Task {
            try await translator.translateMarkdown("# Hello", options: options)
        }

        while engine.translateContinuation == nil {
            await Task.yield()
        }

        do {
            try await translator.downloadModel(for: options)
            XCTFail("Expected downloadModel to throw while translation is running")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .translationInFlight)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        do {
            try await translator.deleteModel(for: options)
            XCTFail("Expected deleteModel to throw while translation is running")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .translationInFlight)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        let translationResult = TranslationResult(
            translatedText: "# Hello",
            originalText: "# Hello",
            mode: .astTokenStream,
            timing: TranslationTimingReport(processingDuration: 0)
        )
        engine.resumeTranslation(with: translationResult)

        let result = try await translationTask.value
        XCTAssertEqual(result.translatedText, "# Hello")

        try await translator.downloadModel(for: options)
        XCTAssertEqual(manager.downloadCallCount, 1)

        try await translator.deleteModel(for: options)
        XCTAssertEqual(manager.deleteCallCount, 1)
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

private final class PausingTranslationEngine: TranslationEngine {
    private(set) var translateContinuation: CheckedContinuation<TranslationResult, Error>?

    func translate(source: String, options: MarkdownTranslationOptions) async throws -> TranslationResult {
        return try await withCheckedThrowingContinuation { continuation in
            translateContinuation = continuation
        }
    }

    func explain(source: String, options: MarkdownTranslationOptions) async throws -> ExplainMarkdownResult {
        return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
    }

    func resumeTranslation(with result: TranslationResult) {
        translateContinuation?.resume(returning: result)
        translateContinuation = nil
    }
}

private final class StubModelManager: ModelManager {
    private(set) var downloadCallCount = 0
    private(set) var deleteCallCount = 0

    func isModelDownloaded(options: MarkdownTranslationOptions) -> Bool {
        return true
    }

    func downloadModel(options: MarkdownTranslationOptions) async throws {
        downloadCallCount += 1
    }

    func deleteModel(options: MarkdownTranslationOptions) async throws {
        deleteCallCount += 1
    }
}
