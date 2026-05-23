import SwiftUI

struct ContentView: View {
  @StateObject private var appState = AppState()

  var body: some View {
    NavigationView {
      List {
        NavigationLink("Translate Markdown") {
          TranslatorView()
        }

        NavigationLink("Translation Options") {
          TranslationOptionsView()
        }

        NavigationLink("Manage Models") {
          ModelManagementView()
        }

        NavigationLink("Explain Markdown") {
          ExplainMarkdownView()
        }

        NavigationLink("Side-by-Side Compare") {
          SideBySideCompareView()
        }

        NavigationLink("Help") {
          HelpView()
        }
      }
      .navigationTitle("ML Markdown")

      TranslatorView()
    }
    .environmentObject(appState)
  }
}
