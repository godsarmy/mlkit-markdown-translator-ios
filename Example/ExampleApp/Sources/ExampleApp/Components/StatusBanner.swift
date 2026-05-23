import SwiftUI

struct StatusBanner: View {
  let message: String?
  let error: String?

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      if let error, !error.isEmpty {
        Label(error, systemImage: "exclamationmark.triangle.fill")
          .foregroundColor(.red)
      }

      if let message, !message.isEmpty {
        Label(message, systemImage: "checkmark.circle.fill")
          .foregroundColor(.green)
      }
    }
    .font(.footnote)
  }
}
