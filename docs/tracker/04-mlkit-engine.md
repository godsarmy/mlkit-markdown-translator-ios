---
type: Playbook
title: "04 \u2014 ML Kit iOS Adapter"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 04 — ML Kit iOS Adapter

## Adapter boundary

- [ ] Keep `TranslationEngine` protocol in the core package only
- [ ] Implement `MlKitTranslationEngine` in the adapter target
- [ ] Keep markdown logic independent from ML Kit classes

## ML Kit integration tasks

- [ ] Add Pod-backed ML Kit dependency path in the example workspace
- [ ] Map BCP-47 tags via `TranslateLanguage.fromLanguageTag`
- [ ] Build `TranslatorOptions(sourceLanguage:targetLanguage:)`
- [ ] Cache translators by language pair (`src->tgt`)
- [ ] Bridge ML Kit completion handlers to async/await
- [ ] Execute translation with serialized translator access (`actor` or equivalent)

## Model management tasks

- [ ] Expose downloaded-model check via `ModelManager`
- [ ] Implement explicit model download (with conditions)
- [ ] Implement model delete path
- [ ] Surface model download success/failure notifications to the sample app
- [ ] Define behavior when translate/download/delete/close overlap
- [ ] Honor approved download defaults (Wi-Fi preference, user-triggered flow)

## Error handling

- [ ] Map model-not-downloaded into library error code
- [ ] Map invalid-language, network, model, and runtime failures into stable error model
- [ ] Preserve underlying errors for diagnostics
- [ ] Include actionable failure messages

## Exit Criteria

- [ ] Known language pair translation works end-to-end
- [ ] Download/delete flow verified from sample app
- [ ] Translator lifecycle race tests pass
