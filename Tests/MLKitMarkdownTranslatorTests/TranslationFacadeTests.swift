import XCTest

@testable import MLKitMarkdownTranslator

final class TranslationFacadeTests: XCTestCase {
  func testAstChunkPathPreservesStructureAndReportsTiming() async throws {
    let engine = UppercaseChunkTranslationEngine()
    let translator = MLKitMarkdownTranslator(engine: engine)
    let markdown = "# Heading\nParagraph text."

    let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
    let preparation = MarkdownPreparation.prepare(markdown: markdown, options: options)

    let result = try await translator.translateMarkdown(markdown, options: options)

    XCTAssertEqual(result.mode, .astTokenStream)
    XCTAssertEqual(result.translatedText, "# HEADING\nPARAGRAPH TEXT.")
    XCTAssertEqual(result.timing?.processingMode, .astTokenStream)
    XCTAssertEqual(result.timing?.chunkCount, preparation.chunks.count)
    XCTAssertEqual(result.timing?.recoveryCount, 0)
    XCTAssertEqual(result.timing?.parseFailureCount, 0)
  }

  func testAndroidTableFixturePreservesSeparatorsCodeAndLinkDestination() async throws {
    let translator = MLKitMarkdownTranslator(engine: FaultyChunkTranslationEngine())
    let markdown = """
      | Name | Description |
      | :--- | ---: |
      | Alice | `code` and [link](https://example.com) |
      | Bob | plain text |
      """

    let result = try await translator.translateMarkdown(markdown)

    XCTAssertEqual(
      result.translatedText,
      """
      | NAME | DESCRIPTION |
      | :--- | ---: |
      | ALICE | `code` AND [LINK](https://example.com) |
      | BOB | PLAIN TEXT |
      """)
    XCTAssertGreaterThan(result.timing?.recoveryCount ?? 0, 0)
  }

  func testMarkerParseFailureTriggersDeterministicPerTokenRecovery() async throws {
    let engine = FaultyChunkTranslationEngine()
    let translator = MLKitMarkdownTranslator(engine: engine)
    let markdown = "Recover chunk"

    let result = try await translator.translateMarkdown(markdown)

    XCTAssertEqual(result.mode, .astTokenStream)
    XCTAssertEqual(result.translatedText, "RECOVER CHUNK")
    XCTAssertEqual(result.timing?.parseFailureCount, 1)
    XCTAssertEqual(result.timing?.recoveryCount, 1)
    XCTAssertEqual(result.timing?.chunkCount, 1)
  }

  func testRegexFallbackModeRestoresPlaceholdersAfterEngineTranslation() async throws {
    let engine = IdentityTranslationEngine()
    let translator = MLKitMarkdownTranslator(engine: engine)
    let markdown = "`code` <https://example.com>"

    let result = try await translator.translateMarkdown(markdown, forceRegexFallback: true)

    XCTAssertEqual(result.mode, .regexFallback)
    XCTAssertEqual(result.translatedText, markdown)
    XCTAssertEqual(result.timing?.processingMode, .regexFallback)
    XCTAssertEqual(result.timing?.chunkCount, 0)
    XCTAssertEqual(result.timing?.recoveryCount, 0)
    XCTAssertEqual(result.timing?.parseFailureCount, 0)
    XCTAssertTrue(engine.translateCalled)
  }

  func testDisableRegexFallbackProtectionKeepsAstModeOnMarkerCollision() {
    let options = MarkdownTranslationOptions(
      sourceLanguage: "en",
      targetLanguage: "es",
      tokenMarkerWrapper: "@@",
      enableRegexFallbackProtection: false
    )
    let markdown = "Contains @@MLMD_TOKEN_fake@@ marker"
    let preparation = MarkdownPreparation.prepare(markdown: markdown, options: options)
    XCTAssertEqual(preparation.processingMode, .astTokenStream)
    XCTAssertTrue(preparation.markerCollisionDetected)
  }
}

private final class UppercaseChunkTranslationEngine: TranslationEngine {
  func translate(source: String, options: MarkdownTranslationOptions) async throws
    -> TranslationResult
  {
    return TranslationResult(
      translatedText: source.uppercased(),
      originalText: source,
      mode: .astTokenStream,
      timing: TranslationTimingReport(processingDuration: 0)
    )
  }

  func explain(source: String, options: MarkdownTranslationOptions) async throws
    -> ExplainMarkdownResult
  {
    return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
  }
}

private final class FaultyChunkTranslationEngine: TranslationEngine {
  func translate(source: String, options: MarkdownTranslationOptions) async throws
    -> TranslationResult
  {
    if source.contains("MLMD_TOKEN_") {
      let stripped = source.replacingOccurrences(of: options.tokenMarkerWrapper, with: "")
      return TranslationResult(
        translatedText: stripped,
        originalText: source,
        mode: .astTokenStream,
        timing: TranslationTimingReport(processingDuration: 0)
      )
    }

    return TranslationResult(
      translatedText: source.uppercased(),
      originalText: source,
      mode: .astTokenStream,
      timing: TranslationTimingReport(processingDuration: 0)
    )
  }

  func explain(source: String, options: MarkdownTranslationOptions) async throws
    -> ExplainMarkdownResult
  {
    return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
  }
}

private final class IdentityTranslationEngine: TranslationEngine {
  private(set) var translateCalled = false

  func translate(source: String, options: MarkdownTranslationOptions) async throws
    -> TranslationResult
  {
    translateCalled = true
    return TranslationResult(
      translatedText: source,
      originalText: source,
      mode: .astTokenStream,
      timing: TranslationTimingReport(processingDuration: 0)
    )
  }

  func explain(source: String, options: MarkdownTranslationOptions) async throws
    -> ExplainMarkdownResult
  {
    return ExplainMarkdownResult(preparedMarkdown: source, mode: .astTokenStream)
  }
}
