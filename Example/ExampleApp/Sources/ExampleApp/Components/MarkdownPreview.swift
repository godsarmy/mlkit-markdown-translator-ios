import Foundation
import SwiftUI

struct MarkdownPreview: View {
  let title: String
  let markdown: String
  let rendered: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(title)
        .font(.headline)

      Group {
        if rendered {
          RenderedMarkdownView(markdown: markdown, placeholder: "No content yet")
        } else {
          ScrollView {
            Text(markdown.isEmpty ? "No content yet" : markdown)
              .font(.body.monospaced())
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(8)
          }
        }
      }
      .frame(minHeight: 180)
      .background(Color.secondary.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
  }
}
