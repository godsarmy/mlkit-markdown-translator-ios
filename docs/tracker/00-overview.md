---
type: Playbook
title: "00 \u2014 Overview & Parity Scope"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 00 — Overview & Parity Scope

## Status

- [ ] New iOS repo created
- [ ] Owner assigned
- [ ] Approver assigned
- [ ] Start date added
- [ ] Target release date added
- [ ] Phase 0 in `08-consolidated-master-plan.md` approved

## Objective

Build an iOS Swift implementation with the same markdown-preserving translation behavior as Android, using the approved v1 architecture:

- pure Swift core package for markdown/token/chunk logic
- CocoaPods-backed ML Kit adapter target outside the core package
- AST/token-first markdown handling
- chunk-based translation with marker-based reconstruction
- sample app with equivalent user flows
- async-first public API on iOS 15.5+

## Android-to-iOS parity targets

- [ ] Public API parity (translate, explain, options, timing)
- [ ] Pipeline parity (tokenize → chunk → translate → recover → reconstruct)
- [ ] Fallback parity (regex protection/restore)
- [ ] Sample UX parity (raw/rendered toggle, model download/delete, options, explain)

## Architecture decisions inherited from `08`

- [ ] Core package contains no `MLKit*` imports
- [ ] ML Kit integration lives in adapter/workspace targets only
- [ ] Public API remains async-first
- [ ] Minimum deployment target is iOS 15.5
- [ ] Parity matrix is documented as must-match / acceptable deviation / deferred

## Deliverables

- [ ] Root `Package.swift` for pure Swift core package
- [ ] `Sources/` and `Tests/` for the core library
- [ ] `Adapter/` ML Kit adapter target
- [ ] `Example/` app/workspace
- [ ] `docs/api.md`
- [ ] `docs/architecture.md`
- [ ] `docs/parity.md`

## Exit Criteria

- [ ] `08-consolidated-master-plan.md` Phase 0 is signed off
- [ ] All tracker files 01–07 completed
- [ ] Final parity document signed off
