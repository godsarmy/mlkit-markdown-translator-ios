import SwiftUI
import MLKitMarkdownTranslatorMLKitAdapter

struct ContentView: View {
    @State private var sourceMarkdown = "# Hello\n\nThis is a sample markdown paragraph."
    @State private var translatedMarkdown = ""
    @State private var isTranslating = false
    @State private var errorMessage: String?

    private let translator = MLKitMarkdownTranslatorAdapterFactory.makeTranslator()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Source")
                .font(.headline)
            TextEditor(text: $sourceMarkdown)
                .frame(minHeight: 160)
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                }

            Button(isTranslating ? "Translating…" : "Translate") {
                Task {
                    await translate()
                }
            }
            .disabled(isTranslating)

            Text("Result")
                .font(.headline)
            ScrollView {
                Text(translatedMarkdown.isEmpty ? "(No translation yet)" : translatedMarkdown)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }
        }
        .padding()
    }

    @MainActor
    private func translate() async {
        isTranslating = true
        errorMessage = nil
        defer { isTranslating = false }

        do {
            let result = try await translator.translateMarkdown(sourceMarkdown)
            translatedMarkdown = result.translatedText
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
