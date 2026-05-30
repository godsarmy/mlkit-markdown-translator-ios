import XCTest

@testable import MLKitMarkdownTranslator

final class MarkdownPipelineTests: XCTestCase {
  func testOptionsDefaultsMatchAdvancedParameters() {
    let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
    XCTAssertTrue(options.preserveNewlines)
    XCTAssertTrue(options.preserveListPrefixes)
    XCTAssertTrue(options.preserveBlockquotes)
    XCTAssertTrue(options.normalizeCustomBlockTags)
    XCTAssertTrue(options.protectAutolinks)
    XCTAssertTrue(options.enableRegexFallbackProtection)
    XCTAssertTrue(options.preserveWhitespaceAroundProtectedSegments)
    XCTAssertEqual(options.escapedMarkdownCharactersToProtect, "\\`*[]()#+-.!|>")
    XCTAssertEqual(options.maxCharsPerChunk, 400)
  }

  func testEmptyTokenMarkerValidationFails() {
    let options = MarkdownTranslationOptions(
      sourceLanguage: "en", targetLanguage: "es", tokenMarkerWrapper: "")
    XCTAssertThrowsError(try options.validate())
  }

  func testCRLFNormalization() {
    let raw = "First line\r\nSecond line\r\n"
    let normalized = MarkdownPreprocessor.normalizeLineEndings(raw)
    XCTAssertEqual(normalized, "First line\nSecond line\n")
  }

  func testTokenIDGeneratorProducesStableIdentifiers() {
    let generator = TokenIDGenerator()
    let first = generator.nextTokenID()
    XCTAssertEqual(first.rawValue, "T1")
    let second = generator.nextTokenID()
    XCTAssertEqual(second.rawValue, "T2")
    XCTAssertEqual(generator.lastOrder, 2)
  }

  func testTokenOrderMatchesEmissionSequence() {
    let tokenizer = MarkdownTokenizer()
    let tokens = tokenizer.tokenize("- item")
    for (index, token) in tokens.enumerated() {
      XCTAssertEqual(token.order, index + 1, "Token order should follow emission sequence")
    }
  }

  func testHeadingAndListAndBlockquoteClassification() {
    let tokenizer = MarkdownTokenizer()
    let headingTokens = tokenizer.tokenize("# Title")
    XCTAssertEqual(headingTokens.first?.kind, .structural)
    XCTAssertEqual(headingTokens.first?.text, "# ")
    XCTAssertEqual(headingTokens.dropFirst().first?.kind, .translatable)

    let listTokens = tokenizer.tokenize("- item")
    XCTAssertTrue(listTokens.contains(where: { $0.kind == .structural && $0.text.contains("-") }))
    XCTAssertTrue(
      listTokens.contains(where: {
        $0.kind == .translatable
          && $0.text.trimmingCharacters(in: .whitespacesAndNewlines) == "item"
      }))

    let blockquoteTokens = tokenizer.tokenize("> Quote")
    XCTAssertTrue(
      blockquoteTokens.contains(where: { $0.kind == .structural && $0.text.contains(">") }))
    XCTAssertTrue(
      blockquoteTokens.contains(where: {
        $0.kind == .translatable
          && $0.text.trimmingCharacters(in: .whitespacesAndNewlines) == "Quote"
      }))
  }

  func testFencedCodeBlocksRemainProtected() {
    let tokenizer = MarkdownTokenizer()
    let tokens = tokenizer.tokenize("```\nlet x = 1\n```")
    XCTAssertTrue(
      tokens.contains(where: { $0.kind == .protected && $0.text.contains("let x = 1") }))
  }

  func testLinkLabelIsTranslatableUrlProtected() {
    let tokenizer = MarkdownTokenizer()
    let tokens = tokenizer.tokenize("[Click here](https://example.com)")
    XCTAssertEqual(tokens.count, 6)
    XCTAssertEqual(tokens[0].kind, .structural)
    XCTAssertEqual(tokens[0].text, "[")
    XCTAssertEqual(tokens[1].kind, .translatable)
    XCTAssertEqual(tokens[1].text, "Click here")
    XCTAssertEqual(tokens[2].text, "]")
    XCTAssertEqual(tokens[3].text, "(")
    XCTAssertEqual(tokens[4].kind, .protected)
    XCTAssertEqual(tokens[4].text, "https://example.com")
    XCTAssertEqual(tokens[5].text, ")")
  }

  func testReconstructionRoundTripsOriginalMarkdown() {
    let markdown = "# Title\nParagraph text."
    let tokenizer = MarkdownTokenizer()
    let tokens = tokenizer.tokenize(markdown)
    let reconstructed = MarkdownReconstructor.reconstruct(tokens: tokens)
    XCTAssertEqual(reconstructed, markdown)
  }

  func testReconstructionAppliesTranslationMap() {
    let markdown = "# Title\nParagraph text."
    let tokenizer = MarkdownTokenizer()
    let tokens = tokenizer.tokenize(markdown)
    guard let headingToken = tokens.first(where: { $0.kind == .translatable }) else {
      XCTFail("Expected at least one translatable token")
      return
    }

    let translated = MarkdownReconstructor.reconstruct(
      tokens: tokens, translations: [headingToken.id: "Titulo"])
    XCTAssertTrue(translated.contains("Titulo"))
  }

  func testSimpleMarkdownTokenParityWithAndroidSample() {
    let markdown = """
      # Hello Markdown

      This is a simple markdown example.

      - Keep code like `echo hello` unchanged
      - Keep links like [example](https://example.com) valid

      > Translate readable text only.
      """
    let tokens = MarkdownTokenizer().tokenize(markdown)
    XCTAssertEqual(tokens.count, 16)
    XCTAssertTrue(tokens.contains { $0.kind == .translatable && $0.text == "Hello Markdown" })
  }

  func testRegexFallbackProtectsAndRestoresFencedCode() {
    let markdown = "```swift\nlet x = 1\n```"
    let result = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es"))

    XCTAssertEqual(result.placeholders.count, 1)
    XCTAssertEqual(result.protectedSegments.first?.text, markdown)
    XCTAssertFalse(result.processedMarkdown.contains("let x = 1"))

    let restored = RegexFallbackProtection.restore(
      processedMarkdown: result.processedMarkdown, placeholders: result.placeholders)
    XCTAssertEqual(restored, markdown)
  }

  func testRegexFallbackProtectsInlineCodeAndAutolinks() {
    let markdown = "Use `code` with <https://example.com>"
    let result = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es"))

    XCTAssertEqual(result.placeholders.count, 2)
    XCTAssertTrue(result.placeholders.contains(where: { $0.reason.contains("inline code") }))
    XCTAssertTrue(result.placeholders.contains(where: { $0.reason.contains("autolink") }))
    XCTAssertFalse(result.processedMarkdown.contains("https://example.com"))
    XCTAssertFalse(result.processedMarkdown.contains("`code`"))
    XCTAssertTrue(result.processedMarkdown.contains("Use"))
  }

  func testRegexFallbackKeepsLinkLabelWhileProtectingDestination() {
    let markdown = "[Click here](https://example.com)"
    let result = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es"))

    XCTAssertTrue(result.processedMarkdown.contains("[Click here]("))
    XCTAssertFalse(result.processedMarkdown.contains("https://example.com"))
    XCTAssertEqual(result.protectedSegments.first?.reason, "Regex fallback link destination")
    let restored = RegexFallbackProtection.restore(
      processedMarkdown: result.processedMarkdown, placeholders: result.placeholders)
    XCTAssertEqual(restored, markdown)
  }

  func testRegexFallbackProtectsTableSyntaxLines() {
    let markdown = "| Header |\n|--------|\n| Value |"
    let result = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es"))

    XCTAssertEqual(result.placeholders.count, 3)
    XCTAssertTrue(result.placeholders.allSatisfy { $0.reason.contains("table") })
    let restored = RegexFallbackProtection.restore(
      processedMarkdown: result.processedMarkdown, placeholders: result.placeholders)
    XCTAssertEqual(restored, markdown)
  }

  func testRegexFallbackPlaceholderIDsAreDeterministic() {
    let markdown = "`first` text `second`"
    let result = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es"))

    let ids = result.placeholders.map { $0.id }
    XCTAssertEqual(ids, ["F1", "F2"])
    let uniquePlaceholders = Set(result.placeholders.map { $0.placeholder })
    XCTAssertEqual(uniquePlaceholders.count, result.placeholders.count)
  }

  func testExplainReportsRegexFallbackMode() {
    let markdown = "`code` <https://example.com>"
    let options = MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
    let explanation = MarkdownExplainer.explain(
      markdown: markdown, options: options, forceRegexFallback: true)

    XCTAssertEqual(explanation.mode, .regexFallback)
    XCTAssertEqual(explanation.timing?.processingMode, .regexFallback)
    XCTAssertTrue(explanation.tokens.isEmpty)
    XCTAssertTrue(explanation.chunks.isEmpty)
    XCTAssertEqual(explanation.protectedSegments.count, explanation.mode == .regexFallback ? 2 : 0)
  }

  func testRegexFallbackAutolinkProtectionToggle() {
    let markdown = "Use <https://example.com>"
    let withProtection = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(
        sourceLanguage: "en", targetLanguage: "es", protectAutolinks: true))
    XCTAssertFalse(withProtection.processedMarkdown.contains("https://example.com"))

    let withoutProtection = RegexFallbackProtection.protect(
      markdown: markdown,
      options: MarkdownTranslationOptions(
        sourceLanguage: "en", targetLanguage: "es", protectAutolinks: false))
    XCTAssertTrue(withoutProtection.processedMarkdown.contains("https://example.com"))
  }
}
