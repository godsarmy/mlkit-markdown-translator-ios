---
type: Playbook
title: "05 \u2014 iOS Sample App (Parity UX)"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 05 — iOS Sample App (Parity UX)

## Main screen parity

- [ ] Markdown sample picker (local bundled files)
- [ ] Source/target language selectors
- [ ] Raw/rendered mode toggle
- [ ] Translate action with loading state
- [ ] Timing/report display
- [ ] Error display + retry path
- [ ] Sample app uses the approved core package + adapter architecture

## Model UX parity

- [ ] Download model button/state
- [ ] Delete model action with confirmation
- [ ] Download progress surfaced to user
- [ ] Translate button enabled only when model ready
- [ ] Model readiness and failure states are clearly visible

## Explain + options screens

- [ ] Explain screen with mode/counts/chunk/token/protected dumps
- [ ] Options screen with approved v1 parity options
- [ ] Input validation for token marker + chunk size

## Exit Criteria

- [ ] Manual demo flow works exactly as intended
- [ ] Same sample markdown files render/translate correctly
- [ ] Sample app validates the approved smoke-test language pair
