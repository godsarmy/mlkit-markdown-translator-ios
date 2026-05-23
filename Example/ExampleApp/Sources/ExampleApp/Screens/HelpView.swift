import SwiftUI

struct HelpView: View {
  var body: some View {
    List {
      Section("Workflow") {
        Text("1. Choose source and target languages.")
        Text("2. Download or mark the selected model as available.")
        Text("3. Enter Markdown and translate.")
        Text("4. Use Explain Markdown to inspect tokens, chunks, and protected segments.")
      }

      Section("xtool compatibility") {
        Text(
          "The example app is a SwiftPM app with one library product so xtool can build and install it."
        )
        Text(
          "ML Kit-specific code stays behind the adapter boundary. The current adapter is a deterministic stub that can compile without CocoaPods."
        )
      }

      Section("Android parity") {
        Text(
          "This app mirrors the Android sample's main translator, options, model management, explain, compare, and help screens."
        )
      }

      Section("Feedback") {
        Link(
          "Open Project Page",
          destination: URL(string: "https://github.com/godsarmy/mlkit-markdown-translator-ios")!
        )
        Link(
          "Send Feedback",
          destination: URL(
            string:
              "mailto:godsarmy@example.com?subject=MLKit%20Markdown%20Translator%20Feedback"
          )!
        )
      }
    }
    .navigationTitle("Help")
  }
}
