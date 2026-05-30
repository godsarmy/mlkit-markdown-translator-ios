import SwiftUI

struct SideBySideCompareView: View {
  @EnvironmentObject private var appState: AppState
  @Environment(\.dismiss) private var dismiss
  @State private var showsLineNumbers = false
  @State private var showsControls = true
  @State private var hideControlsTask: Task<Void, Never>?

  var body: some View {
    VStack(spacing: 0) {
      HStack(alignment: .top, spacing: 1) {
        comparePanel(
          title: "Source markdown",
          markdown: appState.sourceMarkdown,
          rendered: appState.showsRenderedMarkdown
        )

        comparePanel(
          title: "Translated markdown",
          markdown: appState.translatedMarkdown,
          rendered: appState.showsRenderedMarkdown
        )
      }

      Spacer()
    }
    .contentShape(Rectangle())
    .simultaneousGesture(
      TapGesture().onEnded {
        showControlsTemporarily()
      }
    )
    .overlay(alignment: .topTrailing) {
      compareControls
        .padding(.top, 10)
        .padding(.trailing, 14)
    }
    .navigationBarHidden(true)
    .onAppear {
      OrientationManager.lockToLandscape()
      showControlsTemporarily()
    }
    .onDisappear {
      hideControlsTask?.cancel()
      hideControlsTask = nil
      OrientationManager.lockToPortrait()
    }
  }

  private var compareControls: some View {
    HStack(spacing: 10) {
      if !appState.showsRenderedMarkdown {
        iconControl(
          systemName: showsLineNumbers ? "number.circle.fill" : "number.circle",
          isActive: showsLineNumbers,
          accessibilityLabel: showsLineNumbers ? "Hide line numbers" : "Show line numbers"
        ) {
          showsLineNumbers.toggle()
          showControlsTemporarily()
        }
      }

      iconControl(
        systemName: appState.showsRenderedMarkdown ? "doc.richtext.fill" : "doc.richtext",
        isActive: appState.showsRenderedMarkdown,
        accessibilityLabel: appState.showsRenderedMarkdown
          ? "Show raw markdown" : "Show rendered markdown"
      ) {
        appState.showsRenderedMarkdown.toggle()
        if appState.showsRenderedMarkdown {
          showsLineNumbers = false
        }
        showControlsTemporarily()
      }

      iconControl(systemName: "xmark.circle.fill", isActive: false, accessibilityLabel: "Close") {
        dismiss()
      }
    }
    .padding(8)
    .background(.ultraThinMaterial)
    .clipShape(Capsule())
    .opacity(showsControls ? 1 : 0)
    .allowsHitTesting(showsControls)
    .animation(.easeInOut(duration: 0.2), value: showsControls)
  }

  private func iconControl(
    systemName: String,
    isActive: Bool,
    accessibilityLabel: String,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Image(systemName: systemName)
        .font(.title3)
        .foregroundColor(isActive ? .accentColor : .primary)
        .frame(width: 32, height: 32)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(accessibilityLabel)
  }

  private func showControlsTemporarily() {
    hideControlsTask?.cancel()
    showsControls = true
    hideControlsTask = Task {
      try? await Task.sleep(nanoseconds: 2_400_000_000)
      guard !Task.isCancelled else { return }
      await MainActor.run {
        showsControls = false
      }
    }
  }

  private func comparePanel(title: String, markdown: String, rendered: Bool) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(title)
        .font(.headline)
        .frame(maxWidth: .infinity, alignment: .center)

      Group {
        if rendered {
          HStack(alignment: .top, spacing: 8) {
            if showsLineNumbers {
              Text(lineNumbers(for: markdown))
                .font(.body.monospaced())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
                .padding(.top, 10)

              lineNumberSeparator
            }

            RenderedMarkdownView(markdown: markdown, placeholder: "No content")
              .frame(maxWidth: .infinity, maxHeight: .infinity)
          }
          .padding(6)
        } else {
          ScrollView([.horizontal, .vertical]) {
            HStack(alignment: .top, spacing: 8) {
              if showsLineNumbers {
                Text(lineNumbers(for: markdown))
                  .font(.body.monospaced())
                  .foregroundColor(.secondary)
                  .multilineTextAlignment(.trailing)

                lineNumberSeparator
              }

              Text(markdown.isEmpty ? "No content" : markdown)
                .font(.body.monospaced())
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(6)
          }
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.secondary.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 2))
    }
  }

  private func lineNumbers(for text: String) -> String {
    let count = max(text.components(separatedBy: .newlines).count, 1)
    return (1...count).map(String.init).joined(separator: "\n")
  }

  private var lineNumberSeparator: some View {
    Rectangle()
      .fill(Color.secondary.opacity(0.3))
      .frame(width: 1)
      .padding(.vertical, 4)
  }
}
