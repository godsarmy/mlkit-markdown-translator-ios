import MLKitMarkdownTranslator
import SwiftUI

struct ExplainMarkdownView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 10) {
        Text("Explain markdown result")
          .font(.title3.bold())

        if appState.isWorking {
          HStack(spacing: 8) {
            ProgressView()
            Text("Preparing explain result…")
              .foregroundColor(.secondary)
          }
          .padding(.top, 2)
        }

        if let error = appState.errorMessage {
          Text("Explain failed: \(error)")
            .foregroundColor(.red)
            .padding(.top, 2)
        }

        if let result = appState.explainResult {
          explainResultView(result)
        } else {
          Text("No explain result available.")
            .foregroundColor(.secondary)
            .padding(.top, 10)
        }
      }
      .padding()
    }
    .navigationTitle("Explain")
    .navigationBarTitleDisplayMode(.inline)
    .task {
      if appState.explainResult == nil && !appState.sourceMarkdown.isEmpty {
        await appState.explain()
      }
    }
  }

  private func explainResultView(_ result: ExplainMarkdownResult) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      valueSection(label: "Processing mode", value: result.mode.rawValue)
      valueSection(
        label: "Counts",
        value:
          "tokens: \(result.tokens.count) • chunks: \(result.chunks.count) • protected: \(result.protectedSegments.count)"
      )
      boxedSection(label: "Prepared markdown", value: result.preparedMarkdown)
      boxedSection(label: "Chunks", value: formatChunks(result.chunks))
      boxedSection(label: "Tokens", value: formatTokens(result.tokens))
      boxedSection(label: "Protected segments", value: formatProtectedSegments(result.protectedSegments))
    }
    .padding(.top, 4)
  }

  private func valueSection(label: String, value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(label)
        .foregroundColor(.secondary)
      Text(value)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.top, 4)
  }

  private func boxedSection(label: String, value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(label)
        .foregroundColor(.secondary)
      Text(value.isEmpty ? "(none)" : value)
        .font(.body.monospaced())
        .textSelection(.enabled)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .padding(.top, 4)
  }

  private func formatChunks(_ chunks: [ExplainChunk]) -> String {
    guard !chunks.isEmpty else { return "(none)" }
    return chunks.enumerated().map { index, chunk in
      "#\(index) • len=\(chunk.text.count) • tokenIds=\(chunk.tokenIDs)\n\(chunk.text)"
    }.joined(separator: "\n\n")
  }

  private func formatTokens(_ tokens: [ExplainToken]) -> String {
    guard !tokens.isEmpty else { return "(none)" }
    return tokens.map { token in
      "\(token.type.rawValue) • id=\(token.id)\n\(token.text)"
    }.joined(separator: "\n\n")
  }

  private func formatProtectedSegments(_ protectedSegments: [ExplainProtectedSegment]) -> String {
    guard !protectedSegments.isEmpty else { return "(none)" }
    return protectedSegments.map { segment in
      "\(segment.id) • \(segment.reason)\n\(segment.text)"
    }.joined(separator: "\n\n")
  }
}
