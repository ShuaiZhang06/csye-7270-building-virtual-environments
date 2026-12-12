# FILM-REVIEW — The Sand Scorpion's State Machine.

Review of the master by Claude Code (Claude Opus 5.5), 2026-12-11 and 12. Claude drafted this file. shuai-z has not watched the master yet: that is the review that counts.

**Update, 2026-12-12 (Claude Code, at shuai-z's request).** shuai-z watched the master and reported: "看完了，没有问题。" (Claude's translation: "I have watched it; no problem.") They did not say point by point what they checked, so this records the film as watched and accepted.

**Master:** `exports/landscape/claude-liam-walker-rudy-scorpion.mp4`, not in git (MP4s stay out). 716.3 s (11 min 56 s); 3840 × 2160, H.264, 30 fps, yuv420p; AAC, 48 kHz, stereo; 132,147,889 bytes. SHA-256 `a88de2a11efd054c06948b518adb9aef13b6302f7f170d033dba733fbef2d298`, the same in the toolkit's receipt (`exports/landscape/claude-liam-walker-rudy-scorpion.verified.json`, status `ready`).

Segments: open 39.3 s, explain 109.8 s, show 312.6 s, try 120.1 s, close 134.2 s (`SHOTLIST.md`).

## Gates

| Gate | When | Result |
| --- | --- | --- |
| `./art godot-waikthrough --check` | before the scene render, and again after the master | PASS both times: 20 features, 3 captures at 3840 × 2160 whose SHA-256 values match `coverage.json` (`_check.log`, `_check2.log`) |
| Preflight stills (`remotion_scenes.py --stills`) | before the render: every Remotion beat at 25, 50 and 95 % | every cued code line on screen, nothing clipped, after the fixes in [`DEFECTS.md`](DEFECTS.md) rows 7 and 10 |
| Gate T (`type_check.py`) | first step of `./art final` | PASS |
| Gate V (`final_frame_check.py`) | on the compiled candidate | first compile refused: 2 MAJOR `underfill` on BVD2 (row 12). After the fix: 66 frames, 0 BLOCKER, 0 MAJOR, every declared text region measured (`REPORT.md`, `contact_sheet.png`) |

## Corrections made before the master

The defects found, their causes and their fixes are in [`DEFECTS.md`](DEFECTS.md), rows 1–12. Four of them were found by looking or reading, and no gate would have caught them:
- **Row 7, code panels.** The workbench does not scroll, and the first excerpts cut off lines the narration cues. Found in the preflight stills.
- **Row 8, chips.** The provenance chip ran into the "CAPTURED BY CLAUDE …" chip. Found in contact sheets of the gameplay media.
- **Row 10, claims.** An independent fact-check by a subagent found 13 places where the narration or a card said more than the record (a wake tick, counter values the 30 fps footage never draws, who did what, Isla's wording). Each was checked and reworded before this render.
- **Row 11, this log.** Gate V writes `_qc/REPORT.md`, the path this defect log first used, and overwrote it. The log was rebuilt from the session record and now lives in `DEFECTS.md`.

Gate V found row 12 (BVD2 too sparse). The fix added what the card lacked, the fresh-clone walkthrough and its two fixes, rather than waiving the check.

## What I looked at in the master

`tools/sample_master.py` took three frames of every beat (10, 50 and 90 % of its slot) from the master itself, 99 frames in nine contact sheets (`_qc/frames/`, not in git), and I looked at every one:
- **Code beats (C01–C06, C01B, T01).** Readable at 4K; the highlighted line moves with the narration and is the cued line each time; no panel cuts a line, and C03's three notes fit.
- **Gameplay beats (S01–S08, T02, T06).** The two chips at the bottom left and the provenance chip at the bottom right never touch; every replay is labelled with its speed and "ENLARGED 2×"; every held last frame says "HELD FINAL FRAME · n s · no gameplay"; the F3 text in the enlarged replays is readable. The labels name only values the footage draws: S02 "EMERGING counts to 24 (30 fps draws every other tick)", S03 "out 1.25 / 1.27 s, the last drawn", T06 "EMERGING 2/24 … 24/24".
- **Cards (E01–E03, S09, T03–T05, T07, BVD1–3).** Nothing clipped; S09's subtitle on two lines, clear of the cost column; BVD2 with its five lines.
- **Bookends.** B00 says it is a reconstructed prompt and gives the authorship line; B01 types its correction; BHTF's prompt is complete by its middle frame; the outro has the exact title and @NikBearBrown, with no subline.

Held frames: S03 3.6 s, S01 3.2 s, T02 2.4 s, S05 2.3 s, S04 1.8 s, S07 1.8 s, S08 1.5 s, S06 1.2 s, S02 0.9 s, T06 none.

Not checked by me: the film in motion. I looked at stills, not at playback, so a flicker, a stutter or a cut that lands badly between two sampled frames would not show here.

## Sound

- **Loudness**, EBU R128 on the master: integrated −24.5 LUFS, loudness range 6.2 LU, true peak −3.0 dBFS. Per beat, −24.9 to −23.6 LUFS, and the spoken outro −22.4 (`_qc/frames/loudness.txt`). No beat clips.
- **Pauses.** Nine stretches quieter than −50 dB for 1.5 s or more, each at a join between two beats: after B00, E01, E02, T03, T04, T05, T06 and T07, and the outro's 1.0 s tail. The longest is 2.8 s at T06 → T07, where the fixed starter's window plays on after the narration and the teaching projects have no sound.
- **Not checked by me:** how the film sounds to a listener: pronunciation beyond the fixes in row 3, pacing, and the level of the game's sound under the narration. I measured the audio; I did not listen to it.
