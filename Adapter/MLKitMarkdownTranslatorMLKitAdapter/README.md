# MLKitMarkdownTranslatorMLKitAdapter

## Linux stub status

- This SwiftPM package hosts a Linux-safe scaffold that wires the core translator through an adapter boundary.
- The adapter now includes deterministic language normalization, translator caching, and an in-memory model manager to gate translation until models are marked as downloaded.
- Translation/explanation results are predictable stubs with a `[mlkit-adapter-stub <src>-><tgt>]` prefix and `astTokenStream` processing mode.
- Real ML Kit integration is still targeted for the macOS/CocoaPods workspace, so this adapter remains a placeholder across platforms.
