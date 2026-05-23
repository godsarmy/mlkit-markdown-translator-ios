# iOS Example App Implementation Plan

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
