# step-6-debug-view — the scorpion's debug view on F3 (R12)

Step 6 adds the debug view R12 asks for: the input action `toggle_ai_debug` (F3) shows or hides, on every scorpion, what it is deciding. The view is off at start, and turning it on must change no decision (brief F9). This folder holds the evidence the R12 test cannot give alone: every rule test run again with every view on, and five views broken on purpose.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the view, the test and the mutations and ran them on 2026-12-11, in our conversation, at `ed00bb74` plus the uncommitted step 6. Godot 4.7.2, macOS, Apple M3.

## The view

- `game/content/scorpion/scorpion_debug.gd` (`class_name ScorpionDebug`) on a new `AiDebug` node in `scorpion.tscn`: `visible = false`, `z_index = 100`, `process_mode = 3` (always, so F3 works while paused).
- `_unhandled_input` flips its own `visible` on `toggle_ai_debug`, as the HUD's F1 view does (`hud.gd:118-120`). It does not mark the event handled, so every scorpion's view hears the same press; all start off, so they stay in step.
- While visible, `_process` asks for a redraw and `_draw()` shows:
  - the state's name; for EMERGING, BURROWING and DEFEATED, which of its 24 ticks this is (`EMERGING 1/24` on the first, `24/24` on the last);
  - Rudy's distance, and "not in play" while he is not;
  - the 250 px wake circle and the 450 px lose circle, the one that matters in the current state drawn bright (wake while BURIED, lose while CHASING);
  - its territory, start x ± 300, as a bar under the ground line (R15);
  - in CHASING: a line to Rudy, the give-up count (`out 0.42 / 1.17 s`), and this tick's ground ray, green on ground and red over a gap.
- It reads only the scorpion's public fields, which the scorpion's own last tick wrote. It makes no query and writes nothing, and the scorpion reads nothing from it.

`scorpion.gd` gains five read-only things for it: `start_x`, `rudy_in_play` and `ticks_in_state` (getters over existing private variables), `sensed_rudy_at` (written in `_sense()`), and `probe_fresh` (false at the start of each chase step, true once the ray is cast). Nothing the scorpion decides reads them.

**What the view leaves out.** A defeated scorpion hides itself after its squash, and the view, a child of it, hides with it. A scorpion that cannot step this tick (Rudy straight above it, or it is at its territory's edge) casts no ray, so no ray is drawn; the territory bar shows why it waits.

## The R12 test (`game/tests/test_scorpion_r12_debug.tscn`)

- **R12.1**: on a fresh stretch the four views are hidden; F3 shows all four and F3 again hides them; the same while paused.
- **R12.2**: one scripted run of 900 ticks, twice from a fresh stretch, with the view off and then on. Rudy runs right until A is CHASING, runs left until he is at x 450, waits until A has given up and is BURIED again, is placed between D and the gap (a printed fixture), jumps it and stands on the far side while D waits at the edge. Every tick's line (Rudy's x, y, mode, hearts; each scorpion's state, x and facing) must match. On the run's last tick Rudy has 2 hearts, so it includes a hit. Both runs give SHA-1 `a0d5c72c…` over their 900 lines.
- **R12.3**: in the run with the view on, each view's first label line names its scorpion's state on every tick (3600 scorpion-ticks).

## Every rule test with every view on (`view-on/`)

The brief's evidence for R12 is "the rule tests pass with the view on and off". In a scratch copy of `game/`, the only change is that `AiDebug` starts visible (`view-on/view_on.diff`). The fourteen other rule tests were run there:

```bash
godot --headless --fixed-fps 60 --path <scratch>/game res://tests/test_scorpion_<rule>.tscn > evidence/step-6-debug-view/view-on/test_scorpion_<rule>_60fps.log 2>&1
```

All fourteen exit 0 with the same check counts, and their PASS, FAIL, INPUT, FIXTURE, TICKS and RESULT lines (the measured values included) have the same SHA-1 as the same lines in the view-off logs in `logs/` (`view-on/summary.txt`). R12 itself is not run there: its R12.1 asserts that the views start hidden.

## Mutations (`diffs/`, `logs/`, `summary.txt`)

Each mutation is a one- or two-line change in a scratch copy of `game/` (imported once), checked with `diff`; the copy's tests are the game's own.

| Mutation | What it breaks | Fails |
|---|---|---|
| `m25_view_resets_timer` | the view sets the scorpion's `out_ticks` to 0 while it is visible (F9: the view writes state) | **R12.2**: first difference at tick 286, A BURROWING with the view off and still CHASING with it on |
| `m26_view_starts_on` | `AiDebug` starts visible | **R12.1**: 4 shown at start, and each F3 hides them; part 2 then stops at its setup line |
| `m27_toggle_marked_handled` | the toggle calls `set_input_as_handled()`, so only the first view hears F3 | **R12.1**: 1 shown after F3; part 2 stops at its setup line |
| `m28_view_stops_when_paused` | `AiDebug` without `process_mode` always | **R12.1**: 0 shown after F3 while paused |
| `m29_label_shows_start_state` | the label names the scorpion's start state instead of its state | **R12.3**: first wrong at tick 84, A EMERGING, label "BURIED 1/24" |

Each exits 1 on an assertion, with no `SCRIPT ERROR`.

**What went wrong first.**
- m25 first stopped at a setup line ("the scripted run did not reach the far side of the gap"), not at R12.2: the test aborted the view-on run when it went differently from the plan. That hides the very difference R12.2 is for. The test now aborts only when the reference run, the one with the view off, fails to finish; the view-on run is always compared, and m25 fails R12.2 with the first differing tick.
- The first view counted a timed state's ticks from 0 (`EMERGING 0/24` to `23/24`), from the scorpion's `_ticks_in_state`. That is the off-by-one the brief's learner challenge 1 predicts, shown by the tool meant to help with it. It now shows which tick of the 24 this is, 1 to 24, as the scorpion's own emerge animation counts them (`(_ticks_in_state + 1) / EMERGE_TICKS`). The mutation logs here are from after the fix.
