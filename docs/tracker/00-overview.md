# 00 — Overview & Parity Scope

## Status

- [ ] New iOS repo created
- [ ] Owner assigned
- [ ] Start date added
- [ ] Target release date added

## Objective

Build an iOS Swift library + sample app with the same markdown-preserving translation behavior as Android:

- AST/token-first markdown handling
- chunk-based translation with marker-based reconstruction
- ML Kit iOS on-device translation
- sample app with equivalent user flows

## Android-to-iOS parity targets

- [ ] Public API parity (translate, explain, options, timing)
- [ ] Pipeline parity (tokenize → chunk → translate → recover → reconstruct)
- [ ] Fallback parity (regex protection/restore)
- [ ] Sample UX parity (raw/rendered toggle, model download/delete, options, explain)

## Deliverables

- [ ] `library/` Swift package/framework
- [ ] `sample/` app
- [ ] `docs/api.md`
- [ ] `docs/architecture.md`
- [ ] `docs/parity.md`

## Exit Criteria

- [ ] All tracker files 01–07 completed
- [ ] Final parity document signed off
