# 02 — Public API Contract (Swift)

## Tasks

- [ ] Create `MLKitMarkdownTranslator` async-first facade
- [ ] Create `MarkdownTranslationOptions` as a Swift struct with validation
- [ ] Create timing/result types (`TranslationTimingReport`, `TranslationResult`)
- [ ] Create stable error model (`TranslationErrorCode`, `TranslationError`)
- [ ] Create explain DTOs (tokens/chunks/protected/mode)
- [ ] Define `ProcessingMode` (`astTokenStream`, `regexFallback`)
- [ ] Define `TranslationEngine` protocol in the core package

## API behavior checks

- [ ] `translateMarkdown(...)` async path defined
- [ ] `explainMarkdown(...)` sync/async path defined
- [ ] Source==target fast path defined
- [ ] Public names frozen for v1
- [ ] Backward-compatible defaults for all approved v1 options
- [ ] Callback helpers are optional/deferred, not the primary contract

## Exit Criteria

- [ ] API compiles without adapter implementation internals
- [ ] API review completed (small + stable surface)
- [ ] Parity scope is documented against the approved v1 feature set
