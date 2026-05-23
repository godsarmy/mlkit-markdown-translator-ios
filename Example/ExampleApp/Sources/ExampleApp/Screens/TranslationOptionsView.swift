import SwiftUI

struct TranslationOptionsView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    Form {
      Section("Languages") {
        LanguagePicker(
          title: "Source",
          languages: appState.languageSelectionOptions,
          selection: $appState.sourceLanguage
        )
        LanguagePicker(
          title: "Target",
          languages: appState.languageSelectionOptions,
          selection: $appState.targetLanguage
        )
        Text("Only downloaded language models are shown, matching the Android sample.")
          .font(.caption)
          .foregroundColor(.secondary)
      }

      Section("Chunking") {
        Stepper(value: $appState.maxCharsPerChunk, in: 50...4_000, step: 50) {
          Text("Max characters per chunk: \(appState.maxCharsPerChunk)")
        }

        TextField("Token marker wrapper", text: $appState.tokenMarkerWrapper)
          .textInputAutocapitalization(.never)
          .disableAutocorrection(true)
      }

      Section("Diagnostics") {
        Toggle("Force regex fallback", isOn: $appState.forceRegexFallback)
        Toggle("Rendered previews", isOn: $appState.showsRenderedMarkdown)
      }
    }
    .navigationTitle("Options")
  }
}
