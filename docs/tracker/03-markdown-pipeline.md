---
type: Playbook
title: "03 \u2014 Markdown Pipeline (Token + Chunk)"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 03 — Markdown Pipeline (Token + Chunk)

## Token model

- [x] Implement token types: translatable/protected/structural
- [x] Implement stable token IDs (`T1`, `T2`, ...)
- [x] Implement reconstruct + reconstructWithTranslations
- [x] Guarantee deterministic token ordering and round-trip reconstruction

## Preparation flow

- [x] Preprocess line endings/custom tags/options
- [ ] AST parser integration (`swift-markdown`)
- [x] Classification parity with approved rules from `08`
- [x] Headings/list prefixes/blockquote markers remain structural while visible text stays translatable
- [x] Links keep label text translatable while protecting destination/title payloads
- [ ] Inline code, fenced code, HTML blocks, and autolinks stay protected
- [x] Fallback path to regex protection pipeline when AST-first processing is unsafe

## Chunk translation flow

- [x] Chunk only translatable tokens
- [x] Respect `maxCharsPerChunk`
- [x] Marker format parity (`MLMD_TOKEN_<id>` + configurable marker)
- [x] Split on explicit line boundaries when required by parity behavior
- [x] Guard against marker collisions with user content
- [x] Parse translated chunks back to token map
- [x] Per-token recovery if marker corruption/reordering occurs
- [ ] Preserve edge whitespace around protected segments

## Explain output

- [x] Return processing mode (AST or regex fallback)
- [ ] Return token/chunk/protected counts
- [ ] Return prepared markdown and diagnostics payload
- [ ] Ensure explain output is derived from the same preparation logic as real translation

## Exit Criteria

- [ ] Golden tests pass for mixed markdown cases
- [ ] Roundtrip preserves markdown structure in test corpus
- [ ] Marker recovery tests pass for malformed/stripped/reordered markers
