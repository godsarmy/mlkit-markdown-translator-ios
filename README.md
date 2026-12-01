# mlkit-markdown-translator-ios

Swift package and iOS example app for translating Markdown with ML Kit while preserving Markdown structure.

The core translator protects Markdown syntax, links, code, structural markers, and token placeholders while sending only translatable text through a translation engine.

## Repository layout

- `Sources/MLKitMarkdownTranslator/` — platform-neutral core translation pipeline.
- `Tests/MLKitMarkdownTranslatorTests/` — unit tests for preparation, chunking, reconstruction, and facade behavior.
- `Adapter/MLKitMarkdownTranslatorMLKitAdapter/` — adapter package that connects the core package to ML Kit APIs.
- `Example/ExampleApp/` — SwiftUI example sources for Xcode and the xtool scaffold.

## Features

- Preserves Markdown structure during translation.
- Protects code spans/blocks, links, autolinks, Markdown markers, and structural syntax.
- Chunks translatable token streams for model limits.
- Reconstructs translated Markdown from protected tokens.
- Supports an explanation API for inspecting prepared Markdown, chunks, tokens, and protected segments.
- Includes an iOS example app with raw/rendered Markdown previews and side-by-side comparison.

## Core package usage

Add the package and import the core module:

```swift
import MLKitMarkdownTranslator
```

Create a translator with a `TranslationEngine` implementation:

```swift
let translator = MLKitMarkdownTranslator(engine: myEngine, modelManager: myModelManager)

let result = try await translator.translateMarkdown(
  markdown,
  options: MarkdownTranslationOptions(
    sourceLanguage: "en",
    targetLanguage: "es",
    maxCharsPerChunk: 400,
    tokenMarkerWrapper: "@@"
  )
)

print(result.translatedText)
```

To inspect how Markdown will be processed:

```swift
let explanation = try await translator.explainMarkdown(
  markdown,
  options: MarkdownTranslationOptions(sourceLanguage: "en", targetLanguage: "es")
)
```

## Example app

Install the example's dependencies and open the shared Xcode workspace.

```bash
cd Example
pod install
open ExampleApp.xcworkspace
```

Select the **ExampleApp** scheme, configure your development signing team, and run on a connected iPhone or iPad. Pick a bundled Markdown sample, download the Spanish model, and translate English to Spanish. See the [example setup and smoke test](docs/example-app.md) and [OKF documentation index](docs/index.md).

## Formatting

Format Swift sources before committing:

```bash
swift format --recursive --in-place Sources Tests Adapter Example
```

For small scoped changes, formatting only modified Swift files is acceptable.

## Validation

Run core package tests from the repository root:

```bash
swift test
```

Run the adapter's host tests and lint all tracked Swift files.

```bash
swift test --package-path Adapter/MLKitMarkdownTranslatorMLKitAdapter
git ls-files -z '*.swift' | xargs -0 swift format lint --strict
```

## Notes for contributors

- Keep core translation logic platform-neutral where possible.
- Put iOS/UI-specific code in `Example/ExampleApp/` or adapter-specific targets.
- Prefer focused tests when changing tokenizer, chunking, preprocessing, fallback protection, or reconstruction logic.
- Do not commit generated artifacts such as `.build/`, `xtool/`, derived data, or packaged apps.
