enum SampleMarkdown {
  static let document = """
    # ML Kit Markdown Translator
    This sample demonstrates **Markdown-preserving translation**.

    - Headings and lists stay intact.
    - `inline code` and fenced code blocks are protected.
    - Links such as [Swift](https://swift.org) remain valid.

    ```swift
    let message = "Do not translate code literals"
    print(message)
    ```

    > The example app currently uses the xtool-compatible ML Kit adapter stub.
    """
}
