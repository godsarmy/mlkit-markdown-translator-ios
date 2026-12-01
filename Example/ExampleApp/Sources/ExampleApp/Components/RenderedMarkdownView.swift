import Foundation
import SwiftUI

#if canImport(UIKit) && canImport(WebKit)
  import UIKit
  import WebKit

  struct RenderedMarkdownView: UIViewRepresentable {
    @Environment(\.colorScheme) private var colorScheme

    let markdown: String
    let placeholder: String
    var comparison: (sync: CompareScrollSync, pane: ComparePane)? = nil

    final class Coordinator {
      var markdown: String?
      var isDarkMode: Bool?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
      let configuration = WKWebViewConfiguration()
      configuration.defaultWebpagePreferences.allowsContentJavaScript = false

      let webView = WKWebView(frame: .zero, configuration: configuration)
      webView.isOpaque = false
      webView.backgroundColor = .clear
      webView.scrollView.backgroundColor = .clear
      webView.scrollView.alwaysBounceVertical = true
      if let comparison {
        webView.scrollView.showsHorizontalScrollIndicator = true
        webView.scrollView.isDirectionalLockEnabled = true
        comparison.sync.attach(webView.scrollView, to: comparison.pane)
      }
      return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
      let isPlaceholder = markdown.isEmpty
      let source = isPlaceholder ? placeholder : markdown
      let isDarkMode = colorScheme == .dark
      if comparison != nil {
        guard
          context.coordinator.markdown != markdown
            || context.coordinator.isDarkMode != isDarkMode
        else { return }
        context.coordinator.markdown = markdown
        context.coordinator.isDarkMode = isDarkMode
      }
      webView.loadHTMLString(
        MarkdownHtmlRenderer.render(
          source,
          isPlaceholder: isPlaceholder,
          isDarkMode: isDarkMode,
          allowsHorizontalOverflow: comparison != nil
        ),
        baseURL: nil
      )
    }
  }

  private enum MarkdownHtmlRenderer {
    static func render(
      _ markdown: String, isPlaceholder: Bool, isDarkMode: Bool, allowsHorizontalOverflow: Bool
    ) -> String {
      wrapHtmlDocument(
        body: markdownToHtml(markdown),
        isPlaceholder: isPlaceholder,
        theme: MarkdownRenderTheme(isDarkMode: isDarkMode),
        allowsHorizontalOverflow: allowsHorizontalOverflow
      )
    }

    private static func markdownToHtml(_ markdown: String) -> String {
      let lines =
        markdown
        .replacingOccurrences(of: "\r\n", with: "\n")
        .replacingOccurrences(of: "\r", with: "\n")
        .components(separatedBy: "\n")

      var html: [String] = []
      var paragraph: [String] = []
      var unorderedItems: [String] = []
      var orderedItems: [String] = []
      var blockquoteLines: [String] = []
      var codeLines: [String] = []
      var inCodeFence = false

      func flushParagraph() {
        guard !paragraph.isEmpty else { return }
        html.append("<p>" + paragraph.map(renderInline).joined(separator: "<br />\n") + "</p>")
        paragraph.removeAll()
      }

      func flushUnorderedList() {
        guard !unorderedItems.isEmpty else { return }
        html.append("<ul>" + unorderedItems.map { "<li>\($0)</li>" }.joined() + "</ul>")
        unorderedItems.removeAll()
      }

      func flushOrderedList() {
        guard !orderedItems.isEmpty else { return }
        html.append("<ol>" + orderedItems.map { "<li>\($0)</li>" }.joined() + "</ol>")
        orderedItems.removeAll()
      }

      func flushBlockquote() {
        guard !blockquoteLines.isEmpty else { return }
        html.append(
          "<blockquote>" + blockquoteLines.map(renderInline).joined(separator: "<br />\n")
            + "</blockquote>"
        )
        blockquoteLines.removeAll()
      }

      func flushCodeBlock() {
        guard !codeLines.isEmpty else { return }
        html.append("<pre><code>\(escapeHtml(codeLines.joined(separator: "\n")))</code></pre>")
        codeLines.removeAll()
      }

      func flushAllBlocks() {
        flushParagraph()
        flushUnorderedList()
        flushOrderedList()
        flushBlockquote()
      }

      for line in lines {
        let trimmed = line.trimmingCharacters(in: .whitespaces)

        if trimmed.hasPrefix("```") {
          if inCodeFence {
            flushCodeBlock()
            inCodeFence = false
          } else {
            flushAllBlocks()
            inCodeFence = true
          }
          continue
        }

        if inCodeFence {
          codeLines.append(line)
          continue
        }

        if trimmed.isEmpty {
          flushAllBlocks()
          continue
        }

        if let heading = heading(in: trimmed) {
          flushAllBlocks()
          html.append("<h\(heading.level)>\(renderInline(heading.text))</h\(heading.level)>")
          continue
        }

        if trimmed.hasPrefix(">") {
          flushParagraph()
          flushUnorderedList()
          flushOrderedList()
          blockquoteLines.append(String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces))
          continue
        }

        if let listText = unorderedListItem(in: trimmed) {
          flushParagraph()
          flushOrderedList()
          flushBlockquote()
          unorderedItems.append(renderInline(listText))
          continue
        }

        if let listText = orderedListItem(in: trimmed) {
          flushParagraph()
          flushUnorderedList()
          flushBlockquote()
          orderedItems.append(renderInline(listText))
          continue
        }

        flushUnorderedList()
        flushOrderedList()
        flushBlockquote()
        paragraph.append(line)
      }

      if inCodeFence {
        flushCodeBlock()
      }
      flushAllBlocks()
      return html.joined(separator: "\n")
    }

    private static func heading(in line: String) -> (level: Int, text: String)? {
      guard line.hasPrefix("#") else { return nil }
      let level = line.prefix { $0 == "#" }.count
      guard (1...6).contains(level), line.dropFirst(level).hasPrefix(" ") else { return nil }
      return (level, String(line.dropFirst(level + 1)))
    }

    private static func unorderedListItem(in line: String) -> String? {
      for marker in ["- ", "* ", "+ "] where line.hasPrefix(marker) {
        return String(line.dropFirst(marker.count))
      }
      return nil
    }

    private static func orderedListItem(in line: String) -> String? {
      guard let dotIndex = line.firstIndex(of: ".") else { return nil }
      let number = line[..<dotIndex]
      let afterDot = line[line.index(after: dotIndex)...]
      guard Int(number) != nil, afterDot.hasPrefix(" ") else { return nil }
      return String(afterDot.dropFirst())
    }

    private static func renderInline(_ text: String) -> String {
      var result = ""
      var index = text.startIndex

      while index < text.endIndex {
        if text[index] == "`",
          let end = text[text.index(after: index)...].firstIndex(of: "`")
        {
          let code = String(text[text.index(after: index)..<end])
          result += "<code>\(escapeHtml(code))</code>"
          index = text.index(after: end)
          continue
        }

        if text[index] == "[",
          let closeLabel = text[index...].firstIndex(of: "]"),
          closeLabel < text.index(before: text.endIndex),
          text[text.index(after: closeLabel)] == "(",
          let closeUrl = text[text.index(after: closeLabel)...].firstIndex(of: ")")
        {
          let label = String(text[text.index(after: index)..<closeLabel])
          let urlStart = text.index(closeLabel, offsetBy: 2)
          let url = String(text[urlStart..<closeUrl])
          result += "<a href='\(escapeAttribute(url))'>\(escapeHtml(label))</a>"
          index = text.index(after: closeUrl)
          continue
        }

        result += escapeHtml(String(text[index]))
        index = text.index(after: index)
      }

      return result
    }

    private static func escapeHtml(_ text: String) -> String {
      text
        .replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
    }

    private static func escapeAttribute(_ text: String) -> String {
      escapeHtml(text)
        .replacingOccurrences(of: "'", with: "&#39;")
        .replacingOccurrences(of: "\"", with: "&quot;")
    }

    private static let comparisonStyles = """
      body {
        width: max-content;
        min-width: 100%;
        white-space: nowrap;
        word-break: normal;
        overflow-wrap: normal;
        -webkit-text-size-adjust: 100%;
      }
      code { white-space: pre; }
      pre { overflow-x: visible; }
      table { display: table; width: auto; overflow-x: visible; }
      """

    private static func wrapHtmlDocument(
      body: String,
      isPlaceholder: Bool,
      theme: MarkdownRenderTheme,
      allowsHorizontalOverflow: Bool
    ) -> String {
      """
      <!doctype html>
      <html>
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="color-scheme" content="light dark">
        <style>
          html, body {
            color: \(isPlaceholder ? theme.placeholderText : theme.text);
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            font-size: 15px;
            line-height: 1.6;
            padding: 0;
            margin: 0;
            background: transparent;
            word-break: break-word;
            overflow-wrap: anywhere;
          }
          h1, h2, h3, h4, h5, h6 {
            line-height: 1.3;
            margin: 0.9em 0 0.45em;
            font-weight: 700;
          }
          h1 { font-size: 2em; }
          h2 { font-size: 1.5em; }
          h3 { font-size: 1.25em; }
          h4 { font-size: 1.1em; }
          h5 { font-size: 1em; }
          h6 { font-size: 0.9em; opacity: 0.9; }
          p, ul, ol, blockquote, pre, table { margin: 0.75em 0; }
          ul, ol { padding-left: 1.35em; }
          blockquote {
            margin-left: 0;
            padding: 0.2em 0 0.2em 0.9em;
            border-left: 3px solid \(theme.border);
            opacity: 0.95;
          }
          a { color: \(theme.link); text-decoration: none; }
          code {
            white-space: pre-wrap;
            background: \(theme.codeBackground);
            color: \(theme.codeText);
            border-radius: 6px;
            padding: 0.15em 0.35em;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
          }
          pre {
            background: \(theme.codeBackground);
            border-radius: 8px;
            padding: 10px;
            overflow-x: auto;
          }
          pre code { padding: 0; background: transparent; }
          table { border-collapse: collapse; width: 100%; display: block; overflow-x: auto; }
          th, td { border: 1px solid \(theme.border); padding: 6px 8px; text-align: left; }
          th { background: \(theme.tableHeaderBackground); }
          img { max-width: 100%; height: auto; }
          \(allowsHorizontalOverflow ? comparisonStyles : "")
          hr { border: 0; border-top: 1px solid \(theme.border); margin: 1em 0; }
        </style>
      </head>
      <body>
        \(body)
      </body>
      </html>
      """
    }
  }

  private struct MarkdownRenderTheme {
    let text: String
    let placeholderText: String
    let link: String
    let border: String
    let codeBackground: String
    let codeText: String
    let tableHeaderBackground: String

    init(isDarkMode: Bool) {
      if isDarkMode {
        text = "#F2F2F7"
        placeholderText = "#8E8E93"
        link = "#0A84FF"
        border = "#48484A"
        codeBackground = "#2C2C2E"
        codeText = "#F2F2F7"
        tableHeaderBackground = "#2C2C2E"
      } else {
        text = "#1C1C1E"
        placeholderText = "#8E8E93"
        link = "#007AFF"
        border = "#C7C7CC"
        codeBackground = "#F2F2F7"
        codeText = "#3A3A3C"
        tableHeaderBackground = "#F2F2F7"
      }
    }
  }

#else
  struct RenderedMarkdownView: View {
    let markdown: String
    let placeholder: String

    var body: some View {
      ScrollView {
        Text(markdown.isEmpty ? placeholder : markdown)
          .font(.body.monospaced())
          .foregroundColor(markdown.isEmpty ? .secondary : .primary)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(8)
      }
    }
  }
#endif
