---
type: Playbook
title: "06 \u2014 Testing & Validation"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 06 — Testing & Validation

## Unit tests

- [ ] Tokenization/classification tests
- [ ] Reconstruction round-trip tests
- [ ] Chunk splitting tests
- [ ] Marker parse/recovery tests
- [ ] Whitespace preservation tests
- [ ] Regex fallback protect/restore tests
- [ ] Options validation and timing/report tests

## Integration tests

- [ ] Pipeline tests with mocked engine
- [ ] Golden fixtures for simple/complex/table/code-heavy markdown
- [ ] End-to-end smoke tests for approved language pair(s)
- [ ] Deterministic ordering across chunk translations
- [ ] Download/delete/translate/close race tests

## Quality gates

- [ ] Lint/format checks pass
- [ ] All tests pass on CI
- [ ] No high-severity diagnostics in changed files
- [ ] Core package builds/tests cleanly and sample workspace build path is verified

## Exit Criteria

- [ ] Test coverage includes all critical pipeline branches
- [ ] No blocking failures in smoke test scenarios
- [ ] No blocking failures in lifecycle/race scenarios
