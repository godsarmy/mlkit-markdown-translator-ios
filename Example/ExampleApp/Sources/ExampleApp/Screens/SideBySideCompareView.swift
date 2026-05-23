import SwiftUI

struct SideBySideCompareView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    VStack(spacing: 12) {
      Toggle("Rendered preview", isOn: $appState.showsRenderedMarkdown)
        .padding(.horizontal)

      HStack(alignment: .top, spacing: 12) {
        MarkdownPreview(
          title: "Original",
          markdown: appState.sourceMarkdown,
          rendered: appState.showsRenderedMarkdown
        )

        MarkdownPreview(
          title: "Translated",
          markdown: appState.translatedMarkdown,
          rendered: appState.showsRenderedMarkdown
        )
      }
      .padding(.horizontal)

      Spacer()
    }
    .navigationTitle("Compare")
  }
}
