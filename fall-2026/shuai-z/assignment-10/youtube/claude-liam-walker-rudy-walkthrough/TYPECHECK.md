# TYPECHECK.md — GATE T

Reel: `claude-liam-walker-rudy-walkthrough`  |  Checked: 2026-12-20T18:38  |  Overall: PASS  |  Beats checked: 24  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

> **§8.6 GOLDEN STRINGS:**

> - B00: headline 71 chars — adversarial overflow risk (golden LONGEST test fails at this length)
> - BHTF: headline 71 chars — adversarial overflow risk (golden LONGEST test fails at this length)
> - BOUT: headline 71 chars — adversarial overflow risk (golden LONGEST test fails at this length)

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 63px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| G01 | ? | — | no video | SKIP | — |
| G02 | ? | — | no video | SKIP | — |
| G03 | ? | — | no video | SKIP | — |
| G04 | ? | — | no video | SKIP | — |
| G05 | ? | — | no video | SKIP | — |
| S01 | ? | — | no video | SKIP | — |
| G06 | ? | — | no video | SKIP | — |
| G07 | ? | — | no video | SKIP | — |
| G08 | ? | — | no video | SKIP | — |
| G09 | ? | — | no video | SKIP | — |
| G10 | ? | — | no video | SKIP | — |
| G11 | ? | — | no video | SKIP | — |
| G12 | ? | — | no video | SKIP | — |
| G13 | ? | — | no video | SKIP | — |
| G14 | ? | — | no video | SKIP | — |
| G15 | ? | — | no video | SKIP | — |
| S02 | ? | — | no video | SKIP | — |
| BVD1 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BVD2 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BVD3 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BHTF | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| BOUT | ? | dark | min-size §8.1: min text-run height 44px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 0 | 0 |
| min-size §8.1 | 7 | 0 |
| overflow §8.2 | 7 | 0 |
| contrast §8.3 | 7 | 0 |
| contrast-local §8.3b | 7 | 0 |
| bbox-overlap §8.6b | 7 | 0 |
| card-clip §8.13 | 7 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 3 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
