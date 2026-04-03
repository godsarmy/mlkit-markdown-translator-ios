# 01 — Project Foundation

## Tasks

- [x] Confirm `08-consolidated-master-plan.md` Phase 0 is fully signed off
- [x] Create root `Package.swift` for the pure Swift core package
- [x] Create `Sources/MLKitMarkdownTranslator/` and `Tests/MLKitMarkdownTranslatorTests/`
- [ ] Create `Example/` app workspace
- [x] Add `Example/Podfile` with `pod 'GoogleMLKit/Translate', '8.0.0'`
- [ ] Create adapter target that depends on Pods and the core package
- [ ] Wire sample app to the local core package and adapter target

## Architecture setup

- [x] Lock minimum deployment target to iOS 15.5 in package and workspace settings
- [x] Define module boundaries: API, Markdown, Model, Support, Adapter, Example
- [x] Keep ML Kit imports isolated to `Adapter/` only
- [x] Confirm no app-specific logic enters the core package
- [x] Confirm no ML Kit-specific logic leaks into markdown/token/chunk code

## Exit Criteria

- [x] `swift build` succeeds for the core package
- [x] `swift test` succeeds for bootstrap tests
- [ ] Sample workspace builds with Pods installed
- [ ] Empty translator facade is callable from the sample through the adapter boundary
