import SwiftUI

struct SideBySideCompareView: View {
  @EnvironmentObject private var appState: AppState
  @Environment(\.dismiss) private var dismiss
  @State private var showsLineNumbers = false

  var body: some View {
    VStack(spacing: 8) {
      HStack {
        Toggle("Lines", isOn: $showsLineNumbers)
        Toggle("Rendered", isOn: $appState.showsRenderedMarkdown)
        Spacer()
      }
      .font(.footnote)
      .padding(.horizontal)

      HStack(alignment: .top, spacing: 12) {
        comparePanel(
          title: "Original",
          markdown: appState.sourceMarkdown,
          rendered: appState.showsRenderedMarkdown
        )

        comparePanel(
          title: "Translated",
          markdown: appState.translatedMarkdown,
          rendered: appState.showsRenderedMarkdown
        )
      }
      .padding(.horizontal)

      Spacer()
    }
    .navigationTitle("Compare")
    .navigationBarTitleDisplayMode(.inline)
    .onAppear {
      OrientationManager.lockToLandscape()
    }
    .onDisappear {
      OrientationManager.lockToPortrait()
    }
    .toolbar {
      ToolbarItem(placement: .navigationBarLeading) {
        Button("Close") {
          dismiss()
        }
      }
    }
  }

  private func comparePanel(title: String, markdown: String, rendered: Bool) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(title)
        .font(.headline)
        .frame(maxWidth: .infinity, alignment: .center)

      Group {
        if rendered {
          HStack(alignment: .top, spacing: 8) {
            if showsLineNumbers {
              Text(lineNumbers(for: markdown))
                .font(.body.monospaced())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
                .padding(.top, 10)
            }

            RenderedMarkdownView(markdown: markdown, placeholder: "No content")
              .frame(maxWidth: .infinity, maxHeight: .infinity)
          }
          .padding(10)
        } else {
          ScrollView([.horizontal, .vertical]) {
            HStack(alignment: .top, spacing: 8) {
              if showsLineNumbers {
                Text(lineNumbers(for: markdown))
                  .font(.body.monospaced())
                  .foregroundColor(.secondary)
                  .multilineTextAlignment(.trailing)
              }

              Text(markdown.isEmpty ? "No content" : markdown)
                .font(.body.monospaced())
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(10)
          }
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.secondary.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
  }

  private func lineNumbers(for text: String) -> String {
    let count = max(text.components(separatedBy: .newlines).count, 1)
    return (1...count).map(String.init).joined(separator: "\n")
  }
}
