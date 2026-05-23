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

      ScrollView {
        Group {
          if markdown.isEmpty {
            Text("No content yet")
              .foregroundColor(.secondary)
          } else if rendered, let attributed = try? AttributedString(markdown: markdown) {
            Text(attributed)
          } else {
            Text(markdown.isEmpty ? "No content yet" : markdown)
              .font(.body.monospaced())
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
      }
      .frame(minHeight: 180)
      .background(Color.secondary.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
  }
}
