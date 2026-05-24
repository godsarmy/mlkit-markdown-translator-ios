import SwiftUI

#if canImport(UniformTypeIdentifiers)
  import UniformTypeIdentifiers
#endif
#if canImport(UIKit)
  import UIKit
#endif

struct ContentView: View {
  @StateObject private var appState = AppState()
  @State private var activeSheet: MainSheet?
  @State private var showsSourceEditor = false
  @State private var showsExplainView = false
  @State private var showsCompareView = false
  @State private var showsDownloadExporter = false

  var body: some View {
    NavigationView {
      mainWorkspace
        .navigationBarHidden(true)
    }
    .environmentObject(appState)
    .fullScreenCover(isPresented: $showsSourceEditor) {
      NavigationView {
        SourceMarkdownEditorView(text: $appState.sourceMarkdown)
      }
    }
    .sheet(item: $activeSheet) { sheet in
      NavigationView {
        sheet.content
          .environmentObject(appState)
      }
    }
    .fullScreenCover(isPresented: $showsCompareView) {
      NavigationView {
        SideBySideCompareView()
          .environmentObject(appState)
      }
    }
    .fileExporter(
      isPresented: $showsDownloadExporter,
      document: MarkdownFileDocument(text: appState.translatedMarkdown),
      contentType: .markdownText,
      defaultFilename: "translated-markdown"
    ) { _ in }
    .onAppear { Task { await appState.refreshAllModelStatuses() } }
  }

  private var mainWorkspace: some View {
    VStack(spacing: 12) {
      topBar

      VStack(alignment: .leading, spacing: 10) {
        HStack {
          Text("Source Markdown")
            .font(.headline)
        }

        markdownPreviewArea(
          markdown: appState.sourceMarkdown,
          placeholder: "No source markdown",
          editableOnTap: true
        )
      }

      VStack(alignment: .leading, spacing: 10) {
        Text("Translated Markdown")
          .font(.headline)

        markdownPreviewArea(
          markdown: appState.translatedMarkdown,
          placeholder: "No translation yet",
          editableOnTap: false
        )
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
        Label(appState.selectedSampleTitle, systemImage: "doc.text")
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
        presentCompareView()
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

  @ViewBuilder
  private func markdownPreviewArea(markdown: String, placeholder: String, editableOnTap: Bool)
    -> some View
  {
    Group {
      if appState.showsRenderedMarkdown {
        RenderedMarkdownView(markdown: markdown, placeholder: placeholder)
      } else {
        ReadOnlyTextView(text: markdown, placeholder: placeholder)
      }
    }
    .frame(minHeight: 170)
    .background(Color.secondary.opacity(0.08))
    .clipShape(RoundedRectangle(cornerRadius: 10))
    .contentShape(Rectangle())
    .onTapGesture {
      guard editableOnTap else { return }
      showsSourceEditor = true
    }
  }

  private func downloadTranslatedMarkdown() {
    showsDownloadExporter = true
  }

  private func presentCompareView() {
    OrientationManager.lockToLandscape()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
      showsCompareView = true
    }
  }

  private func shareTranslatedMarkdown() {
    #if canImport(UIKit)
      let activityVC = UIActivityViewController(
        activityItems: [appState.translatedMarkdown], applicationActivities: nil)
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

private struct MarkdownFileDocument: FileDocument {
  static var readableContentTypes: [UTType] { [.markdownText, .plainText] }

  let text: String

  init(text: String) {
    self.text = text
  }

  init(configuration _: ReadConfiguration) throws {
    text = ""
  }

  func fileWrapper(configuration _: WriteConfiguration) throws -> FileWrapper {
    let data = Data(text.utf8)
    return FileWrapper(regularFileWithContents: data)
  }
}

extension UTType {
  fileprivate static var markdownText: UTType {
    UTType(filenameExtension: "md") ?? .plainText
  }
}

private enum MainSheet: String, Identifiable {
  case advancedParameters
  case manageModels
  case help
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
    case .samples:
      SamplePickerView()
    }
  }
}
