---
type: Playbook
title: "08 \u2014 Consolidated Master Plan"
description: Historical planning checklist for the initial iOS port.
status: deprecated
superseded_by: ../ios-completion-plan.md
---

# 08 — Consolidated Master Plan

> Added after reviewing `ios-implementation-plan-qwen.md`, `ios-implementation-plan-minimax.md`, `ios-implementation-plan-minov2.md`, and `docs/tracker/00-07`.
>
> **Use this file as the source of truth for planning, architecture, and execution sequencing.**

## Status

- [x] Existing draft plans reviewed
- [x] Existing tracker structure reviewed
- [x] Legacy root draft plans removed after consolidation
- [x] Owner assigned
- [x] Approver assigned
- [x] Start date added
- [x] Decision date added
- [x] Target release date added
- [x] Architecture decision approved

## Governance and sync rules

- [x] This file is the top-level implementation authority for scope, sequencing, and architecture
- [x] If this file changes, affected tracker files `00-07` are updated before implementation resumes
- [x] Each phase start requires owner acknowledgement and phase-exit review
- [x] Phase 0 completion requires explicit approver sign-off

## Canonical execution order

Use this order everywhere; if any other tracker file implies a different order, this order wins.

1. Phase 0 — Decision gates
2. Phase 1 — Foundation and boundaries
3. Phase 2 — Stable contracts before implementation details
4. Phase 3 — Markdown preprocessing and token model
5. Phase 4 — Chunking, marker parsing, and recovery
6. Phase 5 — Regex fallback path
7. Phase 6 — ML Kit adapter and model lifecycle
8. Phase 7 — Public facade orchestration
9. Phase 8 — Sample app parity
10. Phase 9 — Testing, hardening, and release

## Global success metrics

- [ ] `swift build` passes for the core package on CI
- [ ] `swift test` passes at 100% for agreed unit/integration/golden suites
- [ ] Structural-preservation fixtures pass at 100% on the agreed markdown corpus
- [ ] Example workspace builds cleanly after `pod install`
- [ ] ML Kit smoke translation succeeds for at least 1 preselected language pair with model download verified
- [ ] No error-level diagnostics remain in touched Swift files before phase completion
- [ ] Large-markdown stress scenario completes without crash, deadlock, or corrupted output; measured baseline is documented

## Phase 0 sign-off record

Fill this section before any implementation work starts.

- Owner: `godsarmycy@gmail.com`
- Approver: `godsarmycy@gmail.com`
- Start date: `2026-04-02`
- Decision date: `2026-04-02`
- Target release date: `2026-04-16`
- Phase 0 status: `Approved — Phase 1 may begin`

## Phase 0 sign-off checklist

All items below must be checked before Phase 1 begins.

### Governance

- [x] Owner is assigned
- [x] Approver is assigned
- [x] Start date is recorded
- [x] Decision date is recorded
- [x] Target release date is recorded
- [x] Phase 0 approval note is added to this file or linked from docs

### Architecture decisions

- [x] v1 packaging is approved: core package + ML Kit adapter + sample app
- [x] ML Kit stays outside the core package
- [x] Public API direction is approved: async-first
- [x] Minimum deployment target is approved: iOS 15.5
- [x] Adapter distribution expectation is decided for v1

### Product and parity scope

- [x] Public type names are frozen for v1
- [x] Android parity scope is classified into must-match / acceptable deviation / deferred
- [x] Approved options set for v1 is frozen
- [x] Source-language identification scope is decided

### Tooling and operational constraints

- [x] Apple toolchain baseline is selected for future Mac validation and current xtool compatibility
- [x] CI baseline commands are selected (`swift build`, `swift test`, sample build path)
- [x] Model download defaults are selected (`ModelDownloadConditions`, Wi-Fi preference, user-triggered flow)
- [x] Smoke-test language pair is selected for early validation

### Documentation and synchronization

- [x] ADR or decision note is written (`docs/adr-0001-v1-baseline-architecture.md`)
- [x] `docs/tracker/00-07` are reviewed for conflicts against this file
- [x] Any conflicting tracker items are updated or explicitly marked overridden by `08`
- [x] Old root draft plans are marked as reference-only, archived, or scheduled for removal

### Approval gate

- [x] Approver confirms Phase 0 is complete
- [x] Team agrees Phase 1 may begin

## Approved Phase 0 defaults

These are the Phase 0 decisions that were approved for implementation.

### Packaging and distribution

- **v1 packaging**: pure Swift core package + CocoaPods-backed ML Kit adapter target + example app
- **Adapter expectation for v1**: official workspace/app integration, not a standalone SPM-distributed adapter yet
- **Consumer-facing docs wording**: "core package + official ML Kit adapter integration"
- **v1 release rule**: v1 may ship without a standalone reusable SPM ML Kit adapter

### Public API and naming

- **Primary facade**: `MLKitMarkdownTranslator`
- **Primary config type**: `MarkdownTranslationOptions`
- **Primary result types**: `TranslationResult`, `TranslationTimingReport`, `ExplainMarkdownResult`
- **Primary diagnostics type**: `ProcessingMode`
- **Primary error types**: `TranslationErrorCode`, `TranslationError`
- **API style**: async-first; callback helpers optional and deferred

### Parity scope defaults

- **Must-match**: markdown structure preservation pipeline, translate/explain result shape, stable error codes, model download/delete readiness flow
- **Acceptable deviation**: SwiftUI presentation details, exact timing precision, platform-specific wording
- **Deferred**: callback-first API surface, long-tail Android flags not proven necessary for v1, standalone SPM ML Kit adapter

### Approved v1 defaults

- **Source language handling**: explicit source language required in the core public API; automatic identification is out of core v1 scope and may be sample-only later
- **Approved v1 options set**:
  - `maxCharsPerChunk` with default **400**
  - configurable token marker wrapper with default **`@@`**
  - internal marker format based on **`MLMD_TOKEN_<id>`**

### Tooling and validation defaults

- **Apple toolchain baseline**: Xcode 15.4 for future Mac validation; current Linux/device workflow uses `xtool`
- **CI baseline commands**:
  - `swift build`
  - `swift test`
  - `pod install` in `Example/`
  - `xtool dev` for current device-build/install validation on Linux
  - `xcodebuild` validation is deferred until a Mac device is available
- **Model download policy**: user-triggered only, Wi-Fi preferred by default, no implicit download during translate, deterministic `modelNotDownloaded` failure path
- **Mandatory early smoke-test pair**: English → Spanish (`en` → `es`)

## Final planning decisions to lock before coding

- [x] Use a **pure Swift core package** for markdown/token/chunk logic
- [x] Keep all **ML Kit imports outside the core package**
- [x] Implement the ML Kit integration as a **CocoaPods-backed adapter target** used by the sample app
- [x] Keep the public API **async-first**; add callback helpers only if later required
- [x] Set minimum deployment target to **iOS 15.5**
- [x] Legacy root draft plans have been removed after consolidation into this tracker set

## Recommended repository shape

This replaces the conflicting draft layouts.

```text
mlkit-markdown-translator-ios/
├── Package.swift                            # Core package only
├── Sources/
│   └── MLKitMarkdownTranslator/
│       ├── API/
│       ├── Markdown/
│       ├── Model/
│       └── Support/
├── Tests/
│   └── MLKitMarkdownTranslatorTests/
├── Adapter/
│   └── MLKitMarkdownTranslatorMLKitAdapter/ # Xcode target or framework target
├── Example/
│   ├── Podfile
│   ├── *.xcworkspace
│   └── ExampleApp/
├── docs/
│   ├── api.md
│   ├── architecture.md
│   ├── parity.md
│   └── tracker/
└── README.md
```

## Non-negotiable architecture rules

- [ ] No `MLKit*` imports in `Sources/`
- [ ] All markdown processing remains testable without ML Kit or network access
- [ ] Core translation flow depends on a `TranslationEngine` protocol, not ML Kit types
- [ ] Sample app owns model download/delete UX
- [ ] Adapter layer maps ML Kit errors into stable library error codes
- [ ] Adapter concurrency is isolated to one boundary (`actor` or equivalent serialized access)

## Corrections to the draft plans

- [ ] Use **async/await** as the primary API style; do not make callbacks the main facade
- [ ] Preserve **heading/list/blockquote syntax** as structural, but keep their visible text translatable
- [ ] Protect **link destinations** and other non-natural-language payloads; keep user-facing link text translatable
- [ ] Do not assume AST parse failure is the main fallback trigger; validate fallback with explicit failure injection/tests
- [ ] Do not assume direct Flexmark → `swift-markdown` node parity without fixture-based validation
- [ ] Do not assume translator/model lifecycle is race-free; test `translate`, `download`, `delete`, and `close` overlaps

## Execution map to existing tracker files

- `00-overview.md` → parity goal + deliverables
- `01-foundation.md` → repo setup + package/adapter/app boundaries
- `02-public-api.md` → public contracts only, no ML Kit details
- `03-markdown-pipeline.md` → preprocess, AST tokenization, chunking, fallback, explain
- `04-mlkit-engine.md` → adapter, model lifecycle, error mapping
- `05-sample-app.md` → SwiftUI demo parity
- `06-testing-validation.md` → unit/integration/golden/stress tests
- `07-release-readiness.md` → docs, hardening, parity sign-off

---

## Phase 0 — Decision gates

Phase 0 is now complete. The items below are the formal record of decisions that were approved.

### Scope and packaging

- [x] Confirm the shippable v1 is: **core package + ML Kit adapter + example app**
- [x] Confirm whether the adapter is internal-only for v1 or intended for public distribution later
- [x] Confirm whether consumer-facing docs should describe the package as "core + official ML Kit adapter integration"
- [x] Confirm whether release v1 is allowed without a fully reusable SPM-distributed ML Kit adapter

### API and parity

- [x] Freeze public naming (`MLKitMarkdownTranslator`, `TranslationResult`, `ExplainMarkdownResult`, etc.)
- [x] Decide whether all Android behavior flags ship in v1 or whether a small subset is intentionally deferred
- [x] Document the parity matrix: **must match**, **acceptable deviation**, **deferred**
- [x] Decide whether automatic source-language identification is in scope for v1 or sample-only

### Operational constraints

- [x] Lock iOS minimum to 15.5
- [x] Lock Apple toolchain baseline for future Mac validation and current xtool compatibility
- [x] Lock model download policy defaults (`ModelDownloadConditions`, Wi-Fi preference, user-triggered download)

### Exit criteria

- [x] ADR or decision note added to docs
- [x] No unresolved conflicts remain between tracker and draft plans

---

## Phase 1 — Foundation and boundaries

### Repository and package setup

- [x] Create root `Package.swift` for the pure Swift core only
- [x] Create `Sources/MLKitMarkdownTranslator/` and `Tests/MLKitMarkdownTranslatorTests/`
- [x] Add `apple/swift-markdown` dependency
- [x] Add CI steps for `swift build` and `swift test`
- [x] Add lint/format commands to CI or documented scripts

### Adapter and sample setup

- [ ] Create `Example/` Xcode workspace
- [x] Add `Podfile` with `pod 'GoogleMLKit/Translate', '8.0.0'`
- [ ] Create adapter target that depends on Pods and the core package
- [ ] Create sample app target that depends on the adapter and core package
- [ ] Verify the sample app can call an empty facade end-to-end

### Module boundaries

- [x] `API/` contains public types and stable contracts only
- [x] `Markdown/` contains preprocessing, tokenization, chunking, fallback, reconstruction
- [x] `Model/` contains tokens, chunks, explain models, timing models, result models
- [x] `Support/` contains utilities only; no feature logic leakage
- [x] ML Kit-specific types remain in `Adapter/`

### Exit criteria

- [x] `swift build` succeeds for the core package
- [x] `swift test` succeeds for empty or bootstrap tests
- [ ] Example workspace builds with Pods installed

---

## Phase 2 — Stable contracts before implementation details

### Public API surface

- [x] Define `MarkdownTranslationOptions` as a Swift struct with validation
- [x] Define `TranslationErrorCode` and `TranslationError`
- [x] Define `TranslationTimingReport` and `TranslationResult`
- [x] Define `ExplainMarkdownResult` and nested explain DTOs
- [x] Define `ProcessingMode` (`astTokenStream`, `regexFallback`)

### Core abstraction boundary

- [x] Define `TranslationEngine` protocol in the core package
- [x] Define model management abstraction only if required by the core public API
- [x] Keep the orchestrator dependent on protocols, not concrete adapter classes

### API behavior rules

- [x] `translateMarkdown` returns `TranslationResult` asynchronously
- [x] `explainMarkdown` runs without ML Kit and without network access
- [x] Source == target short-circuits immediately
- [x] Option validation fails early and predictably

### Exit criteria

- [x] Core package compiles with public types only
- [ ] API review completed before deeper implementation begins

---

## Phase 3 — Markdown preprocessing and token model

### Preprocessing

- [x] Normalize line endings (`CRLF` → `LF`)
- [ ] Normalize custom `<block>` tags only if parity requires it
- [ ] Make preprocessing behavior option-driven and testable

### Token model

- [x] Define token types: `translatable`, `protected`, `structural`
- [x] Define stable token IDs (`T1`, `T2`, ...)
- [x] Track original text and reconstruction order
- [ ] Track enough metadata for line-boundary-aware chunking

### Classification rules

- [x] Headings: marker structural, heading text translatable
- [x] Lists: prefix structural, item text translatable
- [x] Blockquotes: `>` prefix structural, quoted text translatable
- [x] Inline code and fenced code blocks protected
- [ ] HTML blocks and raw payloads protected
- [x] Links: label translatable, URL/title protected
- [ ] Autolinks protected
- [ ] Tables: preserve syntax; validate whether cell text can safely remain translatable under `swift-markdown`

### Reconstruction

- [x] Implement source round-trip reconstruction with no translations applied
- [x] Implement reconstruction with translated token map
- [x] Guarantee original token ordering is preserved

### Exit criteria

- [ ] Round-trip reconstruction matches source corpus
- [ ] Token classification fixtures pass for all major markdown constructs

---

## Phase 4 — Chunking, marker parsing, and recovery

### Chunk creation

- [x] Chunk only translatable tokens
- [x] Respect `maxCharsPerChunk`
- [x] Split on explicit line boundaries when required by parity behavior
- [x] Use deterministic marker format with configurable marker wrapper
- [x] Guard against marker collisions with user content

### Chunk parse rules

- [x] Parse translated chunk output back into token translations
- [ ] Preserve edge whitespace when configured
- [x] Detect malformed, stripped, reordered, or duplicated markers

### Recovery path

- [x] Fall back to per-token translation when chunk parsing is unsafe
- [x] Record recovery counts in timing/diagnostic output
- [x] Keep failure handling deterministic and testable

### Explain output

- [x] Include prepared markdown, token list, chunk list, protected segments, and mode
- [x] Ensure explain results are derived from the same logic as real translation prep

### Exit criteria

- [x] Marker parse success cases pass
- [x] Marker corruption and reorder tests pass
- [x] Recovery path is covered by tests and reflected in diagnostics

---

## Phase 5 — Regex fallback path

### Protection pipeline

- [x] Protect fenced code blocks
- [ ] Protect indented code blocks if parity requires it
- [x] Protect inline code
- [x] Protect autolinks
- [x] Protect link destinations and other fragile markdown payloads
- [x] Protect table syntax when AST-safe processing is not available

### Restoration

- [x] Restore protected placeholders after translation
- [x] Preserve surrounding whitespace and structure
- [x] Make placeholder generation collision-resistant

### Fallback orchestration

- [x] Use fallback when AST-first processing cannot produce a safe token stream
- [x] Make fallback mode visible through diagnostics and timing output

### Exit criteria

- [ ] Fallback fixtures pass for code-heavy and table-heavy markdown
- [ ] Restore path preserves original non-translatable content exactly

---

## Phase 6 — ML Kit adapter and model lifecycle

### Adapter implementation

- [ ] Implement `MlKitTranslationEngine` in the adapter target
- [ ] Normalize BCP-47 tags with `TranslateLanguage.fromLanguageTag`
- [ ] Cache translators by source-target language pair
- [ ] Short-circuit when source == target
- [ ] Bridge ML Kit completion handlers to async/await

### Model management

- [ ] Implement explicit model download API using `ModelManager`
- [ ] Implement downloaded-model check
- [ ] Implement delete-model path
- [ ] Surface download success/failure notifications to the sample app layer
- [ ] Honor default download conditions and avoid implicit large downloads

### Error mapping

- [ ] Map model-not-downloaded errors into stable library error codes
- [ ] Map invalid-language and runtime failures predictably
- [ ] Preserve underlying errors for diagnostics/logging

### Concurrency and lifecycle

- [ ] Serialize translator cache access with an `actor` or equivalent
- [x] Define behavior when `close()` races with in-flight translation
- [x] Define behavior when model delete/download races with translation
- [ ] Add cleanup/eviction strategy for memory-heavy translator instances

### Exit criteria

- [ ] Known language pair works end-to-end through the adapter
- [ ] Download/delete/check flows work from the sample app
- [ ] Race-condition tests pass for translator lifecycle operations

---

## Phase 7 — Public facade orchestration

### Main translator facade

- [x] Compose preprocessing, tokenization, chunking, adapter translation, and reconstruction
- [ ] Return timing breakdown for preparation, translation, restoration, and total time
- [ ] Expose explain path without requiring ML Kit
- [ ] Expose cleanup path for cached resources

### Behavioral guarantees

- [ ] AST-first path and regex fallback path both return the same result shape
- [x] Recovery path increments diagnostics consistently
- [ ] Structural markdown is preserved across headings, lists, blockquotes, code, links, and tables
- [ ] Failure modes are actionable and stable

### Exit criteria

- [ ] End-to-end translation tests pass with a mock engine
- [ ] End-to-end translation smoke tests pass with the ML Kit adapter

---

## Phase 8 — Sample app parity

### Main screen

- [ ] Source/target language pickers
- [ ] Bundled markdown sample selector
- [ ] Raw/rendered toggle for source and result views
- [ ] Translate action with loading state
- [ ] Timing/report display
- [ ] Error display with retry affordance

### Model UX

- [ ] Download model action
- [ ] Delete model action with confirmation
- [ ] Download progress and ready/not-ready state
- [ ] Translate action blocked until required model is ready

### Diagnostics and options

- [ ] Explain screen showing mode, prepared markdown, tokens, chunks, protected segments
- [ ] Options screen covering approved parity options
- [ ] Validation for token marker and chunk size inputs

### Sample assets

- [ ] Simple markdown sample
- [ ] Complex markdown sample
- [ ] Table-heavy markdown sample
- [ ] Code-heavy markdown sample

### Exit criteria

- [ ] Manual parity demo script passes
- [ ] Same sample corpus behaves correctly in raw and rendered modes

---

## Phase 9 — Testing, hardening, and release

### Unit tests

- [ ] Token classification tests
- [ ] Reconstruction tests
- [ ] Chunk splitting tests
- [ ] Marker parse/recovery tests
- [ ] Whitespace preservation tests
- [ ] Regex fallback protect/restore tests
- [ ] Options validation tests
- [ ] Timing/report tests

### Integration and golden tests

- [ ] Mock-engine pipeline tests
- [ ] Golden fixtures for simple, complex, tables, and code-heavy markdown
- [ ] ML Kit smoke tests for at least one known language pair
- [ ] Deterministic ordering tests across multi-chunk translations

### Stress and lifecycle tests

- [ ] Large markdown performance test
- [ ] Marker corruption stress test
- [ ] Translator cache cleanup test
- [ ] Download/delete/translate race tests
- [ ] `close()` during translation test

### Documentation and release work

- [ ] Write `docs/api.md`
- [ ] Write `docs/architecture.md`
- [ ] Write `docs/parity.md`
- [ ] Update `README.md` with architecture, install path, limitations, and sample usage
- [ ] Document current packaging limitation around ML Kit distribution on iOS
- [ ] Prepare first release checklist and version/tag plan

### Exit criteria

- [ ] `swift test` passes for the core package
- [ ] Example workspace builds after `pod install`
- [ ] All critical tracker files 01-07 are complete
- [ ] Known limitations are explicitly documented
- [ ] Ready for first implementation pass or release candidate, depending on scope sign-off

---

## Priority order inside implementation

1. Decision gates
2. Foundation + boundaries
3. Core contracts
4. Tokenization + reconstruction
5. Chunking + recovery
6. Regex fallback
7. ML Kit adapter
8. Public facade
9. Sample app
10. Hardening + release docs

## Defer unless proven necessary

- [ ] Callback-first public API
- [ ] Overly Java-like builder APIs when Swift struct configuration is enough
- [ ] Complex UI polish before parity behavior is stable
- [ ] Performance tuning before correctness and fixture parity are established
