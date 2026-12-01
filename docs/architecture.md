---
type: Reference
title: Translation architecture
description: Swift core, model adapter, and example integration.
---

# Translation architecture

The Swift package defines the async translator facade, options, results, and the `TranslationEngine` and `ModelManager` protocols. The facade prepares Markdown, translates the text chunks, retries damaged marker streams per token, and reconstructs the document from its original protected and structural segments. Explain mode reports the locally prepared Markdown, tokens, chunks, and fallback protection.

The native Xcode example compiles the shared adapter sources in the application's CocoaPods target and links the core as a local Swift package. The target imports `MLKitTranslate` and `MLKitCommon`. It checks both selected languages for readiness, uses ML Kit's pair download API, deletes the selected non-English model, and keeps the most recently used native translator. English is built into the SDK. The adapter's SwiftPM configuration uses deterministic fixtures for offline tests and the xtool scaffold.

## Public API

| Operation | Swift facade |
| --- | --- |
| Translate Markdown | `translateMarkdown(_:options:forceRegexFallback:)` returns translated text, preservation mode, and timing. |
| Inspect preparation | `explainMarkdown(_:options:)` reports preparation without invoking the engine. |
| Manage models | `isModelDownloaded(for:)`, `downloadModel(for:)`, and `deleteModel(for:)` delegate to the configured model manager. |
| Close | `close()` rejects future operations and allows work already in flight to complete. |

See the [package quick start](../README.md#core-package-usage), [example setup](example-app.md), and [original architecture decision](adr-0001-v1-baseline-architecture.md).
