# AGENTS.md

Guidance for AI coding agents working in this repository.

## Repository overview

- `Sources/MLKitMarkdownTranslator/` contains the core Swift package for translating Markdown while preserving structure.
- `Tests/MLKitMarkdownTranslatorTests/` contains unit tests for tokenization, chunking, reconstruction, and facade behavior.
- `Adapter/MLKitMarkdownTranslatorMLKitAdapter/` contains the ML Kit adapter package.
- `Example/ExampleApp/` contains the SwiftPM/xtool iOS example app.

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

Example app build/deploy with xtool must be run from the example app directory because `xtool.yml` lives in `Example/ExampleApp/`:

```bash
cd Example/ExampleApp
xtool dev run --configuration debug --all
```

Do not run `xtool dev` from the repository root; it will not find the example app configuration.
When using automation tools, set the command working directory to `/home/godsarmy/github/mlkit-markdown-translator-ios/Example/ExampleApp` instead of prefixing the command from the repo root.

## Commit guidance

- Use concise imperative commit messages, matching the existing style.
- Before committing, check `git status --short` and review both staged and unstaged diffs.
- Commit only relevant files for the requested change.
