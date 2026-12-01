---
type: Reference
title: Android reference comparison
description: Functional overlap and remaining differences between the iOS and Android implementations.
---

# Android reference comparison

The Android reference is the sibling `mlkit-markdown-translator-android` checkout. The comparison used its public API guide, golden fixtures, and sample app sources.

| Area | iOS implementation | Remaining difference |
| --- | --- | --- |
| Facade | Async Swift API for translation, explanation, model management, and close. | Android has callback and metrics-listener contracts. Swift returns diagnostics and timing directly. |
| Markdown pipeline | `swift-markdown` AST, marker chunks, per-token recovery, and optional regex fallback. The Android table fixture passes through Swift with separators, link destination, and inline code intact. | Full golden-corpus parity and parser-specific cases still need comparison. |
| Bidirectional output | Translation passes the selected language to the backend. | Android exposes explicit RTL/LTR isolate policies in its output API. Swift currently exposes no equivalent setting. |
| Sample app | Bundled Markdown, manual editing, language and model controls, raw and rendered views, side-by-side comparison, and pipeline diagnostics. | Android also synchronizes horizontal movement. The iOS comparison synchronizes vertical scroll and leaves horizontal panning independent. Android also offers a URL source workflow. |
| Sample corpus | Six sample files match byte for byte. | The complex fixture differs in the fallback-mode label. The iOS file describes its regex fallback. |
| Native lifecycle | SDK-backed model readiness, download and deletion, with a one-pair translator cache. | Device validation is tracked separately from offline SwiftPM test coverage. |

See the [completion plan](ios-completion-plan.md) and [validation record](validation.md).
