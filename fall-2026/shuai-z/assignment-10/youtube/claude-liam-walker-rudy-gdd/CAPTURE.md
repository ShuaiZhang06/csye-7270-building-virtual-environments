# CAPTURE — how Film 2's gameplay was recorded

Claude Code (Claude Opus 5.5) recorded every take on 2026-12-20, on shuai-z's Mac (Apple M3, macOS 15.1, a 5K display at scale 2), after shuai-z approved the film's plan with "开始做" ("start building"). The plan named the takes, the isolated copy and the muted film. Each take is **scripted input, not a human playtest**, and the film labels it so on every gameplay frame: `SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST`. The human checks the film quotes are shuai-z's own, from the committed record (`../../evidence/human-checks/`, `../../FRICTIONAL.md`, `../../GDD.md`); the takes add none.

## What was recorded

| Take | What it plays | Ticks (60/s) | Film frames (30 fps) | Used in |
|---|---|---|---|---|
| `gdd-01` | a fresh, empty `HOME`: the title with New journey and Quit only; New journey; Level 1 by the walk test's own route (`game/tests/level_routes/level_1.json`), its end card; Enter; Level 2 by its route, its end card; then the game closes | 2655 | 1328 | G08 |
| `gdd-02` | relaunched on the same `HOME`: the title now shows Continue; ↓, Enter; Level 3 (`giant_wood`) at its opening; the forest by its route; the desert half; F3; Scorpion A wakes, chases, waits at its territory's edge, gives up and burrows | 1723 | 862 | G08, G10 |
| `gdd-03` | relaunched on the same `HOME`: Continue to Level 3 again; the route to the desert half with the sword; Rudy lands at x 11714.2 (tick 1467), slides to x 11737.6, 22.4 px from the gap at 11760, and stands there from tick 1472; Scorpion D's hit, the fall, the respawn at the waystone | 1689 | 845 | G12 |

| File (not in git) | Bytes | SHA-256 |
|---|---|---|
| `capture/gdd-01.mp4` | 107,561,950 | `f576e3da064ddd9f22f4edb67c1eb6690d9a3cd2d0369f7a7d9ad5343ebf684d` |
| `capture/gdd-02.mp4` | 39,724,961 | `c6608f58ad5dc38e06e30b80c30d28165d0371cbf6f0a9db949c594a98ea1ca6` |
| `capture/gdd-03.mp4` | 49,494,927 | `259fe1b9fbf89df308ed19d4c4f7a29d6dfa11206e40d7b5418e0e852a61ccc2` |
| `capture/gdd-02-60.mp4` | 54,727,686 | `b70f17462a9073e7b1f280bc8de832205de0f019ce9e19da1c6873228ca9e61a` |
| `capture/gdd-03-60.mp4` | 69,274,335 | `1cfec385393c1f81bf5421a77b89abacc3b6812e77dea5b50fed95d43a829538` |
| `gdd-01/take.avi` (scratch) | 1,364,740,230 | not kept |
| `gdd-02/take.avi` (scratch) | 738,170,520 | not kept |
| `gdd-03/take.avi` (scratch) | 736,875,590 | not kept |

The MP4s and AVIs stay out of git (`.gitignore`). The run logs, the driver, the scripts and the project diff are committed, and `gdd-evidence.json` lists each with its SHA-256.

**How the takes differ from the approved plan.** The plan had two takes: gdd-01 from the launch through Levels 1 and 2 and Level 3's forest to Scorpion A in the desert, and gdd-02 the relaunch with Continue. As built, gdd-01 stops after Level 2's card, so the relaunch comes straight after the saves it shows, and gdd-02 carries Continue, Level 3 and Scorpion A. gdd-03 was added, so that the audit's case, a hit next to the gap, could be shown in Level 3 itself. All three are recorded the same way, on the same copy and `HOME`. With them, the plan's 25 beats became 28: the save rules (G07), the scorpion's state machine (G09) and the audit (G11) each kept a board of their own, and each gained a gameplay beat after it (G08, G10, G12), in place of footage inside the board.

## The copy, and the only changes to it

The game was never run from the repository for the film. `capture/setup_copy.sh` copied `game/` from the working tree at `ea2b9a4` (`git status` showed no change under `game/`, `teach/` or `scripts/`, and `git diff --stat 5da58145 ea2b9a4 -- game teach scripts` is empty) into the session's scratch folder, outside the repository, with `rsync`, leaving out `.godot/`. It refuses a scratch folder inside `assignment-10/`. The copy was imported once, headless, under its own `HOME` (`import-home`).

The copy gained only what the film needs (`capture/game-project.godot.diff`):
- one autoload, `FilmDriver` (`capture/film_driver.gd`);
- the window override from 1280 × 720 to 3840 × 2160, and `window/size/no_focus=true`;
- `movie_writer/mjpeg_quality=1.0`.

Nothing else in `project.godot` changed, and no game file changed.

**The driver** sends key events with `Input.parse_input_event()`, each with both `keycode` and `physical_keycode`, as the game's own tests do (`CLAUDE.md`, "Tests"). It steps each level's committed walk-test route, key by key and condition by condition, and presses Enter, ↓ and F3 on the menus and cards. It reads state to decide when to press. It never calls a method of Main, Rudy, an enemy or a menu, never places or moves anything, and never sets a state. It logs every key (`key N: …`), every change of state (`tick …`) and one `frame N …` line per physics tick.

**Two versions of the driver.** gdd-01 was recorded with the version `e4307db1…a272`. Before gdd-02, a handler was added (`cbf6a15c…eb57`, the committed file): when macOS takes the focus from the window, Godot releases every pressed key, so the driver sends the key-down of each key it holds again, in the same notification, and flushes the input buffer. Nothing else changed (13 lines added; no line removed). In gdd-01's valid attempt the window lost the focus once, at tick 13, before any key was held, so the handler would have done nothing there.

**`HOME`s.** Every take ran under a `HOME` in the scratch folder: `home` for the window runs and `home-dry` for the dry runs, both empty before gdd-01. gdd-02 and gdd-03 relaunched on what gdd-01 saved there (`6a70cd8f…381a4f` in both, after every take). No take ran with `../play-home`, `../play-home-final` or `../scratch-home`, and none with the real `HOME`.

## How each take ran (`capture/takes.sh`)

1. **A dry run**, headless at `--fixed-fps 60`, logged to `capture/<take>-dry.log`.
2. **Wait for Film 1.** Before each window run, `pgrep -f write-movie`; while another Movie Maker take was running, wait 20 s and look again. gdd-01 waited one round (16:54:01); gdd-02 waited from 16:59:34 to 17:09:15 while Film 1 recorded.
3. **The save put back** as it was before the take (an attempt that failed must not leave its save behind).
4. **The window run**: `godot --path . --screen 0 --resolution 3840x2160 --always-on-top --write-movie take.avi --fixed-fps 60`, logged to `capture/<take>-run.log`. On the 5K display at scale 2 the window's drawable is 3840 × 2160, so the takes are **native 4K**: the game's 1920 × 1080 viewport drawn at 2× by its `canvas_items` stretch, not scaled after capture.
5. **`capture/frozen.py`**: Movie Maker writes one MJPEG packet per frame, and a repeated packet is a repeated image. A repeat is allowed only where nothing the screen draws changed (Rudy's place, mode, hearts and gear, Main's state, the pause, the menus, and every scorpion's state, place, facing and, with F3 on, the numbers its label prints). It also fails on a `draw false` line and on an AVI whose frame count differs from the log's.
6. **`capture/compare.py`**: the window run's `frame`, `tick` and `key` lines must equal the dry run's, so the window take is the deterministic run, tick for tick.
7. Encoding: every second frame to H.264 at 30 fps (`capture/<take>.mp4`, `-preset slow -crf 14`, yuv420p), so log tick *N* is frame *N* // 2. The audio Movie Maker records is not kept: the film is muted. For the slowed replays, `capture/encode_60.sh` encodes every frame at 60 fps (`<take>-60.mp4`), and checks that the frame counts match (1723 and 1689).

## Attempts, valid and void

| Take | Attempt | Result |
|---|---|---|
| gdd-01 | a first run, before `takes.sh` had attempts (`capture/void/gdd-01-run-1.log`) | **void**: the driver did not finish Level 2's route step 14 within its limit, and the end card never came. The driver was corrected and every take started again from empty `HOME`s |
| gdd-02 | a first run on that run's save (`capture/void/gdd-02-run-1-killed.log`) | **void, stopped by Claude**: with only Level 1 saved, Continue started Level 2, not Level 3 |
| gdd-01 | attempt 1 (`capture/void/gdd-01-run-attempt1.log`) | **void** (exit 4): at tick 510 the window lost the focus, Godot released D, and the driver's release check voided the take. This is why the driver gained its focus handler before gdd-02 |
| gdd-01 | attempt 2, 16:54:54 | **valid**: 2655 frames, 446 repeated images, none where the drawn state changed; compare: 2654 frame lines, 25 tick lines, 50 key lines, 0 differing |
| gdd-02 | attempt 1, 17:09:35 | **valid**: 1723 frames, 204 repeated images, none where the drawn state changed; 20 tick lines, 40 key lines, 0 differing |
| gdd-03 | attempt 1, 17:13:17 | **valid**: 1689 frames, 21 repeated images, none where the drawn state changed; 40 tick lines, 44 key lines, 0 differing. At tick 1257 the window lost the focus while D was held; the handler sent D's key-down again ("physical key pressed before: false"), and the run still matched its dry run on every line |

The full output is `_takes.log` and `_encode60.log` (not committed: `_*.log`).

## The player's real save

shuai-z's own save, `~/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json`, was never read, opened or copied. Claude hashed it at the start of the session, before the takes, at 16:53, after the last take, and again at the render: `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402` every time, the value `CHANGE-BRIEF.md`'s Revision 4 records.

## Checked by eye

Claude looked at frames of each take against its log lines (2026-12-20): the title without Continue (gdd-01) and with it (gdd-02); both end cards, "Time 13.07 s · Best 13.07 s · New best" and "Time 15.77 s · Best 15.77 s · New best"; Level 3's opening; Scorpion A's label at EMERGING 1/24 with Rudy at 242 px; A waiting at x 8660 while CHASING; its out count at 76/76 and BURROWING; Rudy landing near the gap and sliding to a stop 22.4 px from it; D's hit; the fall; the respawn at the waystone with 2 hearts. Each matched.

**The times on the cards** are the takes' own: the driver presses Enter on a menu a few ticks after it appears, so a take's time is not the walk test's `COUNTED:` time (Level 1 734 ticks, Level 2 931). The film shows the card's time as the game drew it and makes no claim about the walk test's.

## To record again

Only if `game/` changes, and only on shuai-z's word. From this folder:

```bash
S=<a scratch folder outside the repository> capture/setup_copy.sh
S=<the same> TAKES="gdd-01 gdd-02 gdd-03" capture/takes.sh
S=<the same> capture/encode_60.sh
```

Leave the screen alone while it runs (about ten minutes). Hash the real save before and after, without reading it. Then check the frames against the logs, and update the ticks asserted in `tools/make_sheet.py`.
