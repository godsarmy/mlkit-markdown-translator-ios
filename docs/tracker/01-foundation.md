# 01 — Project Foundation

## Tasks

- [ ] Confirm `08-consolidated-master-plan.md` Phase 0 is fully signed off
- [ ] Create root `Package.swift` for the pure Swift core package
- [ ] Create `Sources/MLKitMarkdownTranslator/` and `Tests/MLKitMarkdownTranslatorTests/`
- [ ] Create `Example/` app workspace
- [ ] Add `Example/Podfile` with `pod 'GoogleMLKit/Translate', '8.0.0'`
- [ ] Create adapter target that depends on Pods and the core package
- [ ] Wire sample app to the local core package and adapter target

## Architecture setup

- [ ] Lock minimum deployment target to iOS 15.5 in package and workspace settings
- [ ] Define module boundaries: API, Markdown, Model, Support, Adapter, Example
- [ ] Keep ML Kit imports isolated to `Adapter/` only
- [ ] Confirm no app-specific logic enters the core package
- [ ] Confirm no ML Kit-specific logic leaks into markdown/token/chunk code

## Exit Criteria

- [ ] `swift build` succeeds for the core package
- [ ] `swift test` succeeds for bootstrap tests
- [ ] Sample workspace builds with Pods installed
- [ ] Empty translator facade is callable from the sample through the adapter boundary
