import SwiftUI

struct LanguagePicker: View {
  let title: String
  @Binding var selection: AppState.Language

  var body: some View {
    Picker(title, selection: $selection) {
      ForEach(AppState.supportedLanguages) { language in
        Text(language.displayName).tag(language)
      }
    }
  }
}
