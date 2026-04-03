# iOS Clone Plan (Trackable)

This repository uses a layered tracker system.

## How to use this tracker set

1. Start with `tracker/08-consolidated-master-plan.md`.
2. Complete the **Phase 0 sign-off** there before implementation starts.
3. Execute `tracker/00-overview.md` through `tracker/07-release-readiness.md` in numeric order.
4. Mark each checkbox as work completes.
5. Do not move to the next file until all **Exit Criteria** are checked.
6. If any tracker file conflicts with `08-consolidated-master-plan.md`, **`08` wins** and the child tracker must be updated before work continues.

## Recommended repository layout

- `Package.swift` (pure Swift core package)
- `Sources/` and `Tests/` (core library)
- `Adapter/` (ML Kit adapter target)
- `Example/` (workspace + sample app + Podfile)
- `docs/` (API + architecture + parity + tracker)

## Tracker files

- `tracker/00-overview.md` — program goals and deliverables
- `tracker/01-foundation.md` — repo, package, workspace, adapter boundaries
- `tracker/02-public-api.md` — stable public contracts
- `tracker/03-markdown-pipeline.md` — preprocessing, tokenization, chunking, explain
- `tracker/04-mlkit-engine.md` — ML Kit adapter and model lifecycle
- `tracker/05-sample-app.md` — sample app parity work
- `tracker/06-testing-validation.md` — tests, smoke checks, diagnostics
- `tracker/07-release-readiness.md` — docs, hardening, release prep
- `tracker/08-consolidated-master-plan.md` — top-level source of truth and sign-off gate
