# iOS Example App Implementation Plan

## Layout correction plan based on Android sample

The current iOS example app should be adjusted to match the Android sample more closely. The Android app is main-workspace-first, not navigation-list-first.

### Android references

- Main screen layout/order:
  - `/home/godsarmy/github/mlkit-markdown-translator-android/sample/src/main/res/layout/activity_main.xml`
- Drawer/menu items:
  - `/home/godsarmy/github/mlkit-markdown-translator-android/sample/src/main/res/menu/main_drawer_menu.xml`
- Horizontal compare layout:
  - `/home/godsarmy/github/mlkit-markdown-translator-android/sample/src/main/res/layout/activity_side_by_side_compare.xml`

### Required iOS fixes

1. **Replace the current top-level navigation list with a main translator workspace**
   - `ContentView` should directly show the main translator UI.
   - Do not make the first screen a list of destinations.

2. **Main screen control order should match Android**
   Top to bottom:

   1. Menu button + sample selector dropdown
   2. Source markdown textbox
   3. Translated markdown textbox
   4. Utility row:
      - rendered/raw preview toggle
      - side-by-side compare button
      - copy/save/share action if supported
   5. Language selector dropdowns:
      - source language
      - target language
   6. Action row:
      - Explain button
      - Translate button
   7. Status/progress bar

3. **Add sample selector dropdown**
   - Extend `SampleMarkdown.swift` to expose multiple sample entries.
   - Add a top-level `Picker`/dropdown.
   - Selecting a sample should replace the source markdown textbox content.

4. **Add menu for secondary screens**
   - Add a menu button on the main screen, matching Android drawer behavior.
   - Menu destinations:
     - Advanced Parameters → `TranslationOptionsView`
     - Manage Language Models → `ModelManagementView`
     - Help & Feedback → `HelpView`
   - Keep these screens accessible from the menu only, not as the main landing screen.

5. **Keep horizontal side-by-side compare**
   - `SideBySideCompareView` should remain a separate screen/sheet.
   - It must use a horizontal two-column layout:
     - left: source markdown
     - right: translated markdown
   - Include raw/render toggle.
   - Optional later enhancements:
     - line numbers
     - scroll sync

6. **Change Explain flow**
   - The main screen must include an **Explain** button.
   - Pressing Explain should run the explanation and present `ExplainMarkdownView` as a sheet/navigation destination.
   - Do not require users to first choose Explain from the app’s main navigation list.

7. **Suggested SwiftUI file role changes**
   - `ContentView.swift`: Android-like main translator layout.
   - `TranslatorView.swift`: fold into `ContentView` or make it the root content view without a destination list.
   - `TranslationOptionsView.swift`: menu destination for advanced parameters.
   - `ModelManagementView.swift`: menu destination for language model management.
   - `HelpView.swift`: menu destination for help and feedback.
   - `SideBySideCompareView.swift`: compare button destination with horizontal layout.

8. **Validation after layout fix**
   - Format Swift files:

   ```bash
   swift format format --in-place --recursive Example/ExampleApp/Sources/ExampleApp
   ```

   - Run package tests:

   ```bash
   swift test
   cd Adapter/MLKitMarkdownTranslatorMLKitAdapter
   swift test
   ```

   - Build/install example app with xtool:

   ```bash
   cd Example/ExampleApp
   xtool dev run --all
   ```

---

1. **Keep the iOS example as an xtool SwiftPM app**
   - Use the existing app scaffold:
     - `Example/ExampleApp/Package.swift`
     - `Example/ExampleApp/xtool.yml`
     - `Example/ExampleApp/Sources/ExampleApp/*`
   - Keep exactly one app product in `Package.swift`, as xtool expects:

   ```swift
   .library(
       name: "ExampleApp",
       targets: ["ExampleApp"]
   )
   ```

2. **Use the existing adapter boundary**
   - The app should depend on:

   ```swift
   .package(path: "../../Adapter/MLKitMarkdownTranslatorMLKitAdapter")
   ```

   - UI code should call:

   ```swift
   MLKitMarkdownTranslatorAdapterFactory.makeTranslator()
   ```

   - Do not import ML Kit directly inside the app or core library.

3. **Mirror the Android sample features in SwiftUI**
   Android reference screens:

   - `MainActivity.java` → `TranslatorView`
   - `TranslationOptionsActivity.java` → `TranslationOptionsView`
   - `ModelManagementActivity.java` → `ModelManagementView`
   - `ExplainMarkdownActivity.java` → `ExplainMarkdownView`
   - `SideBySideCompareActivity.java` → `SideBySideCompareView`
   - `HelpActivity.java` → `HelpView`

4. **Suggested iOS example structure**

   ```text
   Example/ExampleApp/Sources/ExampleApp/
   ├── ExampleAppApp.swift
   ├── ContentView.swift
   ├── AppState.swift
   ├── Screens/
   │   ├── TranslatorView.swift
   │   ├── TranslationOptionsView.swift
   │   ├── ModelManagementView.swift
   │   ├── ExplainMarkdownView.swift
   │   ├── SideBySideCompareView.swift
   │   └── HelpView.swift
   ├── Components/
   │   ├── LanguagePicker.swift
   │   ├── MarkdownEditor.swift
   │   ├── MarkdownPreview.swift
   │   └── StatusBanner.swift
   └── SampleData/
       └── SampleMarkdown.swift
   ```

5. **Implement the main translator screen first**
   - Source language picker
   - Target language picker
   - Markdown input editor
   - Translate button
   - Output area
   - Raw/rendered preview toggle
   - Share/copy buttons
   - Link to side-by-side compare

6. **Add model management**
   - Use the adapter’s model manager API.
   - UI should support:
     - list downloaded models
     - mark/download model
     - delete model
     - show model status before translation
   - Since the current iOS adapter is a Linux-safe stub, this can compile under xtool now and later be backed by real ML Kit on macOS/iOS.

7. **Add translation options**
   Mirror Android options where available:

   - max chunk size
   - timeout
   - preserve markdown structure
   - processing mode/debug options if exposed by the iOS library

8. **Add explain/debug screen**
   Use the core library’s markdown explanation API:

   - tokenized markdown
   - chunks
   - protected segments
   - reconstructed output

9. **Add side-by-side compare**
   - Left: original markdown
   - Right: translated markdown
   - Raw/render toggle
   - Optional line numbering later

10. **Keep xtool compatibility**
    - Avoid CocoaPods-only code in `ExampleApp`.
    - Keep real ML Kit imports isolated behind the adapter package.
    - If real ML Kit is added later, use conditional compilation so xtool can still compile:

    ```swift
    #if canImport(MLKitTranslate)
    // real ML Kit implementation
    #else
    // xtool-compatible stub implementation
    #endif
    ```

11. **Build commands**

    From the iOS repo:

    ```bash
    swift test
    ```

    Adapter package:

    ```bash
    cd Adapter/MLKitMarkdownTranslatorMLKitAdapter
    swift test
    ```

    Example app:

    ```bash
    cd Example/ExampleApp
    swift build
    xtool dev run --all
    ```

12. **Important constraint**
    The current adapter README says real ML Kit integration is still placeholder/stubbed. So the xtool-compatible example can demonstrate the library flow now, but real on-device ML Kit translation likely needs a later adapter implementation with careful SwiftPM/xtool compatibility or a separate CocoaPods/Xcode path.
