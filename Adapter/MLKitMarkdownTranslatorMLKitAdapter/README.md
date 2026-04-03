# MLKit Adapter

This directory is reserved for the ML Kit adapter target that wraps the `MLKitMarkdownTranslator` core package.

Keep all ML Kit imports and lifecycle touches (model download/delete, error mapping, adapter serialization) inside this folder so the core package remains ML Kit-free.

## Phase 6 adapter responsibilities

- Normalize BCP-47 tags (e.g., `TranslateLanguage.fromLanguageTag`) before requesting translators.
- Download/delete models through the adapter-managed `ModelManager` and honor configured download conditions.
- Map ML Kit errors into the core stable error model (`TranslationErrorCode`) and surface diagnostics.
- Serialize access to ML Kit translators so only one translation task per language pair runs at a time.
