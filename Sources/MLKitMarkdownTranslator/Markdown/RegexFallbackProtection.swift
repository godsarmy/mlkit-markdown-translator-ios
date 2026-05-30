import Foundation

public struct RegexFallbackProtection {
  public struct Placeholder: Equatable {
    public let id: String
    public let placeholder: String
    public let original: String
    public let reason: String

    public init(id: String, placeholder: String, original: String, reason: String) {
      self.id = id
      self.placeholder = placeholder
      self.original = original
      self.reason = reason
    }
  }

  public struct Result {
    public let processedMarkdown: String
    public let placeholders: [Placeholder]
    public let protectedSegments: [ExplainProtectedSegment]

    public init(
      processedMarkdown: String, placeholders: [Placeholder],
      protectedSegments: [ExplainProtectedSegment]
    ) {
      self.processedMarkdown = processedMarkdown
      self.placeholders = placeholders
      self.protectedSegments = protectedSegments
    }
  }

  public static func protect(markdown: String, options: MarkdownTranslationOptions) -> Result {
    var generator = PlaceholderGenerator()
    var recorder = PlaceholderRecorder()
    var processed = protectFencedCode(in: markdown, generator: &generator, recorder: &recorder)
    processed = protectInlineCode(in: processed, generator: &generator, recorder: &recorder)
    if options.protectAutolinks {
      processed = protectAutolinks(in: processed, generator: &generator, recorder: &recorder)
    }
    processed = protectEscapedMarkdownCharacters(
      in: processed, characters: options.escapedMarkdownCharactersToProtect, generator: &generator,
      recorder: &recorder)
    processed = protectLinkDestinations(in: processed, generator: &generator, recorder: &recorder)
    processed = protectTableSyntax(in: processed, generator: &generator, recorder: &recorder)

    return Result(
      processedMarkdown: processed,
      placeholders: recorder.placeholders,
      protectedSegments: recorder.placeholders.map { placeholder in
        ExplainProtectedSegment(
          id: placeholder.id, text: placeholder.original, reason: placeholder.reason)
      }
    )
  }

  public static func restore(processedMarkdown: String, placeholders: [Placeholder]) -> String {
    return placeholders.reduce(processedMarkdown) { current, placeholder in
      current.replacingOccurrences(of: placeholder.placeholder, with: placeholder.original)
    }
  }

  private struct PlaceholderGenerator {
    mutating func createTemplate(original: String, reason: String) -> PlaceholderTemplate {
      let uniqueSuffix = UUID().uuidString
      let placeholder = "@@MLMD_FALLBACK_\(uniqueSuffix)@@"
      return PlaceholderTemplate(placeholder: placeholder, original: original, reason: reason)
    }
  }

  private struct PlaceholderTemplate {
    let placeholder: String
    let original: String
    let reason: String
  }

  private struct PlaceholderRecorder {
    private(set) var placeholders: [Placeholder] = []

    mutating func record(template: PlaceholderTemplate) {
      let id = "F\(placeholders.count + 1)"
      let placeholder = Placeholder(
        id: id, placeholder: template.placeholder, original: template.original,
        reason: template.reason)
      placeholders.append(placeholder)
    }
  }

  private static func protectFencedCode(
    in markdown: String, generator: inout PlaceholderGenerator, recorder: inout PlaceholderRecorder
  ) -> String {
    var output = ""
    var index = markdown.startIndex
    let endIndex = markdown.endIndex
    var inFence = false
    var buffer = ""

    while index < endIndex {
      let lineEnd = markdown[index...].firstIndex(of: "\n") ?? endIndex
      let lineRange = index..<lineEnd
      let line = String(markdown[lineRange])
      let newline = lineEnd < endIndex ? "\n" : ""
      index = lineEnd < endIndex ? markdown.index(after: lineEnd) : lineEnd
      let trimmed = line.trimmingCharacters(in: .whitespaces)

      if !inFence, trimmed.hasPrefix("```") {
        inFence = true
        buffer = line + newline
        continue
      }

      if inFence {
        buffer += line + newline
        if trimmed.hasPrefix("```") {
          let template = generator.createTemplate(
            original: buffer, reason: "Regex fallback fenced code")
          recorder.record(template: template)
          output += template.placeholder
          inFence = false
          buffer = ""
        }
        continue
      }

      output += line + newline
    }

    if !buffer.isEmpty {
      let template = generator.createTemplate(
        original: buffer, reason: "Regex fallback fenced code")
      recorder.record(template: template)
      output += template.placeholder
    }

    return output
  }

  private static func protectInlineCode(
    in markdown: String, generator: inout PlaceholderGenerator, recorder: inout PlaceholderRecorder
  ) -> String {
    guard let regex = try? NSRegularExpression(pattern: "`[^`\n]+`", options: []) else {
      return markdown
    }
    return replaceMatches(
      in: markdown, with: regex, captureGroup: 0, generator: &generator, recorder: &recorder,
      reason: "Regex fallback inline code")
  }

  private static func protectAutolinks(
    in markdown: String, generator: inout PlaceholderGenerator, recorder: inout PlaceholderRecorder
  ) -> String {
    guard
      let regex = try? NSRegularExpression(pattern: "<https?://[^>]+>", options: [.caseInsensitive])
    else {
      return markdown
    }
    return replaceMatches(
      in: markdown, with: regex, captureGroup: 0, generator: &generator, recorder: &recorder,
      reason: "Regex fallback autolink")
  }

  private static func protectLinkDestinations(
    in markdown: String, generator: inout PlaceholderGenerator, recorder: inout PlaceholderRecorder
  ) -> String {
    guard
      let regex = try? NSRegularExpression(
        pattern: #"(!?\[[^\]]+\]\()\s*([^)]+?)\s*(\))"#, options: [])
    else {
      return markdown
    }
    return replaceMatches(
      in: markdown, with: regex, captureGroup: 2, generator: &generator, recorder: &recorder,
      reason: "Regex fallback link destination")
  }

  private static func protectTableSyntax(
    in markdown: String, generator: inout PlaceholderGenerator, recorder: inout PlaceholderRecorder
  ) -> String {
    var output = ""
    var index = markdown.startIndex
    let endIndex = markdown.endIndex

    while index < endIndex {
      let lineEnd = markdown[index...].firstIndex(of: "\n") ?? endIndex
      let lineRange = index..<lineEnd
      let line = String(markdown[lineRange])
      let newline = lineEnd < endIndex ? "\n" : ""
      index = lineEnd < endIndex ? markdown.index(after: lineEnd) : lineEnd

      if isTableLine(line) {
        let template = generator.createTemplate(
          original: line, reason: "Regex fallback table syntax")
        recorder.record(template: template)
        output += template.placeholder
      } else {
        output += line
      }
      output += newline
    }

    if markdown.hasSuffix("\n"), output.last != "\n" {
      output.append("\n")
    }

    return output
  }

  private static func protectEscapedMarkdownCharacters(
    in markdown: String,
    characters: String,
    generator: inout PlaceholderGenerator,
    recorder: inout PlaceholderRecorder
  ) -> String {
    guard !characters.isEmpty else {
      return markdown
    }
    let escaped = NSRegularExpression.escapedPattern(for: characters)
    guard let regex = try? NSRegularExpression(pattern: #"\\["# + escaped + #"]"#, options: [])
    else {
      return markdown
    }
    return replaceMatches(
      in: markdown, with: regex, captureGroup: 0, generator: &generator, recorder: &recorder,
      reason: "Regex fallback escaped markdown")
  }

  private static func replaceMatches(
    in markdown: String,
    with regex: NSRegularExpression,
    captureGroup: Int,
    generator: inout PlaceholderGenerator,
    recorder: inout PlaceholderRecorder,
    reason: String
  ) -> String {
    var working = markdown
    let matches = regex.matches(in: working, range: NSRange(working.startIndex..., in: working))
      .reversed()
    var stageTemplates: [PlaceholderTemplate] = []
    for match in matches {
      guard let targetRange = Range(match.range(at: captureGroup), in: working) else {
        continue
      }
      let original = String(working[targetRange])
      let template = generator.createTemplate(original: original, reason: reason)
      working.replaceSubrange(targetRange, with: template.placeholder)
      stageTemplates.append(template)
    }
    for template in stageTemplates.reversed() {
      recorder.record(template: template)
    }
    return working
  }

  private static func isTableLine(_ line: String) -> Bool {
    let trimmed = line.trimmingCharacters(in: .whitespaces)
    guard !trimmed.isEmpty else {
      return false
    }
    if trimmed.contains("|") {
      return true
    }
    let separatorPattern = "^[:=-]+[:=-|\\s]+$"
    if let regex = try? NSRegularExpression(pattern: separatorPattern, options: []) {
      let range = NSRange(trimmed.startIndex..., in: trimmed)
      if regex.firstMatch(in: trimmed, options: [], range: range) != nil {
        return true
      }
    }
    return false
  }
}
