import XCTest
@testable import MLKitMarkdownTranslatorMLKitAdapter
import MLKitMarkdownTranslator

final class MLKitMarkdownTranslatorMLKitAdapterTests: XCTestCase {
    func testLanguageTagNormalizerBasics() throws {
        let normalizer = LanguageTagNormalizer()
        XCTAssertEqual(try normalizer.normalize(tag: "EN"), "en")
        XCTAssertEqual(try normalizer.normalize(tag: "en-US"), "en-US")
        XCTAssertEqual(try normalizer.normalize(tag: "zh_Hant"), "zh-Hant")

        XCTAssertThrowsError(try normalizer.normalize(tag: "   ")) { error in
            guard case MLKitAdapterError.invalidLanguageTag = error else {
                return XCTFail("Expected invalid language error")
            }
        }
    }

    func testModelManagerTracksDownloads() async throws {
        let manager = MLKitAdapterModelManager()
        let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")

        XCTAssertFalse(manager.isModelDownloaded(options: options))
        try await manager.downloadModel(options: options)
        XCTAssertTrue(manager.isModelDownloaded(options: options))
        XCTAssertEqual(manager.downloadedPairCount(), 1)

        try await manager.deleteModel(options: options)
        XCTAssertFalse(manager.isModelDownloaded(options: options))
        XCTAssertEqual(manager.downloadedPairCount(), 0)
    }

    func testEngineRequiresModelDownloaded() async throws {
        let manager = MLKitAdapterModelManager()
        let engine = MLKitTranslationEngine(modelManager: manager)
        let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")

        do {
            _ = try await engine.translate(source: "hello", options: options)
            XCTFail("Expected translation to fail when model is missing")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .modelNotDownloaded)
            XCTAssertTrue(error.description.contains("en->es"))
        }
    }

    func testEngineTranslationSucceedsAfterDownload() async throws {
        let manager = MLKitAdapterModelManager()
        let engine = MLKitTranslationEngine(modelManager: manager)
        let options = MarkdownTranslationOptions(sourceLanguage: "EN", targetLanguage: "ES")

        try await manager.downloadModel(options: options)
        let result = try await engine.translate(source: "greetings", options: options)

        XCTAssertTrue(result.translatedText.hasPrefix("[mlkit-adapter-stub en->es]"))
        XCTAssertEqual(result.mode, .astTokenStream)
        XCTAssertEqual(result.originalText, "greetings")
    }

    func testTranslatorCacheCountsUniquePairs() async throws {
        let manager = MLKitAdapterModelManager()
        let engine = MLKitTranslationEngine(modelManager: manager)
        let firstOptions = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
        let secondOptions = MarkdownTranslationOptions(sourceLanguage: "es", targetLanguage: "en")

        try await manager.downloadModel(options: firstOptions)
        try await manager.downloadModel(options: secondOptions)

        let initialCache = await engine.translatorCacheCount()
        XCTAssertEqual(initialCache, 0)

        _ = try await engine.translate(source: "hey", options: firstOptions)
        let afterFirst = await engine.translatorCacheCount()
        XCTAssertEqual(afterFirst, 1)

        _ = try await engine.translate(source: "hey again", options: firstOptions)
        let afterSecond = await engine.translatorCacheCount()
        XCTAssertEqual(afterSecond, 1)

        _ = try await engine.translate(source: "hola", options: secondOptions)
        let afterThird = await engine.translatorCacheCount()
        XCTAssertEqual(afterThird, 2)
    }

    func testEngineShortCircuitsSameLanguage() async throws {
        let manager = MLKitAdapterModelManager()
        let engine = MLKitTranslationEngine(modelManager: manager)
        let options = MarkdownTranslationOptions(sourceLanguage: "EN", targetLanguage: "en")

        let result = try await engine.translate(source: "direct", options: options)
        XCTAssertEqual(result.translatedText, "direct")
    }

    func testFactoryTranslatorRespectsModelReadiness() async throws {
        let translator = MLKitMarkdownTranslatorAdapterFactory.makeTranslator()
        let options = MarkdownTranslationOptions(sourceLanguage: "en-US", targetLanguage: "fr")

        do {
            _ = try await translator.translateMarkdown("hola", options: options)
            XCTFail("Expected translator to require model download")
        } catch let error as TranslationError {
            XCTAssertEqual(error.code, .modelNotDownloaded)
        }

        try await translator.downloadModel(for: options)
        let result = try await translator.translateMarkdown("hola", options: options)
        XCTAssertEqual(result.mode, .astTokenStream)
        XCTAssertEqual(result.originalText, "hola")
    }
}
