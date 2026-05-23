import MLKitMarkdownTranslator
import SwiftUI

struct ExplainMarkdownView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        MarkdownEditor(title: "Markdown to Explain", text: $appState.sourceMarkdown)

        Button(appState.isWorking ? "Working…" : "Explain Markdown") {
          Task { await appState.explain() }
        }
        .buttonStyle(.borderedProminent)
        .disabled(appState.isWorking || appState.sourceMarkdown.isEmpty)

        if let result = appState.explainResult {
          explanation(result)
        } else {
          Text("Run Explain Markdown to inspect tokens, chunks, and protected segments.")
            .foregroundColor(.secondary)
        }

        StatusBanner(message: appState.statusMessage, error: appState.errorMessage)
      }
      .padding()
    }
    .navigationTitle("Explain")
  }

  private func explanation(_ result: ExplainMarkdownResult) -> some View {
    VStack(alignment: .leading, spacing: 16) {
      GroupBox("Summary") {
        VStack(alignment: .leading) {
          Text("Mode: \(result.mode.rawValue)")
          Text("Chunks: \(result.chunks.count)")
          Text("Tokens: \(result.tokens.count)")
          Text("Protected segments: \(result.protectedSegments.count)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      MarkdownPreview(
        title: "Prepared Markdown", markdown: result.preparedMarkdown, rendered: false)

      GroupBox("Tokens") {
        VStack(alignment: .leading, spacing: 8) {
          ForEach(result.tokens, id: \.id) { token in
            VStack(alignment: .leading) {
              Text("\(token.id) · \(token.type.rawValue)")
                .font(.caption)
                .foregroundColor(.secondary)
              Text(token.text)
                .font(.body.monospaced())
            }
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      GroupBox("Chunks") {
        VStack(alignment: .leading, spacing: 8) {
          ForEach(result.chunks, id: \.id) { chunk in
            VStack(alignment: .leading) {
              Text(chunk.id)
                .font(.caption)
                .foregroundColor(.secondary)
              Text(chunk.text)
                .font(.body.monospaced())
            }
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      GroupBox("Protected Segments") {
        VStack(alignment: .leading, spacing: 8) {
          ForEach(result.protectedSegments, id: \.id) { segment in
            VStack(alignment: .leading) {
              Text("\(segment.id) · \(segment.reason)")
                .font(.caption)
                .foregroundColor(.secondary)
              Text(segment.text)
                .font(.body.monospaced())
            }
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
  }
}
