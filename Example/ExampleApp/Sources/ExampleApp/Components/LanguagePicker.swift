import SwiftUI

struct LanguagePicker: View {
  let title: String
  let languages: [AppState.Language]
  @Binding var selection: AppState.Language

  init(
    title: String,
    languages: [AppState.Language],
    selection: Binding<AppState.Language>
  ) {
    self.title = title
    self.languages = languages
    self._selection = selection
  }

  var body: some View {
    Picker(title, selection: $selection) {
      ForEach(languages) { language in
        Text(language.displayName).tag(language)
      }
    }
    .disabled(languages.isEmpty)
  }
}
