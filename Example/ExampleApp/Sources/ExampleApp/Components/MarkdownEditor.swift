import SwiftUI

struct MarkdownEditor: View {
  let title: String
  @Binding var text: String

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(title)
        .font(.headline)

      TextEditor(text: $text)
        .font(.body.monospaced())
        .frame(minHeight: 220)
        .padding(4)
        .overlay(
          RoundedRectangle(cornerRadius: 8)
            .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
        )
    }
  }
}
