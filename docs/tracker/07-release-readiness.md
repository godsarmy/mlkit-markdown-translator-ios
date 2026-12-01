---
type: Playbook
title: "07 \u2014 Release Readiness & Documentation"
description: Historical planning checklist for the initial iOS port.
status: deprecated
---

# 07 — Release Readiness & Documentation

## Documentation

- [ ] Write `docs/api.md`
- [ ] Write `docs/architecture.md`
- [ ] Write `docs/parity.md` (Android ↔ iOS mapping)
- [ ] Add quickstart for integrating the core package + ML Kit-backed app/workspace flow
- [ ] Document the current ML Kit packaging limitation on iOS

## Hardening

- [ ] Validate memory behavior under large markdown input
- [ ] Validate large chunk counts + recovery path
- [ ] Validate model lifecycle edge cases (download/delete/race)
- [ ] Validate example workspace build path after `pod install`

## Final sign-off checklist

- [ ] Public API frozen for v1
- [ ] `08-consolidated-master-plan.md` and `00-07` are synchronized
- [ ] Sample app demo script passes
- [ ] Known limitations documented
- [ ] Version/tagging plan prepared

## Exit Criteria

- [ ] Stakeholder sign-off complete
- [ ] Ready to cut first iOS release
