---
type: Playbook
title: Run the iOS example
description: Build the CocoaPods-backed SwiftUI demo and exercise the model workflow.
---

# Run the iOS example

The native example requires Xcode, CocoaPods, and a connected iPhone or iPad with development signing configured. The example's deployment target is iOS 15.5. CocoaPods resolves `GoogleMLKit/Translate` 8.0.0 and `MLKitTranslate` 7.0.0 from the checked-in lockfile.

From the repository root:

```bash
cd Example
pod install
open ExampleApp.xcworkspace
```

Select the **ExampleApp** scheme and your connected device. Set your development team in Signing & Capabilities. Use a unique bundle identifier if the development team requires one. Run the scheme on your device.

For an unsigned compile from the repository root:

```bash
xcodebuild -workspace Example/ExampleApp.xcworkspace -scheme ExampleApp \
  -destination 'generic/platform=iOS' -disableAutomaticPackageResolution \
  CODE_SIGNING_ALLOWED=NO build
```

Use a physical device for the native translation demo. The SDK excludes arm64 simulator builds, and Google lists x86_64 simulator translation as unsupported for this SDK version. [ML Kit known issues](https://developers.google.com/ml-kit/known-issues#ios_issues)

## Smoke test

1. Open the translator and load `simple.md`.
2. Open **Manage Language Models**, select Spanish, and tap **Download selected model** over Wi-Fi. English is built in.
3. Select English → Spanish and translate. Check that the prose changes and the inline code, link destination, and Markdown markers survive.
4. Open the side-by-side comparison and scroll either pane vertically. Use the up/down arrow button to switch between synchronized and independent scrolling. In rendered mode, pan long lines horizontally in either pane. Tap **Explain** to inspect tokens and chunks.
5. Translate again after disabling connectivity on the device. Re-enable connectivity after the check.
6. Delete Spanish and verify that the app refreshes its downloaded-language list.
7. Load `full-markdown.md`, download Spanish if needed, and record elapsed time and whether the result preserves the document structure.

See [validation](validation.md) for the latest verified results.
