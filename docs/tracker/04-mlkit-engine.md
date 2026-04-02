# 04 — ML Kit iOS Engine Adapter

## Engine contract

- [ ] Create `TranslationEngine` protocol for library core
- [ ] Implement `MlKitTranslationEngine` adapter
- [ ] Keep markdown logic independent from ML Kit classes

## ML Kit integration tasks

- [ ] Map BCP-47 tags via `TranslateLanguage.fromLanguageTag`
- [ ] Build `TranslatorOptions(sourceLanguage:targetLanguage:)`
- [ ] Cache translators by language pair (`src->tgt`)
- [ ] Run `downloadModelIfNeeded(...)` before translate path
- [ ] Execute `translate(_:completion:)` with ordering guarantees

## Model management tasks

- [ ] Expose downloaded-model check via `ModelManager`
- [ ] Implement explicit model download (with conditions)
- [ ] Implement model delete path
- [ ] Handle iOS built-in English special case

## Error handling

- [ ] Map model-not-downloaded into library error code
- [ ] Map network/model/runtime errors into stable error model
- [ ] Include actionable failure messages

## Exit Criteria

- [ ] Known language pair translation works end-to-end
- [ ] Download/delete flow verified from sample app
