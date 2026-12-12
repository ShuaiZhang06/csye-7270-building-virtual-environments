# TYPECHECK.md — GATE T

Reel: `claude-liam-walker-rudy-scorpion`  |  Checked: 2026-12-11T23:50  |  Overall: PASS  |  Beats checked: 33  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 102px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| E01 | ? | — | no video | SKIP | — |
| E02 | ? | — | no video | SKIP | — |
| E03 | ? | — | no video | SKIP | — |
| S01 | ? | — | no video | SKIP | — |
| C01 | ? | light | no-wordy-card §8.5: pull-quote (5 words ≤ 12) | PASS | — |
| C01B | ? | light | no-wordy-card §8.5: pull-quote (5 words ≤ 12) | PASS | — |
| S02 | ? | — | no video | SKIP | — |
| C02 | ? | light | no-wordy-card §8.5: pull-quote (3 words ≤ 12) | PASS | — |
| S03 | ? | — | no video | SKIP | — |
| C03 | ? | light | no-wordy-card §8.5: pull-quote (3 words ≤ 12) | PASS | — |
| S04 | ? | — | no video | SKIP | — |
| C04 | ? | light | no-wordy-card §8.5: pull-quote (3 words ≤ 12) | PASS | — |
| S05 | ? | — | no video | SKIP | — |
| C05 | ? | light | no-wordy-card §8.5: pull-quote (3 words ≤ 12) | PASS | — |
| S06 | ? | — | no video | SKIP | — |
| C06 | ? | light | no-wordy-card §8.5: pull-quote (7 words ≤ 12) | PASS | — |
| S07 | ? | — | no video | SKIP | — |
| S08 | ? | — | no video | SKIP | — |
| S09 | ? | — | no video | SKIP | — |
| T01 | ? | light | no-wordy-card §8.5: pull-quote (3 words ≤ 12) | PASS | — |
| T02 | ? | — | no video | SKIP | — |
| T03 | ? | — | no video | SKIP | — |
| T04 | ? | — | no video | SKIP | — |
| T05 | ? | — | no video | SKIP | — |
| T06 | ? | — | no video | SKIP | — |
| T07 | ? | — | no video | SKIP | — |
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
| no-wordy-card §8.5 | 8 | 0 |
| min-size §8.1 | 15 | 0 |
| overflow §8.2 | 15 | 0 |
| contrast §8.3 | 15 | 0 |
| contrast-local §8.3b | 15 | 0 |
| bbox-overlap §8.6b | 15 | 0 |
| card-clip §8.13 | 15 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 3 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
