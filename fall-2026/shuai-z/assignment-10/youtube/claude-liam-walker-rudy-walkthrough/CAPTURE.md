# CAPTURE — how Film 1's gameplay was recorded

Claude Code recorded both takes on 2026-12-20, at shuai-z's request ("开始录制", "start recording", in answer to the proposed title, beats and take plan), on shuai-z's Mac (Apple M3, macOS 15.1, a 5K display at scale 2). Each take is **scripted input, not a human playtest**, and the film labels every gameplay frame "SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST". shuai-z's own play and human checks are in `../../TEST-REPORT.md` and `../../evidence/human-checks/`; the film quotes none as its own.

## What was recorded

| Take | What it plays | Take frames (60 fps) | MP4 frames (30 fps) |
|---|---|---|---|
| `launch-1` | a fresh `HOME`, no save: the title (New journey and Quit), ↓ and ↑, Enter on New journey; Levels 1–6 in list order; in Level 3's desert, F3 and scorpion A (wake, territory edge, give-up, a touch, a stomp), F3 off; Voss's three phases; Enter on Level 6's card back to the title, which now shows Continue | 11574 (192.9 s) | 5787 |
| `launch-2` | the same `HOME`, a new process: the title with Continue, ↓ and ↑, Enter on New journey; Level 1 with Esc (the pause screen and its controls line) and Esc again; a fall into a cliff on purpose and the respawn at the waystone; the circle, and the card with the best time from the first launch | 1838 (30.6 s) | 919 |

The MP4s, the OGV takes and every WAV or MP3 stay out of git (`.gitignore`); the MP4s' SHA-256 are in `coverage.json`. The driver, the diff, the take script, its checks and the logs are in this folder, to be committed with it.

## The copy, and its only changes

The game was never run from the repository for the film, and never with `../play-home`, `../play-home-final` or `../scratch-home`.
- **The copy.** `game/` was copied with `rsync`, without its `.godot/` cache, to the session's scratchpad (outside the repository), from the working tree at `ea2b9a47`. `game/`, `teach/` and `scripts/` are unchanged since `5da58145` (`git diff --stat 5da58145 ea2b9a47` over them is empty), and `git status` in `assignment-10/` showed nothing but the untracked `logs/` and `youtube/`, so the copy is the committed game. It was imported headless once, with a scratch `HOME`.
- **Its only changes.** After the takes, `diff -rq game/ <copy>/game -x .godot` lists exactly three differences: `film_driver.gd` and its `.uid`, and `project.godot`. The `project.godot` difference is exactly `capture/game-project.godot.diff`: the driver's autoload; the window override from 1280 × 720 to 3840 × 2160; `window/size/no_focus=true`, so nothing typed on the Mac reaches the take; and `movie_writer/video_quality=0.9`.
- **The driver,** `capture/film_driver.gd`, is an autoload that sends key events with `Input.parse_input_event()`, each carrying `keycode` and `physical_keycode`, as the tests' `key()` does (`game/tests/scorpion_rule_test.gd`). It reads state only to choose when to press. It never calls a method of Rudy, Main, the HUD or an enemy, never places, teleports or sets anything. From Level 2 on, `launch-1` replays the walk test's routes (`game/tests/level_routes/<id>.json`) as `test_level_walk.gd` does; Level 1 uses a runner of its own, because the title stays up longer than in the walk test, which shifts the goblins' patrols. It logs one `frame N …` line per drawn frame, every change of state by tick (`tick …`), every key it sends (`key N: …`), its steps, and the window's focus.
- **Saves.** Each launch saved only into its own `HOME` in the scratchpad, as the game does under any `HOME`. The copy's save after the takes is committed as `capture/progress-after-takes.json`, with `capture/progress-after-takes.facts.json` (`capture/save_facts.py`): 391 bytes, SHA-256 `ed44dd3a…bbdb588d`, last written at 17:09:08, between `launch-1`'s start (16:57:34) and `launch-2`'s (17:27:01). So the best time `launch-2` shows was loaded from the file `launch-1` wrote.
- **shuai-z's real save** (`~/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json`) was hashed and never read. Its SHA-256 was `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402` before the first take and is the same after both (checked again at 17:44, and at 19:20 after the master was rendered).

## How each take ran (`capture/takes.sh`)

1. **A dry run,** headless at `--fixed-fps 60`, under a scratch `HOME`, logged to `<take>-dry.log`.
2. **The window run:** `godot --path . --screen 0 --resolution 3840x2160 --always-on-top --write-movie take.ogv --fixed-fps 60 -- --take=<take>`, logged to `<take>-run.log`. On the 5K display at scale 2 a probe window of this size measured a 3840 × 2160 drawable, so the takes are **native 4K**: the game's 1920 × 1080 viewport drawn at 2× by `canvas_items` stretch, not scaled after capture. Before each window, the script waited while any Godot process with Movie Maker on was running, because Film 2 was being recorded in the same checkout; only one window take was on screen at a time.
3. **`frozen.py`:** a repeated image is allowed only where nothing the screen draws changed (Rudy's place, mode, hearts, gear and facing; Main's state, the pause, the title and the card; each scorpion's state, place and facing, and, with F3 on, the numbers its label prints; Voss's state, place, health and phase). It also fails on a `draw false` line (the driver's check that the window could draw) and on a take whose frame count differs from the log's.
4. **`compare.py`:** the window run's `frame`, `tick` and `key` lines must equal the dry run's, so the window take is the deterministic run, frame for frame.
5. **The encode,** after both windows, to H.264 (`-preset slow -crf 14`, yuv420p), video only.

**Why 60 fps.** The walk test runs at 60, and Level 6's route holds keys for tick counts recorded from a bot, some of them one tick long, which 30 fps cannot replay. The MP4 keeps every second frame and plays at 30 fps, so the game plays at its own speed: 60 take frames are one second of film.

**Why Ogg Theora.** Assignment 9's takes were MJPEG AVI. `launch-1` is about 11,600 4K frames, and an AVI's 32-bit sizes stop at 4 GB, so both takes use Godot 4.7's Ogg Theora writer (`take.ogv`, 1.15 GB and 443 MB). A short probe in each format (`capture/probe-*.log`) was recorded first.

## Results, and the checks that failed first

| Check | `launch-1` | `launch-2` |
|---|---|---|
| Godot's exit | 0 (window 16:57:34–17:09:33) | 0 (window 17:27:01–17:30:36) |
| `frozen.py` | 11574 packets, 796 empty; 0 repeats where the drawn state changed; `draw 0 true` | 1838 packets, 319 empty; 0 repeats where the drawn state changed; `draw 0 true` |
| `compare.py` | frame 11568 = 11568, tick 153 = 153, key 346 = 346, 0 different | frame 1838 = 1838, tick 31 = 31, key 38 = 38, 0 different |
| MP4 | 5787 frames, half of 11574 rounded up | 919 frames, half of 1838 |

In `launch-1` one frame at each of the six level changes (1192, 2418, 4633, 6133, 7642, 11447) has no `frame` line, in the dry run and the window alike; the scripts read it as the frame before.

**Four things went wrong first. Each was found by a check, and each is recorded here.**
1. **`launch-1`'s first `frozen.py` run said VOID:** 10778 decoded frames against 11574 log frames. Godot's OGV writer stores a frame identical to the one before as an empty Theora packet, which a decoder skips. `frozen.py` now indexes an OGV's frames by their packet times (pts = frame at 1/60), requires every skipped pts to be an empty packet, and counts it as a repeat of the frame before.
2. **Its second run flagged one frame, 3939,** where F3 turned the debug view off and the image did not change. Frames 3937–3943 were decoded and looked at: they are identical, and at 3938 no debug drawing is on screen, because scorpion A is hidden (defeated more than 24 ticks before, `scorpion.gd:264-265`) and B, C and D are at least 1608 px away. So turning the view off changed no pixel. `frozen.py` now counts the view only for a scorpion that is not hidden and is within a view's reach of Rudy. Its third run passed.
3. **`launch-2`'s first window (17:16:35–17:20:33) is void.** At frame 1294 the window lost the application's focus ("focus 1294: application out") while D was held. Godot releases every held key when its application loses focus, so the route parted from the dry run, and the driver stopped with "FAILED waiting for: Level 1 complete (frame 2060)", exit 2. What took the focus is not known; Film 2 was not recording then (its last take had ended at 17:16:07). The capture save was not written (its time stayed 17:09:08). The retake at 17:27:01 is the one kept, and it passed every check. `launch-1` also lost the focus once, at frame 3751, while no key was held (D was up from 3731 to 3755); its compare passed.
4. **`launch-2`'s first encode held 897 frames, not 919.** The take ends on its card with 44 empty packets, which the encode's `fps=60` filter cannot put back after the last full frame. The encode now clones the last frame that many times (`tpad`) and checks the count. Alignment was checked by comparing MP4 frames with the take's frames at twice their number: for `launch-2`, mean squared error 0.14 and 0.44 at the matching frames, against 38–101 at the neighbouring ones; for `launch-1`, at take frames 3332–3346 (F3 and the wake) and 11290–11300 (Level 6's card), every MP4 frame k matched take frame 2k best (0.05–0.47, against at least 0.76 and up to 273 at its neighbours, on greyscale frames scaled to 960 × 540).

**Checked by eye** (Claude, 2026-12-20), in contact sheets of the MP4s: `launch-1`'s title (New journey and Quit), Level 2's two beetle cuts with their sparks, Level 3's forest, scorpion A from the wake to the stomp, Level 4's goal line, the archers drawing and their arrows in flight, the count line, and the circle lit; Level 5's snow wall close behind Rudy down the pass and the guards in the fortress; Voss's volleys, kneeling, shards, spikes and beam; the last card and the title with Continue; `launch-2`'s title, pause screen and card. Each matched its log line. The enlarged replays are checked in `_qc/`.

## Sound

The film is muted, shuai-z's decision ("影片静音", "the film is muted"): the game's sounds come from free plans. The capture's audio is dropped at the encode (`-map 0:v`), and the film's only sound is Liam's narration. The outro card has no jingle.

## To record again

Only if `game/` changes, and only on shuai-z's word. Copy `game/` as above, apply `capture/game-project.godot.diff`, copy the driver in, import headless with a scratch `HOME`, run each take's dry run, then from this folder:

```bash
S=<scratch folder holding game/, home-win/, logs/> TAKES="launch-1 launch-2" EXT=ogv capture/takes.sh
```

Leave the screen alone while it runs (about 20 minutes): a covered or unfocused window may stop drawing or drop held keys, which `frozen.py`, `compare.py` and the driver catch. Then check the frame numbers against the pixels, and update the frames asserted in `tools/make_sheet.py`, `tools/make_stills.py` and `tools/make_coverage.py`.
