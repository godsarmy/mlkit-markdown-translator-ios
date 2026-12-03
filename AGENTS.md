# AGENTS.md

Guidance for AI coding agents working in this repository.

## Repository overview

- `Sources/MLKitMarkdownTranslator/` contains the core Swift package for translating Markdown while preserving structure.
- `Tests/MLKitMarkdownTranslatorTests/` contains unit tests for tokenization, chunking, reconstruction, and facade behavior.
- `Adapter/MLKitMarkdownTranslatorMLKitAdapter/` contains the ML Kit adapter package.
- `Example/ExampleApp/` contains the SwiftUI example app. The native target builds from `Example/ExampleApp.xcworkspace`.
- [The documentation index](docs/index.md) links to current setup, architecture, plans, and validation.

## Development rules

- Keep the core package platform-neutral where possible; iOS/UI code belongs in `Example/ExampleApp/` or adapter-specific targets.
- Preserve Markdown structure during translation. Do not translate protected syntax, links, code, tokens, or structural markers unless tests explicitly require it.
- Prefer small, focused changes with tests when modifying tokenizer, chunking, preprocessing, or reconstruction logic.
- Do not add network-dependent tests.
- Do not commit generated build artifacts such as `.build/`, `xtool/`, derived data, or packaged apps.

## Formatting

Use Swift format before committing Swift changes:

```bash
swift format --recursive --in-place Sources Tests Adapter Example
```

For a smaller scoped change, formatting only modified Swift files is acceptable.

## Validation

Core package tests:

```bash
swift test
```

Use the [native Xcode setup and device smoke test](docs/example-app.md) to build and validate the example app.

## Commit guidance

- Use concise imperative commit messages, matching the existing style.
- Before committing, check `git status --short` and review both staged and unstaged diffs.
- Commit only relevant files for the requested change.
