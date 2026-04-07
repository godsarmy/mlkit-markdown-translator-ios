# Example Sample App

This folder will host the sample app that demonstrates how to wire the adapter and the core package inside an Xcode workspace.

## Linux-first scaffold status

- `ExampleApp/` is scaffolded via `xtool` for Linux development.
- The app now links to the adapter package boundary and acquires a translator from `MLKitMarkdownTranslatorAdapterFactory` so ML Kit dependencies stay isolated.
- Build/run path on Linux:
  - `cd Example/ExampleApp`
  - `xtool dev run --all`
- A traditional Xcode `.xcworkspace` is still required later on Mac to complete CocoaPods workspace parity.

## Intended integration flow

1. Install the Cocoapods dependencies (`pod install`) to bring in `GoogleMLKit/Translate`.
2. Use the adapter target to expose ML Kit functionality to the `MLKitMarkdownTranslator` core package.
3. Drive translation requests from the sample UI (e.g., SwiftUI) through the adapter, keeping translation logic isolated from the app layer.
4. Validate that the app can call `MLKitMarkdownTranslator` without ML Kit dependencies leaking into the core package.
