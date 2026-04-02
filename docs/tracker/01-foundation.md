# 01 — Project Foundation

## Tasks

- [ ] Create `library/` as Swift Package (or framework target)
- [ ] Create `sample/` app project/workspace
- [ ] Wire sample app to local library package
- [ ] Add ML Kit iOS dependencies (`MLKitTranslate`, `MLKitCommon`)
- [ ] Add base docs folder: `docs/`

## Architecture setup

- [ ] Define module boundaries: API, markdown, engine, model
- [ ] Keep ML Kit imports isolated to engine layer only
- [ ] Confirm no app-specific logic enters library module

## Exit Criteria

- [ ] Sample builds with linked library
- [ ] Empty translator facade callable from sample
