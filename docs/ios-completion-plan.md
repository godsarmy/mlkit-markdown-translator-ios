---
type: Playbook
title: iOS completion plan
description: Close the verified gaps between the Swift implementation and the Android reference.
status: draft
tags:
  - ios
  - ml-kit
  - markdown
---

# iOS completion plan

## Initial gaps

| Area | Evidence at the start of the port | Initial completion gap |
| --- | --- | --- |
| Swift core | The facade, Markdown pipeline, and test suite exist. | Compare behavior with Android's API and fixtures, including protected syntax, chunk recovery, diagnostics, timing, and RTL output. Record intentional platform differences. |
| ML Kit adapter | The package has no ML Kit dependency. Its conditional fallback returns stub text and tracks readiness in memory. The native branch tracks model readiness using only the target language and records language pairs without caching native translators. | Compile the native branch against the actual SDK. Verify model requirements for both languages, cache native translators if needed, and define behavior when translation, download, deletion, and close overlap. |
| iOS app | SwiftUI screens, bundled samples, and adapter-factory wiring exist. The Podfile names an app target, but Git contains no Xcode project or workspace. | Add a reproducible Xcode build that links ML Kit into the target compiling the adapter. Verify app launch, sample resource loading, real translation, and model management. |
| Documentation | The existing tracker has unchecked items for features with source code. | Reconcile planned, implemented, and verified behavior in OKF, with setup instructions and validation evidence. |

## Implementation sequence

1. **Record the baseline.** Audit the Android API, architecture, tests, and sample app against Swift. Compare the shared Markdown samples and build a parity table. Use Android as a behavioral reference and retain Swift async/await and native iOS UI conventions. Run the core and adapter host suites and capture failures before changing code.
2. **Build the native example.** Create a version-controlled Xcode project and shared scheme using the existing SwiftUI sources and resources. Wire CocoaPods into the adapter compilation target and keep the core package platform-neutral. Verify the pinned SDK's deployment target and supported architectures with the installed Xcode. Preserve sample lookup for SwiftPM and Xcode builds. Make a missing production backend surface an explicit error.
3. **Close adapter and Markdown gaps.** Validate language mapping, model readiness, download, deletion, error handling, and lifecycle behavior against the native SDK. Add focused, offline regression tests for gaps confirmed by the Android comparison. Exercise headings, links, lists, tables, fenced code, HTML, and marker recovery across the shared fixtures.
4. **Verify the demo.** Use the existing English-to-Spanish smoke pair. Load a bundled sample, download the required model, translate, compare raw and rendered output, inspect diagnostics, and delete the model. Confirm visible prose changes while protected Markdown stays intact. Exercise missing-model recovery and translation after download with networking disabled. Test iPhone and iPad layouts where the linked SDK supports the simulator. Use a physical device for any runtime checks the simulator cannot cover.
5. **Finish the OKF bundle.** Make the index the entry point for architecture, public API, example setup, parity, validation, and release readiness. Reconcile the legacy trackers and preserve useful architectural decisions and history. Link the README and example setup to the bundle. Validate metadata and links and log verified outcomes.

## Acceptance criteria

- A fresh checkout can build and launch the example from the documented Xcode setup.
- The example completes a real English-to-Spanish translation, preserves protected syntax, and demonstrates model readiness, download, and deletion.
- Core and adapter host tests pass offline. Native smoke results identify the SDK version, device or simulator, and any unverified cases.
- A large bundled sample completes without corrupting structure, with timing recorded.
- The OKF index links to the maintained plan, setup instructions, known gaps, and validation results.

## Implementation progress

- Baseline recovered. A test continuation now echoes the complete translation payload, Swift Markdown ranges use their exclusive upper bound, and token recovery maps only translatable IDs.
- Native example builds with the pinned CocoaPods SDK and loads the shared SwiftUI sources and bundled resources.
- The Android table fixture passes through the recovery path. The [Android comparison](android-parity.md) records remaining functional differences.
- Setup, architecture, parity, and [validation](validation.md) are linked from the OKF index. The original trackers remain available as historical records.
- The iPhone 16 smoke run verified model download, real English-to-Spanish output, structural preservation on the tested samples, and deletion. The [validation record](validation.md#iphone-16-smoke-test) lists the remaining manual checks.

## Remaining validation

- Run the larger `full-markdown.md` corpus and record timing and structure preservation.
- Repeat translation on the physical device in airplane mode after the required model is downloaded.
- Check the iPad layout and rendered preview on a physical device. The [comparison scrolling record](validation.md#2026-12-01-comparison-scrolling) covers the simulator harness.
