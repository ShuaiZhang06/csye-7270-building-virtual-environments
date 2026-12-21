# TYPECHECK.md — GATE T

Reel: `claude-liam-walker-rudy-gdd`  |  Checked: 2026-12-20T19:27  |  Overall: PASS  |  Beats checked: 28  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 102px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| G01 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G02 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G03 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G04 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G05 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G06 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G07 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G08 | ? | — | no video | SKIP | — |
| G09 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G10 | ? | — | no video | SKIP | — |
| G11 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G12 | ? | — | no video | SKIP | — |
| G13 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G14 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G15 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G16 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G17 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G18 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| G19 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| L01 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| L02 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| BVD1 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BVD2 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BVD3 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BHTF | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| BOUT | ? | light | min-size §8.1: min text-run height 43px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 18 | 0 |
| min-size §8.1 | 25 | 0 |
| overflow §8.2 | 25 | 0 |
| contrast §8.3 | 25 | 0 |
| contrast-local §8.3b | 25 | 0 |
| bbox-overlap §8.6b | 25 | 0 |
| card-clip §8.13 | 25 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 3 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
