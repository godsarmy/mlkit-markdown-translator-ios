import SwiftUI

struct SourceMarkdownEditorView: View {
  @Binding var text: String
  @Environment(\.dismiss) private var dismiss
  @State private var draftText: String
  @FocusState private var isEditorFocused: Bool

  init(text: Binding<String>) {
    _text = text
    _draftText = State(initialValue: text.wrappedValue)
  }

  var body: some View {
    VStack(spacing: 0) {
      TextEditor(text: $draftText)
        .font(.body.monospaced())
        .focused($isEditorFocused)
        .padding(8)
    }
    .navigationTitle("Edit Source Markdown")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .navigationBarLeading) {
        Button("Cancel") {
          dismiss()
        }
      }
      ToolbarItem(placement: .navigationBarTrailing) {
        Button("OK") {
          text = draftText
          dismiss()
        }
      }
    }
    .onAppear {
      isEditorFocused = true
    }
  }
}
