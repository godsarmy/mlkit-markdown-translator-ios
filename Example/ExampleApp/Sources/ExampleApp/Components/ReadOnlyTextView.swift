import SwiftUI

#if canImport(UIKit)
  import UIKit

  struct ReadOnlyTextView: UIViewRepresentable {
    let text: String
    let placeholder: String

    func makeUIView(context: Context) -> UITextView {
      let textView = UITextView()
      textView.isEditable = false
      textView.isSelectable = true
      textView.isScrollEnabled = true
      textView.alwaysBounceVertical = true
      textView.backgroundColor = .clear
      textView.font = UIFont.monospacedSystemFont(ofSize: UIFont.labelFontSize, weight: .regular)
      textView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
      textView.textContainer.lineFragmentPadding = 0
      textView.dataDetectorTypes = []
      return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
      if text.isEmpty {
        textView.text = placeholder
        textView.textColor = .secondaryLabel
      } else {
        textView.text = text
        textView.textColor = .label
      }
    }
  }
#else
  struct ReadOnlyTextView: View {
    let text: String
    let placeholder: String

    var body: some View {
      ScrollView {
        Text(text.isEmpty ? placeholder : text)
          .font(.body.monospaced())
          .foregroundColor(text.isEmpty ? .secondary : .primary)
          .textSelection(.enabled)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(8)
      }
    }
  }
#endif
