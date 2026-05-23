import SwiftUI

struct ModelManagementView: View {
  @EnvironmentObject private var appState: AppState
  @State private var selectedAvailableLanguage: AppState.Language?
  @State private var selectedDownloadedLanguage: AppState.Language?
  @State private var languagePendingDeletion: AppState.Language?

  var body: some View {
    VStack(spacing: 16) {
      modelCard(title: "Available models") {
        modelList(
          languages: appState.availableModelLanguages,
          selectedLanguage: $selectedAvailableLanguage,
          emptyMessage: "All supported models are downloaded."
        )
      }

      Button("Download selected model") {
        guard let selectedAvailableLanguage else { return }
        Task {
          await appState.downloadLanguageModel(selectedAvailableLanguage)
          await appState.refreshAllModelStatuses()
          refreshSelections()
        }
      }
      .buttonStyle(.borderedProminent)
      .frame(maxWidth: .infinity)
      .disabled(appState.isWorking || selectedAvailableLanguage == nil)

      modelCard(title: "Downloaded models") {
        modelList(
          languages: appState.downloadedModelLanguages,
          selectedLanguage: $selectedDownloadedLanguage,
          emptyMessage: "No downloaded models found."
        )
      }

      Button("Delete selected model") {
        languagePendingDeletion = selectedDownloadedLanguage
      }
      .buttonStyle(.bordered)
      .frame(maxWidth: .infinity)
      .disabled(!canDeleteSelectedModel)

      modelStatusRow

      Spacer()
    }
    .padding()
    .navigationTitle("Models")
    .alert(
      "Delete downloaded language model?",
      isPresented: deleteConfirmationBinding
    ) {
      Button("Delete", role: .destructive) {
        guard let languagePendingDeletion else { return }
        Task {
          await appState.deleteLanguageModel(languagePendingDeletion)
          await appState.refreshAllModelStatuses()
          self.languagePendingDeletion = nil
          refreshSelections()
        }
      }
      Button("Cancel", role: .cancel) {
        languagePendingDeletion = nil
      }
    } message: {
      if let languagePendingDeletion {
        Text("Remove downloaded model for \(languagePendingDeletion.displayName) from this device?")
      }
    }
    .onAppear {
      Task {
        await appState.refreshAllModelStatuses()
        refreshSelections()
      }
    }
  }

  private var canDeleteSelectedModel: Bool {
    guard let selectedDownloadedLanguage else { return false }
    return !appState.isWorking && selectedDownloadedLanguage != appState.builtInModelLanguage
  }

  private var deleteConfirmationBinding: Binding<Bool> {
    Binding(
      get: { languagePendingDeletion != nil },
      set: { isPresented in
        if !isPresented {
          languagePendingDeletion = nil
        }
      }
    )
  }

  private var modelStatusRow: some View {
    HStack(spacing: 8) {
      if appState.isWorking {
        ProgressView()
      }

      Text(
        "\(appState.downloadedModelLanguages.count) downloaded, \(appState.availableModelLanguages.count) available"
      )
      .foregroundColor(.secondary)

      Spacer()
    }
    .font(.footnote)
    .padding(.horizontal, 12)
    .padding(.vertical, 10)
    .background(Color.secondary.opacity(0.08))
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func modelCard<Content: View>(
    title: String,
    @ViewBuilder content: () -> Content
  ) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(title)
        .font(.headline)
      content()
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color.secondary.opacity(0.08))
    .clipShape(RoundedRectangle(cornerRadius: 10))
  }

  private func modelList(
    languages: [AppState.Language],
    selectedLanguage: Binding<AppState.Language?>,
    emptyMessage: String
  ) -> some View {
    Group {
      if languages.isEmpty {
        Text(emptyMessage)
          .foregroundColor(.secondary)
          .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
      } else {
        ScrollView {
          LazyVStack(spacing: 4) {
            ForEach(languages) { language in
              modelRow(language: language, selectedLanguage: selectedLanguage)
            }
          }
        }
        .frame(height: 120)
      }
    }
  }

  private func modelRow(
    language: AppState.Language,
    selectedLanguage: Binding<AppState.Language?>
  ) -> some View {
    let isBuiltIn = language == appState.builtInModelLanguage
    let isSelected = selectedLanguage.wrappedValue == language

    return HStack {
      Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
        .foregroundColor(isSelected ? .accentColor : .secondary)
      Text(language.displayName)
        .foregroundColor(isBuiltIn ? .secondary : .primary)
      if isBuiltIn {
        Text("Built-in")
          .font(.caption)
          .foregroundColor(.secondary)
      }
      Spacer()
    }
    .padding(.vertical, 8)
    .padding(.horizontal, 6)
    .opacity(isBuiltIn ? 0.45 : 1)
    .contentShape(Rectangle())
    .onTapGesture {
      guard !isBuiltIn else { return }
      selectedLanguage.wrappedValue = language
    }
  }

  private func refreshSelections() {
    if selectedAvailableLanguage == nil
      || !appState.availableModelLanguages.contains(selectedAvailableLanguage!)
    {
      selectedAvailableLanguage = appState.availableModelLanguages.first
    }

    if selectedDownloadedLanguage == nil
      || !appState.downloadedModelLanguages.contains(selectedDownloadedLanguage!)
      || selectedDownloadedLanguage == appState.builtInModelLanguage
    {
      selectedDownloadedLanguage = appState.downloadedModelLanguages.first {
        $0 != appState.builtInModelLanguage
      }
    }
  }
}
