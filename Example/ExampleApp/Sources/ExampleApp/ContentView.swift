import SwiftUI

#if canImport(UniformTypeIdentifiers)
  import UniformTypeIdentifiers
#endif
#if canImport(UIKit)
  import UIKit
#endif

struct ContentView: View {
  @StateObject private var appState = AppState()
  @State private var showsSamplePicker = false
  @State private var showsSourceEditor = false
  @State private var showsExplainView = false
  @State private var showsAdvancedParametersView = false
  @State private var showsManageModelsView = false
  @State private var showsHelpView = false
  @State private var showsCompareView = false
  @State private var showsDownloadExporter = false
  @State private var showsBottomMenu = false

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
    .sheet(isPresented: $showsSamplePicker) {
      NavigationView {
        SamplePickerView()
          .environmentObject(appState)
      }
    }
    .sheet(isPresented: $showsBottomMenu) {
      MainMenuSheet { item in
        openMenuItem(item)
      }
      .compactMenuDetentsIfAvailable()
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
    ZStack {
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
      .background(navigationLinks)
    }
  }

  private var navigationLinks: some View {
    Group {
      NavigationLink(
        destination: ExplainMarkdownView()
          .environmentObject(appState)
          .navigationBarHidden(false),
        isActive: $showsExplainView
      ) {
        EmptyView()
      }

      NavigationLink(
        destination: TranslationOptionsView()
          .environmentObject(appState),
        isActive: $showsAdvancedParametersView
      ) {
        EmptyView()
      }

      NavigationLink(
        destination: ModelManagementView()
          .environmentObject(appState),
        isActive: $showsManageModelsView
      ) {
        EmptyView()
      }

      NavigationLink(
        destination: HelpView()
          .environmentObject(appState),
        isActive: $showsHelpView
      ) {
        EmptyView()
      }
    }
    .hidden()
  }

  private var topBar: some View {
    HStack(spacing: 10) {
      Button {
        showsBottomMenu = true
      } label: {
        Image(systemName: "line.3.horizontal")
          .font(.title3)
          .foregroundColor(.accentColor)
          .frame(width: 36, height: 36)
      }
      .buttonStyle(.plain)

      Button {
        closeBottomMenu()
        showsSamplePicker = true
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
        if appState.languageSelectionOptions.isEmpty {
          Text("No downloaded language models")
            .foregroundColor(.secondary)
        }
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
    closeBottomMenu()
    OrientationManager.lockToLandscape()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
      showsCompareView = true
    }
  }

  private func shareTranslatedMarkdown() {
    closeBottomMenu()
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

  private func openMenuItem(_ item: MainMenuItem) {
    closeBottomMenu()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
      switch item {
      case .advancedParameters:
        showsAdvancedParametersView = true
      case .manageModels:
        showsManageModelsView = true
      case .help:
        showsHelpView = true
      }
    }
  }

  private func closeBottomMenu() {
    showsBottomMenu = false
  }
}

private struct MainMenuSheet: View {
  let onSelect: (MainMenuItem) -> Void
  @Environment(\.dismiss) private var dismiss
  @Environment(\.colorScheme) private var colorScheme

  var body: some View {
    NavigationView {
      ScrollView {
        VStack(spacing: 12) {
          menuRow(title: "Advanced Parameters", icon: "slider.horizontal.3") {
            dismiss()
            onSelect(.advancedParameters)
          }

          menuRow(title: "Manage Language Models", icon: "square.stack.3d.up") {
            dismiss()
            onSelect(.manageModels)
          }

          menuRow(title: "Help & Feedback", icon: "questionmark.circle") {
            dismiss()
            onSelect(.help)
          }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
      }
      .background(sheetBackgroundColor)
      .navigationTitle("Menu")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Button {
            dismiss()
          } label: {
            Image(systemName: "xmark")
          }
          .accessibilityLabel("Close")
        }
      }
      .navigationViewStyle(.stack)
    }
  }

  private func menuRow(title: String, icon: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: 12) {
        Image(systemName: icon)
          .foregroundColor(.accentColor)
        Text(title)
          .foregroundColor(.primary)
        Spacer()
        Image(systemName: "chevron.right")
          .font(.footnote)
          .foregroundColor(.secondary)
      }
      .padding(12)
      .background(
        RoundedRectangle(cornerRadius: 12)
          .fill(menuItemBackgroundColor)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 12)
          .stroke(Color(.separator).opacity(0.4), lineWidth: 1)
      )
    }
    .buttonStyle(.plain)
  }

  private var sheetBackgroundColor: Color {
    colorScheme == .light ? Color(.secondarySystemBackground) : Color(.systemBackground)
  }

  private var menuItemBackgroundColor: Color {
    colorScheme == .light ? Color(.systemBackground) : Color(.secondarySystemBackground)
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

private enum MainMenuItem {
  case advancedParameters
  case manageModels
  case help
}

extension View {
  @ViewBuilder
  fileprivate func compactMenuDetentsIfAvailable() -> some View {
    if #available(iOS 16.0, *) {
      self
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.visible)
    } else {
      self
    }
  }
}
