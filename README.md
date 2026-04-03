# mlkit-markdown-translator-ios
iOS core package for translating Markdown via ML Kit while preserving structure.

## Planned lint/format workflow

- Format source trees with `swift format --recursive Sources Tests`
- Run `swiftlint lint` (pending installation in the CI/toolchain)
- Validate generated markdown fixtures remain stable via `swift test`
