import SwiftUI

struct ModelManagementView: View {
  @EnvironmentObject private var appState: AppState

  var body: some View {
    List {
      Section("Selected Pair") {
        LanguagePicker(title: "Source", selection: $appState.sourceLanguage)
        LanguagePicker(title: "Target", selection: $appState.targetLanguage)

        HStack {
          Button("Download Selected") {
            Task { await appState.downloadSelectedModel() }
          }
          .disabled(appState.isWorking)

          if let status = appState.selectedModelStatus {
            Text(status.isDownloaded ? "Downloaded" : "Missing")
              .foregroundColor(status.isDownloaded ? .green : .orange)
          }
        }
      }

      Section("Known Models") {
        ForEach(appState.modelStatuses) { status in
          HStack {
            VStack(alignment: .leading) {
              Text(status.title)
              Text(status.id)
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Spacer()

            Text(status.isDownloaded ? "Downloaded" : "Missing")
              .font(.caption)
              .foregroundColor(status.isDownloaded ? .green : .orange)

            Button(status.isDownloaded ? "Delete" : "Download") {
              Task {
                if status.isDownloaded {
                  await appState.deleteModel(source: status.source, target: status.target)
                } else {
                  await appState.downloadModel(source: status.source, target: status.target)
                }
              }
            }
            .disabled(appState.isWorking)
          }
        }
      }

      StatusBanner(message: appState.statusMessage, error: appState.errorMessage)
    }
    .navigationTitle("Models")
    .onAppear { Task { await appState.refreshAllModelStatuses() } }
  }
}
