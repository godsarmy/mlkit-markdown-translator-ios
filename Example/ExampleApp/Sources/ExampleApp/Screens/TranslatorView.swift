import SwiftUI

struct TranslatorView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        languageControls
        modelHint

        MarkdownEditor(title: "Source Markdown", text: $appState.sourceMarkdown)

        HStack {
          Button(appState.isWorking ? "Working…" : "Translate") {
            Task { await appState.translate() }
          }
          .buttonStyle(.borderedProminent)
          .disabled(appState.isWorking || appState.sourceMarkdown.isEmpty)

          Button("Download Model") {
            Task { await appState.downloadSelectedModel() }
          }
          .buttonStyle(.bordered)
          .disabled(appState.isWorking)

          Button("Load Sample") {
            appState.useSampleMarkdown()
          }
          .buttonStyle(.bordered)
        }

        Toggle("Rendered preview", isOn: $appState.showsRenderedMarkdown)

        MarkdownPreview(
          title: "Translated Markdown",
          markdown: appState.translatedMarkdown,
          rendered: appState.showsRenderedMarkdown
        )

        outputActions
        StatusBanner(message: appState.statusMessage, error: appState.errorMessage)
      }
      .padding()
    }
    .navigationTitle("Translate")
    .onAppear { Task { await appState.refreshAllModelStatuses() } }
  }

  private var languageControls: some View {
    VStack(alignment: .leading, spacing: 8) {
      LanguagePicker(
        title: "Source",
        languages: appState.languageSelectionOptions,
        selection: $appState.sourceLanguage
      )
      LanguagePicker(
        title: "Target",
        languages: appState.languageSelectionOptions,
        selection: $appState.targetLanguage
      )

      Button {
        appState.swapLanguages()
      } label: {
        Label("Swap Languages", systemImage: "arrow.left.arrow.right")
      }
      .buttonStyle(.bordered)
    }
  }

  private var modelHint: some View {
    let isDownloaded = appState.selectedModelStatus?.isDownloaded == true
    return Label(
      isDownloaded ? "Selected model is available" : "Selected model is not downloaded",
      systemImage: isDownloaded ? "checkmark.seal.fill" : "arrow.down.circle"
    )
    .foregroundColor(isDownloaded ? .green : .orange)
    .font(.footnote)
  }

  private var outputActions: some View {
    HStack {
      NavigationLink("Compare Side-by-Side") {
        SideBySideCompareView()
      }
      .buttonStyle(.bordered)

      Button("Copy Output") {
        copyToPasteboard(appState.translatedMarkdown)
      }
      .buttonStyle(.bordered)
      .disabled(appState.translatedMarkdown.isEmpty)
    }
  }

  private func copyToPasteboard(_ text: String) {
    #if canImport(UIKit)
      UIPasteboard.general.string = text
    #endif
  }
}
