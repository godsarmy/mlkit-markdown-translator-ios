import Foundation

enum SampleMarkdown {
  struct Sample: Identifiable, Hashable {
    let id: String
    let title: String
    let resourceName: String
  }

  static let samples: [Sample] = [
    Sample(id: "simple.md", title: "simple.md", resourceName: "simple"),
    Sample(id: "large-prose.md", title: "large-prose.md", resourceName: "large-prose"),
    Sample(
      id: "complex-structure.md", title: "complex-structure.md", resourceName: "complex-structure"),
    Sample(
      id: "basic-syntax-edge-cases.md", title: "basic-syntax-edge-cases.md",
      resourceName: "basic-syntax-edge-cases"),
    Sample(
      id: "mixed-worst-case.md", title: "mixed-worst-case.md", resourceName: "mixed-worst-case"),
    Sample(id: "huge-document.md", title: "huge-document.md", resourceName: "huge-document"),
    Sample(id: "full-markdown.md", title: "full-markdown.md", resourceName: "full-markdown"),
  ]

  static var document: String {
    markdown(for: samples[0])
  }

  static func markdown(id: String) -> String {
    guard let sample = samples.first(where: { $0.id == id }) else {
      return document
    }

    return markdown(for: sample)
  }

  private static func markdown(for sample: Sample) -> String {
    #if SWIFT_PACKAGE
      let bundle = Bundle.module
    #else
      let bundle = Bundle.main
    #endif
    guard let url = bundle.url(forResource: sample.resourceName, withExtension: "md") else {
      return "# \(sample.title)\n\nUnable to load bundled sample markdown."
    }

    do {
      return try String(contentsOf: url, encoding: .utf8).removingFinalLineTerminator()
    } catch {
      return "# \(sample.title)\n\nUnable to read bundled sample markdown."
    }
  }
}

extension String {
  fileprivate func removingFinalLineTerminator() -> String {
    if hasSuffix("\r\n") {
      return String(dropLast(2))
    }
    if hasSuffix("\n") || hasSuffix("\r") {
      return String(dropLast())
    }
    return self
  }
}
