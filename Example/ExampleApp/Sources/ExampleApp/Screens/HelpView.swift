import SwiftUI

struct HelpView: View {
  var body: some View {
    List {
      Section {
        Text("1. Choose a Source language and a Target language.")
        Text(
          "2. If a model is missing, open Manage Language Models and tap Download selected model.")
        Text("3. Enter text in Source Markdown and tap Translate.")
      } header: {
        Text("Quick Start")
      } footer: {
        Text("Tap Explain and open Protected to see which parts of your Markdown are preserved.")
      }

      Section("Feedback") {
        Link(
          "Report an Issue",
          destination: URL(
            string: "https://github.com/godsarmy/mlkit-markdown-translator-ios/issues")!
        )
        Link(
          "Open Project Page",
          destination: URL(string: "https://github.com/godsarmy/mlkit-markdown-translator-ios")!
        )
      }
    }
    .navigationTitle("Help & Feedback")
  }
}
