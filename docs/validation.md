---
type: Reference
title: Validation results
description: Build, test, and device verification evidence.
---

# Validation results

## 2026-11-30

| Check | Result |
| --- | --- |
| Core package on macOS | 43 XCTest cases passed. |
| Adapter Swift package on macOS | 7 offline XCTest cases passed. |
| Swift formatting and lint | All tracked Swift files passed strict `swift format lint`. |
| CocoaPods workspace | Xcode 27.2 built the example for arm64 iOS using GoogleMLKit 8.0.0 and MLKitTranslate 7.0.0. |
| Simulator | x86_64 build succeeded. The installed arm64 iPhone 17 simulator rejected installation because it could not run the executable architecture. |
| Markdown structure | An Android-derived table fixture passed with deliberate marker loss, preserving the table separators, inline code, and link destination. |

## iPhone 16 smoke test

A signed debug build ran on iPhone 16 with iOS 27.2.1. The first download attempt crashed in ML Kit's app-version lookup. Setting build and marketing versions resolved the crash.

A temporary in-app smoke harness exercised the same adapter factory and core facade as the SwiftUI controls. The missing-model request returned `modelNotDownloaded`, Spanish downloaded successfully, and `simple.md` translated to Spanish with its heading marker, list markers, blockquote marker, inline code, and link destination intact. Explain Markdown produced 16 tokens and 5 chunks. Deleting the Spanish model returned readiness to false.

The bundled `huge-document.md` sample translated 750 source characters in about 0.30 seconds. Its heading markers and all 24 line positions were retained. This run provides a baseline for that fixture. The larger `full-markdown.md` corpus, an airplane-mode run, and manual iPad and rendered-preview checks are pending.

Run the host checks from the repository root:

```bash
swift test
swift test --package-path Adapter/MLKitMarkdownTranslatorMLKitAdapter
git ls-files -z '*.swift' | xargs -0 swift format lint --strict
```

See the [device smoke procedure](example-app.md#smoke-test).

## 2026-12-01 comparison scrolling

A simulator harness using the example's comparison views verified bidirectional vertical scrolling in raw and rendered modes, sync off and on, and independent horizontal offsets. Short and long rendered paragraphs with matching structure had equal line heights, and the long pane's horizontal scroll range exceeded its viewport. The signed example built and installed on iPhone 16.
