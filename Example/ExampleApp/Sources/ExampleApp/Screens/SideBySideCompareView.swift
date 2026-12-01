import SwiftUI

#if canImport(UIKit)
  import UIKit
#endif

struct SideBySideCompareView: View {
  @EnvironmentObject private var appState: AppState
  @Environment(\.dismiss) private var dismiss
  #if canImport(UIKit)
    @StateObject private var scrollSync = CompareScrollSync()
    @State private var isScrollSyncEnabled = true
  #endif
  @State private var showsLineNumbers = false
  @State private var showsControls = true
  @State private var hideControlsTask: Task<Void, Never>?

  var body: some View {
    VStack(spacing: 0) {
      HStack(alignment: .top, spacing: 1) {
        comparePanel(
          title: "Source markdown",
          pane: .source,
          markdown: appState.sourceMarkdown,
          rendered: appState.showsRenderedMarkdown
        )

        comparePanel(
          title: "Translated markdown",
          pane: .translation,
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
      #if canImport(UIKit)
        iconControl(
          systemName: "arrow.up.arrow.down",
          isActive: isScrollSyncEnabled,
          accessibilityLabel: isScrollSyncEnabled
            ? "Disable synchronized vertical scrolling" : "Enable synchronized vertical scrolling"
        ) {
          isScrollSyncEnabled.toggle()
          scrollSync.setEnabled(isScrollSyncEnabled)
          showControlsTemporarily()
        }
      #endif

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

  private func comparePanel(
    title: String, pane: ComparePane, markdown: String, rendered: Bool
  ) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(title)
        .font(.headline)
        .frame(maxWidth: .infinity, alignment: .center)

      Group {
        if rendered {
          #if canImport(UIKit)
            RenderedMarkdownView(
              markdown: markdown, placeholder: "No content", comparison: (scrollSync, pane)
            )
            .padding(6)
          #else
            RenderedMarkdownView(markdown: markdown, placeholder: "No content")
              .padding(6)
          #endif
        } else {
          #if canImport(UIKit)
            CompareRawScrollView(sync: scrollSync, pane: pane, content: rawContent(markdown))
          #else
            ScrollView([.horizontal, .vertical]) {
              rawContent(markdown)
            }
          #endif
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.secondary.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 2))
    }
  }

  private func rawContent(_ markdown: String) -> some View {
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
        .fixedSize(horizontal: true, vertical: true)
    }
    .fixedSize()
    .padding(6)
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

enum ComparePane {
  case source
  case translation
}

#if canImport(UIKit)
  @MainActor
  final class CompareScrollSync: NSObject, ObservableObject, UIScrollViewDelegate {
    private weak var source: UIScrollView?
    private weak var translation: UIScrollView?
    private weak var lastDriver: UIScrollView?
    private weak var activeDriver: UIScrollView?
    private var isEnabled = true
    private var isApplyingOffset = false
    private var previousDriverY: CGFloat = 0

    func attach(_ scrollView: UIScrollView, to pane: ComparePane) {
      switch pane {
      case .source: source = scrollView
      case .translation: translation = scrollView
      }
      scrollView.delegate = self
    }

    func setEnabled(_ enabled: Bool) {
      isEnabled = enabled
      if enabled, let driver = lastDriver ?? source {
        synchronize(from: driver)
      }
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
      activeDriver = scrollView
      lastDriver = scrollView
      previousDriverY = scrollView.contentOffset.y
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate: Bool) {
      if !willDecelerate, activeDriver === scrollView {
        activeDriver = nil
      }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
      if activeDriver === scrollView {
        activeDriver = nil
      }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
      let y = scrollView.contentOffset.y
      guard !isApplyingOffset, activeDriver === scrollView, previousDriverY != y else { return }
      previousDriverY = y
      if isEnabled {
        synchronize(from: scrollView)
      }
    }

    private func synchronize(from driver: UIScrollView) {
      let follower: UIScrollView?
      if driver === source {
        follower = translation
      } else if driver === translation {
        follower = source
      } else {
        return
      }

      guard let follower, !follower.isTracking, !follower.isDragging else { return }
      let inset = follower.adjustedContentInset
      let minimum = -inset.top
      let maximum = max(
        minimum, follower.contentSize.height - follower.bounds.height + inset.bottom)
      let distance = max(0, driver.contentOffset.y + driver.adjustedContentInset.top)
      let y = min(maximum, minimum + distance)
      guard abs(follower.contentOffset.y - y) > 0.5 else { return }

      isApplyingOffset = true
      defer { isApplyingOffset = false }
      follower.setContentOffset(CGPoint(x: follower.contentOffset.x, y: y), animated: false)
    }
  }

  private struct CompareRawScrollView<Content: View>: UIViewControllerRepresentable {
    let sync: CompareScrollSync
    let pane: ComparePane
    let content: Content

    func makeUIViewController(context: Context) -> RawScrollController<Content> {
      let controller = RawScrollController(content: content)
      sync.attach(controller.scrollView, to: pane)
      return controller
    }

    func updateUIViewController(_ controller: RawScrollController<Content>, context: Context) {
      controller.updateContent(content)
    }
  }

  private final class RawScrollController<Content: View>: UIViewController {
    let scrollView = UIScrollView()
    private let host: UIHostingController<Content>
    private var widthConstraint: NSLayoutConstraint?
    private var heightConstraint: NSLayoutConstraint?

    init(content: Content) {
      host = UIHostingController(rootView: content)
      super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
      fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
      view = scrollView
      scrollView.contentInsetAdjustmentBehavior = .never
      scrollView.isDirectionalLockEnabled = true
      addChild(host)
      host.view.backgroundColor = .clear
      host.view.translatesAutoresizingMaskIntoConstraints = false
      scrollView.addSubview(host.view)
      let guide = scrollView.contentLayoutGuide
      let width = host.view.widthAnchor.constraint(equalToConstant: 0)
      let height = host.view.heightAnchor.constraint(equalToConstant: 0)
      widthConstraint = width
      heightConstraint = height
      NSLayoutConstraint.activate([
        width,
        height,
        host.view.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
        host.view.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
        host.view.topAnchor.constraint(equalTo: guide.topAnchor),
        host.view.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
      ])
      host.didMove(toParent: self)
      resizeContent()
    }

    func updateContent(_ content: Content) {
      host.rootView = content
      resizeContent()
    }

    private func resizeContent() {
      let size = host.sizeThatFits(
        in: CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
      widthConstraint?.constant = ceil(size.width)
      heightConstraint?.constant = ceil(size.height)
    }
  }
#endif
