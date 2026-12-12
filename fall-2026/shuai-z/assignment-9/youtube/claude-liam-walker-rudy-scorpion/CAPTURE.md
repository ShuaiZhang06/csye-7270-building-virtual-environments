# CAPTURE — how the film's gameplay was recorded

Claude Code recorded every take on 2026-12-11, at shuai-z's request ("现在开始", "start now", when asked whether to record), on shuai-z's Mac (Apple M3, macOS, a 5K display at scale 2). Each take is **scripted input, not a human playtest**, and the film labels it so on every gameplay frame. The assignment's human checks are shuai-z's own and are recorded in `../../TEST-REPORT.md`; the film quotes them and adds none.

## What was recorded

| Take | Project | What it plays | Frames (30 fps) | MP4 SHA-256 |
|---|---|---|---|---|
| `play-01` | a copy of `game/` at `98906be9` | Level 1 from the title to its end card; → into the desert stretch; F3; every scenario S1–S4, a fall and the reset, a touch, the end card and Enter again | 1970 (65.7 s) | in `coverage.json` |
| `try-01` | a copy of `teach/starter/` at `98906be9`, untouched | `scenes/e1_wake.tscn`: F3, Enter, D to 236.7 px; the scorpion stays BURIED | 208 (6.9 s) | in `coverage.json` |
| `try-02` | the same copy with the E1 fix of `try/02-e1-fix.diff` | the same scene and input: EMERGING at 246.0 px, CHASING 24 ticks later | 208 (6.9 s) | in `coverage.json` |

The MP4s and WAVs are not in git (`.gitignore`); their hashes are in `coverage.json`, and the logs, the driver and every script are.

## The copies, and the only changes to them

The game and the teaching projects were never run from the repository for the film. Each take ran on an isolated copy in a scratch folder: `game/` once and `teach/starter` twice (`teach-before`, `teach-after`), copied with `rsync` from the working tree at `98906be9`, the `.godot/` cache left out, then imported headless with a scratch `HOME`. `git status` in `assignment-9/` showed nothing but the untracked `youtube/`, so the copies are the committed files. `game/` last changed at `cb462ddb` (the cost test); its game source last changed at `5754d322`, so the film shows the submitted game.

Each copy gained only what the film needs, recorded here:
- **`game-project.godot.diff`, `teach-project.godot.diff`:** one autoload (the driver), the window override from 1280 × 720 to 3840 × 2160, `window/size/no_focus=true` (so nothing typed on the Mac reaches the take), and `movie_writer/mjpeg_quality=1.0`. Nothing else in `project.godot` changed.
- **`film_driver.gd`** (the game) and **`teach_driver.gd`** (the starter): autoloads that send key events with `Input.parse_input_event()`, as the rule tests and the exercise checks do: D, A, Space, J, Enter, →, Esc and F3, on the game's own input map. They read state to choose when to press. They never call a method of Rudy, Main, the stand-in or a scorpion, never place or teleport anything, and never set a state: the takes are the game's own normal input path. Each logs every key it sends (`key N: …`), every change of state by tick (`tick …`), and one `frame N …` line per drawn frame.
- **`try/02-e1-fix.diff`:** for `try-02` only, the E1 fix, made in a scratch learner clone (below); its lines are the solution's. `teach-after`'s `scorpion/scorpion.gd` is that clone's file after the fix.

## How each take ran (`takes.sh`)

1. **A dry run**, headless at `--fixed-fps 30`, logged to `<take>-dry.log`.
2. **The window run**: `godot --path . --screen 0 --resolution 3840x2160 --always-on-top --write-movie take.avi --fixed-fps 30`, logged to `<take>-run.log`. On the 5K display at scale 2, a probe window of this size measured a 3840 × 2160 drawable, so the takes are **native 4K**: the game's 1920 × 1080 viewport drawn at 2× by `canvas_items` stretch, not scaled after capture.
3. **`frozen.py`**: Movie Maker writes one MJPEG packet per frame. A repeated packet is a repeated image; it is allowed only where nothing the screen draws changed (Rudy's place, mode, hearts and gear, Main's state and the pause, each scorpion's state, place and facing, and, with F3 on, the numbers its label prints). It also fails on a `draw false` line (the driver's check that the window could draw) and on an AVI whose frame count differs from the log's.
4. **`compare.py`**: the window run's `frame`, `tick` and `key` lines must equal the dry run's, so the window take is the deterministic run, frame for frame.
5. ffmpeg encodes the AVI to H.264 (`-preset slow -crf 14`, yuv420p, 30 fps) and extracts its WAV. The AVIs stay in the scratch folder and are not kept.

**Results.** `try-01` and `try-02`: 208 frames each, 0 frozen frames where the drawn state changed, the window equal to the dry run. `play-01`: 1970 frames, the window equal to the dry run (1968 frame lines, 68 tick lines, 79 key lines, 0 different). Its first `frozen.py` run reported 165 repeated images "where the drawn state changed" (frames 1234–1398): the changing field was a DEFEATED scorpion's tick count, which the view's label stops at 24/24 (`scorpion_debug.gd:55`) and which no longer shows once the scorpion hides. With that rule added to `frozen.py`, 0 remained; the frames were also looked at (below).

**Checked by eye** (Claude, 2026-12-11): contact sheets of `play-01`'s key frames (the end card with its new line, F3's first frame, A waking at "Rudy 249 px", the territory edge, the pause, the stomp, the cut, D at the gap, the fall, the respawn, B burrowing beside C chasing, the touch, the stretch's end card, the stretch again), of `try-01` and `try-02` at the moment of waking or not, and of every enlarged replay's first, middle and last frame (`_qc/crops.png`). Each matched its log line.

## The Try run (`try/`)

The commands a learner runs, in a scratch learner clone made with `git archive 98906be9` of `teach/` and `scripts/` only (what `teach/TUTORIAL.md` says a clone holds), by Claude on 2026-12-11:

| File | What |
|---|---|
| `00-import.txt` | `"$GODOT" --headless --path teach/starter --import`, exit 0 |
| `01-starter-fail.txt` | `GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60` on the untouched starter: E1.1 PASS, E1.2 and E1.3 FAIL with their hints, exit 1. Its log (`starter_test_e1_emerge_60fps.before.log`) equals the committed `logs/starter_test_e1_emerge_60fps.log` byte for byte |
| `02-e1-fix.diff` | the fix: the BURIED and EMERGING branches of `_decide()`, four lines, the solution's own |
| `03-starter-fixed-pass.txt` | the same command after the fix: PASS 3/3, EMERGING ticks 96–119, CHASING 120, exit 0. Past its sixth line, its log (`.after.log`) equals `logs/solution_test_e1_emerge_60fps.log` |

The film shows these as terminal cards labelled RECORDED RUN; the text is the files', not retyped.

## Scope

The walkthrough covers this assignment's layer: the scorpion's rules as they show in play (R2–R15), the way into the stretch, the F3 view, and the teaching starter before and after the E1 fix (`coverage.json`, 20 features, each with a capture interval and the beat that shows it). Level 1, Rudy's moves and the earlier assignments' features are unchanged and outside it. Three rules are not shown in play, each with its reason in `coverage.json` (`not_shown_in_play`): R1 (a buried scorpion cannot be reached in normal play before it wakes; its test uses a fixture), R9's "a second hit does nothing", and R12's "the view changes no decision". So this is a complete walkthrough of what normal input can reach, not of every rule.

## To record again

Only if `game/` or `teach/` change, and only on shuai-z's word. Make the copies as above, apply the two diffs and copy the drivers in, import each copy headless, then from this folder:

```bash
S=<scratch folder holding game/, teach-before/, teach-after/, home/> TAKES="try-01 try-02 play-01" capture/takes.sh
```

Leave the screen alone while it runs (a few minutes): on macOS a covered window may stop drawing, which `frozen.py` and the driver's draw check catch. Then check the frame numbers against the pixels, and update the frame numbers asserted in `tools/make_sheet.py` and `tools/make_coverage.py`.
