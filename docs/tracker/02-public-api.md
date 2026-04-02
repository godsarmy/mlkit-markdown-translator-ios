# 02 — Public API Contract (Swift)

## Tasks

- [ ] Create `MlKitMarkdownTranslator` facade
- [ ] Create `MarkdownTranslationOptions` + builder/config pattern
- [ ] Create timing types (`TranslationTimingReport`, listener/callback)
- [ ] Create error model (`TranslationException`, error codes)
- [ ] Create explain DTOs (tokens/chunks/protected/mode)

## API behavior checks

- [ ] `translateMarkdown(...)` async path defined
- [ ] `explainMarkdown(...)` sync/async path defined
- [ ] Source==target fast path defined
- [ ] Backward-compatible defaults for all options

## Exit Criteria

- [ ] API compiles without implementation internals
- [ ] API review completed (small + stable surface)
