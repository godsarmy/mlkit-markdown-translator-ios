import SwiftUI

struct TranslationOptionsView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    Form {
      Section("Advanced parameters") {
        Toggle("Preserve newlines", isOn: $appState.preserveNewlines)
        Toggle("Preserve list prefixes", isOn: $appState.preserveListPrefixes)
        Toggle("Preserve blockquotes", isOn: $appState.preserveBlockquotes)
        Toggle("Normalize custom block tags", isOn: $appState.normalizeCustomBlockTags)
        Toggle("Protect autolinks", isOn: $appState.protectAutolinks)
        Toggle("Enable regex fallback protection", isOn: $appState.enableRegexFallbackProtection)
        Toggle(
          "Preserve whitespace around protected segments",
          isOn: $appState.preserveWhitespaceAroundProtectedSegments)

        Stepper(value: $appState.maxCharsPerChunk, in: 50...4_000, step: 50) {
          Text("Max characters per chunk: \(appState.maxCharsPerChunk)")
        }

        Stepper(value: $appState.translateTimeoutMs, in: 0...600_000, step: 100) {
          Text("Translate timeout (ms): \(appState.translateTimeoutMs)")
        }

        TextField("Token marker wrapper", text: $appState.tokenMarkerWrapper)
          .textInputAutocapitalization(.never)
          .disableAutocorrection(true)

        TextField(
          "Escaped markdown characters to protect",
          text: $appState.escapedMarkdownCharactersToProtect
        )
        .textInputAutocapitalization(.never)
        .disableAutocorrection(true)
        Text(
          "Include markdown characters that should remain protected when escaped (e.g. \\* or \\`). Leave empty to disable."
        )
        .font(.caption)
        .foregroundColor(.secondary)

        Toggle("Force regex fallback", isOn: $appState.forceRegexFallback)
      }
    }
    .navigationTitle("Advanced parameters")
  }
}
