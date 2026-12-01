---
type: Playbook
title: "02 \u2014 Public API Contract (Swift)"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 02 — Public API Contract (Swift)

## Tasks

- [x] Create `MLKitMarkdownTranslator` async-first facade
- [x] Create `MarkdownTranslationOptions` as a Swift struct with validation
- [x] Create timing/result types (`TranslationTimingReport`, `TranslationResult`)
- [x] Create stable error model (`TranslationErrorCode`, `TranslationError`)
- [x] Create explain DTOs (tokens/chunks/protected/mode)
- [x] Define `ProcessingMode` (`astTokenStream`, `regexFallback`)
- [x] Define `TranslationEngine` protocol in the core package

## API behavior checks

- [x] `translateMarkdown(...)` async path defined
- [x] `explainMarkdown(...)` sync/async path defined
- [x] Source==target fast path defined
- [x] Public names frozen for v1
- [x] Backward-compatible defaults for all approved v1 options
- [x] Callback helpers are optional/deferred, not the primary contract

## Exit Criteria

- [x] API compiles without adapter implementation internals
- [ ] API review completed (small + stable surface)
- [ ] Parity scope is documented against the approved v1 feature set
