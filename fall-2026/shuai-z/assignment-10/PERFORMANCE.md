# PERFORMANCE — the frame budget on the final build

**How this file was made.** Claude Code (Claude Opus 5.5) ran both cost scripts and drafted this file on 2026-12-20, at my request. I read it before it was committed. The numbers are copied from the logs named below; none is typed from memory.

**Where and on what.** A clean clone of this branch at `aedfd87d`, outside the repository: the rehearsal for the clean clone of `a10` (`evidence/clean-clone-aedfd87d/`; `TEST-REPORT.md`, "Clean clone"). No game file has changed since. Godot `v4.7.2.stable.official.ed1daf0bf`, GL Compatibility, headless (the dummy renderer), `--fixed-fps 60`, macOS 15.1 on an Apple M3, under the scratch `HOME`. 2026-12-20.

**What these numbers are.** CPU time per frame, measured headless. The dummy renderer runs no particle process and draws nothing, so neither script measures GPU time (Assignment 6's `TEST-REPORT.md`, "The GPU price": the editor's Visual Profiler read 0.0 ms of GPU time in every row on this machine, which is not evidence of zero cost). I did not repeat that editor measurement for this assignment.

## The commands

```bash
scripts/run-test.sh cost_effects.gd 60 300      # Assignment 6's particle cost script
scripts/run-test.sh cost_scorpions.gd 60 300    # Assignment 9's AI cost script
```

Each runs 5 rounds per case: 60 warm-up frames, then 300 timed frames. Each case is the real `Main` (Level 1 for the effects) or Assignment 9's arena (the scorpions). Each was run in several fresh processes, because one process can be skewed by a single stall.

## Assignment 6's effects

| Case (ms of CPU per frame) | a6, session's run | a6, rerun | A10 baseline, `4a3029c8` | Final, run 1 | Final, run 2 | Final, run 3 |
|---|---|---|---|---|---|---|
| Empty scene (the control) | 0.0038 | 0.0038 | — | 0.0040 | 0.0040 | 0.0041 |
| Game, effects off, Rudy idle | 0.0507 | 0.0495 | — | 0.0570 | 0.0508 | 0.0511 |
| **Effect A − effects off** | **+0.0079** | **+0.0063** | **+0.0058** | **+0.0076** (overlap) | **+0.0065** (apart) | **+0.0081** (apart) |
| **Effect B − its running control** | **+0.0039** | **+0.0019** | **+0.0015** | **+0.0041** (overlap) | **+0.0028** (overlap) | **+0.0045** (overlap) |

"Overlap" and "apart" are the script's own verdict on the five round means: overlapping ranges mean the effect cannot be told from its control in that run.

**Reading it.**
- Both effects still cost under 0.01 ms of CPU per frame, as in Assignment 6, on a game that now has six levels, a save module, two menus and a pause line. The effects themselves did not change in this assignment.
- Effect A is told apart from the game without it in two of three runs; Effect B in none. A headless run still cannot tell Effect B from its control, as in Assignment 6.
- The game without effects now costs about 0.051–0.057 ms against a6's 0.050. Level 1 is what both measure, and the difference is within the spread between runs.
- Run 1's control (0.0570, sd 0.0146) was higher than runs 2 and 3; its differences are from that control.
- Logs: `evidence/clean-clone-aedfd87d/logs/game_cost_effects_60fps_scratch.log` (run 1), `game_cost_effects_run2.log` and `game_cost_effects_run3.log` beside it.

## Assignment 9's scorpions

The arena holds 8 scorpions, the most the design allows in one level, all CHASING within 450 px of Rudy, debug views off. The budget is **0.05 ms per scorpion per frame** (Assignment 9's brief).

| Process | Empty | Arena, 0 scorpions | Arena, 8 CHASING | Per scorpion (mean) | At most | Verdict |
|---|---|---|---|---|---|---|
| a9, 1 | 0.0036 | 0.0423 | 0.0771 | 0.0044 | 0.0047 | PASS |
| a9, 2 | 0.0034 | 0.0443 | 0.0779 | 0.0042 | 0.0046 | PASS |
| a9, 3 | 0.0035 | 0.0437 | 0.0775 | 0.0042 | 0.0047 | PASS |
| Final, 1 | 0.0037 | 0.0477 | 0.0813 | 0.0042 | 0.0048 | PASS |
| Final, 2 | 0.0035 | 0.1007 | 0.0821 | −0.0023 | 0.0064 | PASS, **not valid** (below) |
| Final, 3 | 0.0037 | 0.0425 | 0.0783 | 0.0045 | 0.0047 | PASS |
| Final, 4 | 0.0036 | 0.0421 | 0.0780 | 0.0045 | 0.0048 | PASS |

**Result.** About **0.0042–0.0045 ms per scorpion per frame**, at most 0.0048, against a9's 0.0042–0.0044 (at most 0.0047). Under a tenth of the budget. The scorpion's code has not changed since Assignment 9.

**Process 2 is not a valid measurement.** One frame of its empty arena took 76.8 ms (max 76.812, sd 1.98), a stall of the machine, not of the game. That one frame raised the control's mean from about 0.042 to 0.1007 ms, so "8 scorpions minus none" came out negative: −0.0023 ms per scorpion. The script still printed PASS, because a negative number is under the budget. Its medians, which one stall does not move, give about (0.076 − 0.042) / 8 ≈ 0.0043 ms. I ran a fourth process to replace it, and I count processes 1, 3 and 4.

**What this shows about the script.** Its PASS line cannot fail on a spike in the control: a stall there only lowers the per-scorpion figure. A reader has to look at the sd and max columns, or at the medians. I did not change the script; this is recorded as a limitation in `TEST-REPORT.md`.

Logs: `evidence/clean-clone-aedfd87d/logs/game_cost_scorpions_60fps_scratch.log` (process 1), and `game_cost_scorpions_run2.log` to `_run4.log` beside it. a9's numbers: `../assignment-9/TEST-REPORT.md`, "Price".

## Earlier measurements in this assignment

The same two scripts ran at every gate. Every result was within the spread above:

| When | Scorpions, per scorpion | Effect A | Effect B |
|---|---|---|---|
| Step 0 baseline, `4a3029c8` | 0.0043 (at most 0.0047) | +0.0058 | +0.0015 |
| Run 7 gate, `149ebc55` | 0.0044 | +0.0050 | +0.0017 |
| Run 8 gate, `5da58145` | 0.0043 | +0.0053 | +0.0014 (not told apart) |
| Final, `aedfd87d` | 0.0042–0.0045 | +0.0065 to +0.0081 | +0.0028 to +0.0045 (not told apart) |

## What these numbers do not cover

- **GPU time.** None was measured headless, and the editor's Visual Profiler was not run again. On this machine it read 0.0 ms of GPU in Assignment 6, which could not be evaluated.
- **Levels 2–6.** The effects script loads Level 1 and the scorpion script its arena. No cost script loads a later level, Voss, the snow wall or the archers. The levels' frame cost rests on my full playthrough (`TEST-REPORT.md`, "The whole game"), where I found the animation smooth ("动画是流畅的", "the animation was smooth"), which is an impression, not a measurement.
- **The Web.** No Web build exists (source-ready, `README.md`, "The export"), so no frame time in a browser was measured. My Assignment 8 pitch promised one; the pitch ledger marks it changed.
