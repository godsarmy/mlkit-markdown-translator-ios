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
    Menu {
      ForEach(languages) { language in
        Button(language.displayName) {
          selection = language
        }
      }
    } label: {
      HStack(spacing: 6) {
        Text(selection.displayName)
          .lineLimit(1)
          .frame(maxWidth: .infinity, alignment: .leading)
        Image(systemName: "chevron.down")
          .font(.caption)
          .foregroundColor(.secondary)
      }
      .contentShape(Rectangle())
    }
    .disabled(languages.isEmpty)
  }
}
