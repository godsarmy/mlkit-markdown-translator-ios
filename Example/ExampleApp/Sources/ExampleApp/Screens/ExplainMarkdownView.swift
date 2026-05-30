import MLKitMarkdownTranslator
import SwiftUI

struct ExplainMarkdownView: View {
  @EnvironmentObject private var appState: AppState
  @State private var selectedTab: ExplainTab = .prepared

  private enum ExplainTab: String, CaseIterable, Identifiable {
    case prepared = "Prepared"
    case chunks = "Chunks"
    case tokens = "Tokens"
    case protected = "Protected"

    var id: Self { self }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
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
        ScrollView {
          Text("No explain result available.")
            .foregroundColor(.secondary)
            .padding(.top, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
      }
    }
    .padding()
    .navigationTitle("Explain translation plan")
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

      Picker("Explain section", selection: $selectedTab) {
        ForEach(ExplainTab.allCases) { tab in
          Text(tab.rawValue).tag(tab)
        }
      }
      .pickerStyle(.segmented)
      .padding(.top, 4)

      explainTabContent(result)
    }
    .padding(.top, 4)
  }

  @ViewBuilder
  private func explainTabContent(_ result: ExplainMarkdownResult) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 10) {
        switch selectedTab {
        case .prepared:
          explainEntryBox(value: result.preparedMarkdown)

        case .chunks:
          if result.chunks.isEmpty {
            emptyTabText("No chunks available.")
          } else {
            ForEach(Array(result.chunks.enumerated()), id: \.offset) { index, chunk in
              explainEntryBox(
                title: "#\(index) • len=\(chunk.text.count) • tokenIds=\(chunk.tokenIDs)",
                value: chunk.text
              )
            }
          }

        case .tokens:
          if result.tokens.isEmpty {
            emptyTabText("No tokens available.")
          } else {
            ForEach(result.tokens, id: \.id) { token in
              explainEntryBox(
                title: "\(token.type.rawValue) • id=\(token.id)",
                value: token.text
              )
            }
          }

        case .protected:
          if result.protectedSegments.isEmpty {
            emptyTabText("No protected segments available.")
          } else {
            ForEach(result.protectedSegments, id: \.id) { segment in
              explainEntryBox(
                title: "\(segment.id) • \(segment.reason)",
                value: segment.text
              )
            }
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.top, 4)
    }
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

  private func explainEntryBox(title: String, value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(title)
        .foregroundColor(.secondary)
      explainEntryValue(value)
    }
    .padding(.top, 4)
  }

  private func explainEntryBox(value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      explainEntryValue(value)
    }
    .padding(.top, 4)
  }

  private func explainEntryValue(_ value: String) -> some View {
    Text(value.isEmpty ? "(none)" : value)
      .font(.body.monospaced())
      .textSelection(.enabled)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(12)
      .background(Color.secondary.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func emptyTabText(_ value: String) -> some View {
    Text(value)
      .foregroundColor(.secondary)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.vertical, 12)
  }
}
