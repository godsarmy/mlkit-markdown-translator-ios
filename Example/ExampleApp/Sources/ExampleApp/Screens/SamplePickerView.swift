import SwiftUI

struct SamplePickerView: View {
  @Environment(\.dismiss) private var dismiss
  @EnvironmentObject private var appState: AppState

  var body: some View {
    List(SampleMarkdown.samples) { sample in
      Button {
        appState.loadSample(id: sample.id)
        dismiss()
      } label: {
        HStack {
          Text(sample.title)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
          Spacer()
          if sample.id == appState.selectedSampleID {
            Image(systemName: "checkmark")
              .foregroundColor(.accentColor)
          }
        }
      }
    }
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .principal) {
        Text("Markdown examples")
          .font(.subheadline.weight(.semibold))
      }

      ToolbarItem(placement: .confirmationAction) {
        Button {
          dismiss()
        } label: {
          Image(systemName: "xmark")
        }
        .accessibilityLabel("Close")
      }
    }
  }
}
