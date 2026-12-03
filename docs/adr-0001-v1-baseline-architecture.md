---
type: Decision
title: "ADR-0001 \u2014 v1 Baseline Architecture and Delivery Decisions"
description: Original iOS architecture decision.
status: deprecated
superseded_by: architecture.md
---

# ADR-0001 — v1 Baseline Architecture and Delivery Decisions

> **Superseded.** This record captures the original iOS port decisions. See the [current architecture](architecture.md) and [native Xcode setup](example-app.md) for maintained guidance.

- Status: Approved baseline
- Date: 2026-04-02

## Context

The repository previously contained multiple overlapping iOS implementation plans with conflicting assumptions about packaging, API style, deployment target, and tracker flow.

The tracker set has now been consolidated around `docs/tracker/08-consolidated-master-plan.md`.

## Decision

For v1, the project will use the following baseline decisions:

1. **Packaging**
   - Ship a pure Swift core package for markdown/token/chunk logic.
   - Keep ML Kit outside the core package.
   - Use a CocoaPods-backed ML Kit adapter target for official integration.
   - Provide an example app/workspace that exercises the core package and adapter together.
   - v1 does not require a standalone SPM-distributed ML Kit adapter.

2. **Public API**
   - Use an async-first API.
   - Freeze the following primary names for v1:
     - `MLKitMarkdownTranslator`
     - `MarkdownTranslationOptions`
     - `TranslationResult`
     - `TranslationTimingReport`
     - `ExplainMarkdownResult`
     - `ProcessingMode`
     - `TranslationErrorCode`
     - `TranslationError`

3. **Platform baseline**
   - Minimum deployment target: iOS 15.5.
   - Apple toolchain compatibility baseline: Xcode 15.4.
   - At this stage, `xcodebuild` validation was deferred until a Mac was available.

4. **Parity scope**
   - Must-match:
     - markdown structure preservation pipeline
     - translate/explain result shape
     - stable error codes
     - model download/delete readiness flow
   - Acceptable deviation:
     - SwiftUI presentation details
     - exact timing precision
     - platform-specific wording
   - Deferred:
     - callback-first public API
     - long-tail Android flags not proven necessary for v1
     - standalone SPM ML Kit adapter

5. **v1 options and behavior**
   - Require explicit source language in the core public API.
   - Automatic source-language identification is out of core v1 scope and may be sample-only later.
   - Keep approved v1 options minimal:
     - `maxCharsPerChunk` default `400`
     - configurable token marker wrapper default `@@`
     - internal marker format `MLMD_TOKEN_<id>`

6. **Operational defaults**
   - CI baseline commands:
     - `swift build`
     - `swift test`
     - `pod install` in `Example/`
     - `xcodebuild`-based validation is deferred until a Mac device is available
   - Model download policy:
     - user-triggered only
     - Wi-Fi preferred by default
     - no implicit download during translate
     - deterministic `modelNotDownloaded` failure path
   - Mandatory early smoke-test language pair: `en -> es`

## Consequences

- Phase 1 implementation can proceed on a stable technical basis.
- Remaining Phase 0 governance items still require explicit owner/approver/release-date entry.
- `docs/tracker/08-consolidated-master-plan.md` remains the top-level source of truth.
