import XCTest
@testable import MLKitMarkdownTranslator

final class MarkdownPipelineTests: XCTestCase {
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
        XCTAssertTrue(listTokens.contains(where: { $0.kind == .translatable && $0.text.trimmingCharacters(in: .whitespacesAndNewlines) == "item" }))

        let blockquoteTokens = tokenizer.tokenize("> Quote")
        XCTAssertTrue(blockquoteTokens.contains(where: { $0.kind == .structural && $0.text.contains(">") }))
        XCTAssertTrue(blockquoteTokens.contains(where: { $0.kind == .translatable && $0.text.trimmingCharacters(in: .whitespacesAndNewlines) == "Quote" }))
    }

    func testFencedCodeBlocksRemainProtected() {
        let tokenizer = MarkdownTokenizer()
        let tokens = tokenizer.tokenize("```\nlet x = 1\n```")
        XCTAssertTrue(tokens.contains(where: { $0.kind == .protected && $0.text.contains("let x = 1") }))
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

        let translated = MarkdownReconstructor.reconstruct(tokens: tokens, translations: [headingToken.id: "Titulo"])
        XCTAssertTrue(translated.contains("Titulo"))
    }
}
