import SwiftUI
#if canImport(UIKit)
  import UIKit
#endif

struct ContentView: View {
  @StateObject private var appState = AppState()
  @State private var activeSheet: MainSheet?
  @State private var showsExplainView = false

  var body: some View {
    NavigationView {
      mainWorkspace
        .navigationBarHidden(true)
    }
    .environmentObject(appState)
    .sheet(item: $activeSheet) { sheet in
      NavigationView {
        sheet.content
          .environmentObject(appState)
      }
    }
    .onAppear { Task { await appState.refreshAllModelStatuses() } }
  }

  private var mainWorkspace: some View {
    VStack(spacing: 12) {
      topBar

      VStack(alignment: .leading, spacing: 10) {
        Text("Source Markdown")
          .font(.headline)

        TextEditor(text: $appState.sourceMarkdown)
          .font(.body.monospaced())
          .frame(minHeight: 170)
          .padding(4)
          .background(Color.secondary.opacity(0.08))
          .clipShape(RoundedRectangle(cornerRadius: 10))
      }

      VStack(alignment: .leading, spacing: 10) {
        Text("Translated Markdown")
          .font(.headline)

        ReadOnlyTextView(text: appState.translatedMarkdown, placeholder: "No translation yet")
        .frame(minHeight: 170)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
      }

      utilityRow
      languageRow
      actionRow
      statusBar
    }
    .padding()
    .background(explainNavigationLink)
  }

  private var explainNavigationLink: some View {
    NavigationLink(
      destination: ExplainMarkdownView()
        .environmentObject(appState)
        .navigationBarHidden(false),
      isActive: $showsExplainView
    ) {
      EmptyView()
    }
    .hidden()
  }

  private var topBar: some View {
    HStack(spacing: 10) {
      Menu {
        Button("Advanced Parameters") {
          activeSheet = .advancedParameters
        }

        Button("Manage Language Models") {
          activeSheet = .manageModels
        }

        Button("Help & Feedback") {
          activeSheet = .help
        }
      } label: {
        Image(systemName: "line.3.horizontal")
          .font(.title3)
          .frame(width: 36, height: 36)
      }

      Button {
        activeSheet = .samples
      } label: {
        Label("Samples", systemImage: "doc.text")
          .lineLimit(1)
      }

      Spacer(minLength: 8)
    }
  }

  private var utilityRow: some View {
    HStack(spacing: 12) {
      Toggle("Rendered", isOn: $appState.showsRenderedMarkdown)
        .toggleStyle(.switch)

      Spacer()

      Button {
        activeSheet = .compare
      } label: {
        Image(systemName: "rectangle.split.2x1")
      }
      .accessibilityLabel("Compare")
      .disabled(appState.translatedMarkdown.isEmpty)

      Button {
        downloadTranslatedMarkdown()
      } label: {
        Image(systemName: "square.and.arrow.down")
      }
      .accessibilityLabel("Download translated markdown")
      .disabled(appState.translatedMarkdown.isEmpty)

      Button {
        shareTranslatedMarkdown()
      } label: {
        Image(systemName: "square.and.arrow.up")
      }
      .accessibilityLabel("Share translated markdown")
      .disabled(appState.translatedMarkdown.isEmpty)
    }
    .font(.footnote)
  }

  private var languageRow: some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading) {
        Text("Source language")
          .font(.caption)
          .foregroundColor(.secondary)
        LanguagePicker(
          title: "Source",
          languages: appState.languageSelectionOptions,
          selection: $appState.sourceLanguage
        )
      }

      VStack(alignment: .leading) {
        Text("Target language")
          .font(.caption)
          .foregroundColor(.secondary)
        LanguagePicker(
          title: "Target",
          languages: appState.languageSelectionOptions,
          selection: $appState.targetLanguage
        )
      }
    }
  }

  private var actionRow: some View {
    HStack(spacing: 10) {
      Button {
        Task {
          await appState.explain()
          showsExplainView = true
        }
      } label: {
        Text(appState.isWorking ? "Working…" : "Explain")
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.borderedProminent)
      .disabled(
        appState.isWorking || appState.sourceMarkdown.isEmpty
          || appState.languageSelectionOptions.isEmpty)

      Button {
        Task { await appState.translate() }
      } label: {
        Text(appState.isWorking ? "Working…" : "Translate")
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.borderedProminent)
      .disabled(
        appState.isWorking || appState.sourceMarkdown.isEmpty
          || appState.languageSelectionOptions.isEmpty)
    }
  }

  private var statusBar: some View {
    HStack(spacing: 8) {
      if appState.isWorking {
        ProgressView()
        Text("Processing…")
      } else if let error = appState.errorMessage {
        Image(systemName: "exclamationmark.triangle.fill")
          .foregroundColor(.red)
        Text(error)
          .foregroundColor(.red)
      } else if let message = appState.statusMessage {
        Image(systemName: "checkmark.circle.fill")
          .foregroundColor(.green)
        Text(message)
          .foregroundColor(.secondary)
      } else {
        Text(appState.languageSelectionOptions.isEmpty ? "No downloaded language models" : "Ready")
          .foregroundColor(.secondary)
      }

      Spacer()
    }
    .font(.footnote)
    .lineLimit(3)
    .frame(minHeight: 44)
  }

  private func downloadTranslatedMarkdown() {
    #if canImport(UIKit)
      let fileName = "translated-markdown-\(Int(Date().timeIntervalSince1970)).md"
      let outputURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent(fileName)
      try? appState.translatedMarkdown.write(to: outputURL, atomically: true, encoding: .utf8)
    #endif
  }

  private func shareTranslatedMarkdown() {
    #if canImport(UIKit)
      let activityVC = UIActivityViewController(activityItems: [appState.translatedMarkdown], applicationActivities: nil)
      topViewController()?.present(activityVC, animated: true)
    #endif
  }

  private func topViewController() -> UIViewController? {
    #if canImport(UIKit)
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      let keyWindow = scenes.flatMap(\.windows).first { $0.isKeyWindow }
      var top = keyWindow?.rootViewController
      while let presented = top?.presentedViewController {
        top = presented
      }
      return top
    #else
      return nil
    #endif
  }
}

private enum MainSheet: String, Identifiable {
  case advancedParameters
  case manageModels
  case help
  case compare
  case samples

  var id: String { rawValue }

  @ViewBuilder
  var content: some View {
    switch self {
    case .advancedParameters:
      TranslationOptionsView()
    case .manageModels:
      ModelManagementView()
    case .help:
      HelpView()
    case .compare:
      SideBySideCompareView()
    case .samples:
      SamplePickerView()
    }
  }
}
