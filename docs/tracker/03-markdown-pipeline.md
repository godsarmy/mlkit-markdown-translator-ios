# 03 — Markdown Pipeline (Token + Chunk)

## Token model

- [ ] Implement token types: translatable/protected/structural
- [ ] Implement stable token IDs (`T1`, `T2`, ...)
- [ ] Implement reconstruct + reconstructWithTranslations
- [ ] Guarantee deterministic token ordering and round-trip reconstruction

## Preparation flow

- [ ] Preprocess line endings/custom tags/options
- [ ] AST parser integration (`swift-markdown`)
- [ ] Classification parity with approved rules from `08`
- [ ] Headings/list prefixes/blockquote markers remain structural while visible text stays translatable
- [ ] Links keep label text translatable while protecting destination/title payloads
- [ ] Inline code, fenced code, HTML blocks, and autolinks stay protected
- [ ] Fallback path to regex protection pipeline when AST-first processing is unsafe

## Chunk translation flow

- [ ] Chunk only translatable tokens
- [ ] Respect `maxCharsPerChunk`
- [ ] Marker format parity (`MLMD_TOKEN_<id>` + configurable marker)
- [ ] Split on explicit line boundaries when required by parity behavior
- [ ] Guard against marker collisions with user content
- [ ] Parse translated chunks back to token map
- [ ] Per-token recovery if marker corruption/reordering occurs
- [ ] Preserve edge whitespace around protected segments

## Explain output

- [ ] Return processing mode (AST or regex fallback)
- [ ] Return token/chunk/protected counts
- [ ] Return prepared markdown and diagnostics payload
- [ ] Ensure explain output is derived from the same preparation logic as real translation

## Exit Criteria

- [ ] Golden tests pass for mixed markdown cases
- [ ] Roundtrip preserves markdown structure in test corpus
- [ ] Marker recovery tests pass for malformed/stripped/reordered markers
