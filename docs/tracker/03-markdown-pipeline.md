# 03 — Markdown Pipeline (Token + Chunk)

## Token model

- [ ] Implement token types: translatable/protected/structural
- [ ] Implement stable token IDs (`T1`, `T2`, ...)
- [ ] Implement reconstruct + reconstructWithTranslations

## Preparation flow

- [ ] Preprocess line endings/custom tags/options
- [ ] AST parser integration (`swift-markdown` or chosen parser)
- [ ] Span classification parity with Android rules
- [ ] Fallback path to regex protection pipeline

## Chunk translation flow

- [ ] Chunk only translatable tokens
- [ ] Respect `maxCharsPerChunk`
- [ ] Marker format parity (`MLMD_TOKEN_<id>` + configurable marker)
- [ ] Parse translated chunks back to token map
- [ ] Per-token recovery if marker corruption occurs
- [ ] Preserve edge whitespace around protected segments

## Explain output

- [ ] Return processing mode (AST or regex fallback)
- [ ] Return token/chunk/protected counts
- [ ] Return prepared markdown and diagnostics payload

## Exit Criteria

- [ ] Golden tests pass for mixed markdown cases
- [ ] Roundtrip preserves markdown structure in test corpus
