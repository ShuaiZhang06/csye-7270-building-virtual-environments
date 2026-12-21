# walker-rudy — the finished game, from brief to export (Assignment 10)

CSYE 7270, Assignment 10: *Final Project: From Brief to Export*. By Shuai Zhang.

**How this README was made.** Claude Code (Claude Opus 5.5) drafted it on 2026-12-20 at my request, from this folder's files, its commits and our conversation. It is committed only after my review.

walker-rudy is the 2D side-scroller I have built since Assignment 2. Rudy, a boy with a sword, crosses six levels to Ambervale and fights Aldric Voss there. This assignment finishes it, as [CHANGE-BRIEF.md](CHANGE-BRIEF.md) specifies:
- **the game-AI element:** Assignment 9's sand scorpion state machine, now in real play in Level 3's desert half, with an audit of what a hit does next;
- **persistence:** each level's completion and best time, saved under rules written before any code;
- **a front door:** a title menu and a pause menu, keyboard only, with focus set on start;
- **Levels 2–6,** each built in a session of its own, with art drawn in code as stand-ins;
- **the export:** a Web preset, an inspected pack and a release attempt. **The state I claim is source-ready, not export-ready** (below).

| | |
|---|---|
| Starting point | Tag `a9` (`1432c32e`). Commit `4a3029c8` copied `game/`, `teach/` and `scripts/run-test.sh` from `../assignment-9/`. The game itself started in Assignment 2 from an empty repository, with no starter code or art (`../assignment-2/SOURCES.md`) |
| Godot | 4.7.2.stable.official.ed1daf0bf |
| Renderer | GL Compatibility, on desktop and for the Web. It has not changed since Assignment 2, so no earlier suite or look check had to be redone for a switch |
| Machine | macOS 15.1, Apple M3. Not tested on any other system |
| Branch and tag | `shuai-z/assignment-10`; the submission is tagged `a10` |
| Repository layout | My repository is my fork of the course repository, with one folder per assignment; this folder stands in for the game repository's root, so the course's `godot/` is `game/` here. The tags are `a3` and `a5`–`a10`; Assignment 4 was submitted on Canvas only |
| Films | Film 1, *godot-walkthrough*, and Film 2, *godot-gdd*, each with its link, filename and SHA-256 in [The films](#the-films) |
| Licence | [LICENSE](LICENSE): MIT for my own contributions. Generated art, sound and music stay under their services' terms (below) |

## Run it

From this folder, in a fresh clone, import the three projects once:

```bash
godot --headless --path game --import
```

```bash
godot --headless --path teach/solution --import
```

```bash
godot --headless --path teach/starter --import
```

Then play:

```bash
godot --path game
```

Or open `game/project.godot` in Godot 4.7.2 and run it (F5; ⌘B on a Mac). **The game saves to your real `user://` folder** (on macOS `~/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json`). To play without touching it, give it a `HOME` of its own:

```bash
mkdir -p ../play-home && HOME="$PWD/../play-home" godot --path game
```

## Controls

| Key | Does |
|---|---|
| ←/→ or A/D | move |
| Space, W or ↑ | jump |
| J or X | slash, once Rudy has the sword |
| hold K or C | block with the sword's shield, on the ground |
| Esc | pause and resume |
| ↑/↓ and Enter (or Space) | choose in the title and pause menus |
| Enter | on a level's end card, go on to the next level; after Level 6, back to the title |
| → or D | on Level 1's end card, also go on |
| M / N | music on/off / sound effects on/off |
| F1 | the game's debug line |
| F3 | the scorpions' debug view (on a Mac keyboard, fn+F3) |
| F9 | vsync off/on |

The title shows the movement keys; the pause screen shows every key in one line of text (Revision 21).

## The game

| Level | id | What is in it |
|---|---|---|
| 1 Harvest Fields | `level_1` | goblins, spikes, the sword, a waystone, the teleport circle (Assignment 2) |
| 2 The Ashen Reach | `level_2` | grey goblins, beetles (never stomped), crumbling ledges, the first health pack |
| 3 Giant Wood to the dunes | `giant_wood` | mushrooms and their spores, swaying vine planks, quicksand; then the desert half with four sand scorpions, the AI element |
| 4 The port and the crossing | `level_4` | archers whose arrows the shield blocks, two rope swings, two ships; the circle lights only when its three archers fall |
| 5 The border mountains | `level_5` | a snow wall that chases Rudy down the pass, then shield guards beaten from behind |
| 6 Ambervale, after | `level_6` | a short approach, then Aldric Voss in three phases, 24 health, cut only while he kneels |

**The scorpion (the AI element).** A finite state machine: BURIED, EMERGING, CHASING, BURROWING, DEFEATED, with every transition in `_decide()` (`game/content/scorpion/scorpion.gd:203`) and a read-only `state` the tests read. It wakes within 250 px and gives up beyond 450 px (hysteresis), stops at ledges and at the edge of its 300 px territory, and gives up after a seeded random time. F3 draws its decisions. Its code has not changed since Assignment 9; what is new is that it now plays in Level 3 with menus, saving, the end-card chain and the levels around it.

**Saving.** One JSON file, version 1, holding each completed level and its best time. It is read version first; a newer file is never overwritten; the whole file is validated before anything live changes; any failure warns and the game stays playable; a write goes to a temporary file and is renamed over the old one ([CHANGE-BRIEF.md](CHANGE-BRIEF.md), S1–S10). Continue on the title starts the first level with no best time.

## Tests

Every test runs through the wrapper, from this folder, and **every documented check passes only if** it exits 0 and its log has no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line (the wrapper fails on them):

```
[GODOT_PROJECT=<project>] scripts/run-test.sh <test file in <project>/tests/> <60 | 30 | 144 | realtime> [timeout s]
```

A number is `--fixed-fps` (frame-counted); `realtime` runs at real speed. Every test below is frame-counted at 60 unless its row says otherwise. Logs go to `logs/`, which is not committed. The real results, on a clean clone, are in [TEST-REPORT.md](TEST-REPORT.md).

**Order matters for saving.** Tests never write to your real save: a test-mode run saves nothing unless the test sets a scratch path. As a backstop, every save-touching test also runs with `HOME` pointed at a scratch folder (verified on macOS by `test_user_dir_probe`; on Windows the variable would be `APPDATA`, untested). The real-folder pair goes first and last:

```bash
mkdir -p ../scratch-home
```

```bash
scripts/run-test.sh test_real_folder_before.tscn 60
```

Then each test below, once plain and once as `HOME="$PWD/../scratch-home" scripts/run-test.sh …`, then:

```bash
HOME="$PWD/../scratch-home" scripts/run-test.sh test_save_guard.tscn 60
```

```bash
HOME="$PWD/../scratch-home" scripts/run-test.sh test_no_progress_anywhere.tscn 60
```

```bash
scripts/run-test.sh test_real_folder_after.tscn 60
```

| Group | Test (in `game/tests/`) | Time mode | Expect |
|---|---|---|---|
| Earlier layers (A5–A7) | `test_rudy_clips.tscn` | 60 | 51 PASS |
| | `test_rudy_states.tscn` | 60 | 99 PASS |
| | `test_rudy_edges.tscn` | 60, and 30 | 108 PASS; 66 at 30 |
| | `test_rudy_pin.tscn` | 60 | 20 PASS |
| | `checks.tscn` | 60 | 141 PASS, "all checks passed" |
| | `invulnerable_tint_checks.tscn` | 30, 60 and 144 | 15 PASS each |
| | `test_slash_sparks_config.gd`, `test_slash_sparks_state.tscn` | 60 | 108 + summary; 14 |
| | `test_run_dust_config.gd` | 60, and realtime | 61 + summary each |
| | `test_run_dust_state.tscn` | 60 | 14 PASS |
| A9's pins and the scorpion | `test_input_map_pin.gd`, `test_level_flow_pin.tscn` | 60 | 4; 5 |
| | `test_scorpion_r01_buried.tscn` … `test_scorpion_r15_territory.tscn` (15 files) | 60 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3 |
| | `audit_scorpion_after_hit.tscn` (timeout 300) | 60 | measures, asserts nothing; last line `AUDIT DIGEST sha1 3793a39b…` on every run |
| Saving | `test_user_dir_probe.gd` | 60 | 3 PASS, plain and scratch |
| | `test_levels_list.tscn`, `test_save_read.tscn`, `test_save_newer.tscn`, `test_save_write.tscn`, `test_save_unwritable.tscn` | 60 | 5; 20; 3; 6; 3 |
| | `test_save_round_trip_write.tscn` then `test_save_round_trip_read.tscn` | 60 | 1; 2 (two processes, in that order) |
| | `test_save_game_best.tscn`, `_pause`, `_title`, `_unwritable` | 60 | 4; 2; 5; 2 |
| Menus | `probe_menu_input.tscn`, `test_menu_title.tscn`, `test_menu_pause.tscn`, `test_menu_end_card.tscn`, `test_pause_controls.tscn` | 60 | 8; 9; 7; 9; 5 |
| Levels | `test_level_walk.tscn` (timeout 300; run it twice, its `COUNTED:` lines must agree) | 60 | 31 PASS; level_1 734, level_2 931, giant_wood 1329, level_4 1206, level_5 1214, level_6 3511 ticks |
| | `test_level_2.tscn`, `test_giant_wood.tscn`, `test_level_4.tscn`, `test_level_5.tscn`, `test_level_6.tscn` (timeout 300) | 60 | 17; 22; 25; 18; 22 |
| | `test_rudy_block.tscn` | 60 | 12 PASS |
| Costs | `cost_scorpions.gd 60 300`, three fresh processes | 60 | PASS budget, about 0.004 ms per scorpion per frame ≤ 0.05 |
| | `cost_effects.gd 60 300` | 60 | prints Assignment 6's effects' CPU cost; [PERFORMANCE.md](PERFORMANCE.md) |

**Assignment 9's teaching package**, still checked:

```bash
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60
```

Likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`, at 60: 3 PASS each on `teach/solution`. On `GODOT_PROJECT=teach/starter` each exits 1 on an assertion, never on an error line: E1 fails 2, E2 fails 1, E3 fails 2.

**Checks outside Godot** (Python 3 with Pillow 10.4.0 and numpy 2.1.3):

```bash
python3 -I tools/make_placeholders.py --self-test
```

```bash
python3 -I tools/draw_stand_ins.py --self-test
```

```bash
python3 -I tools/draw_stand_ins.py --check level_2
```

Likewise `--check giant_wood`, `level_4`, `level_5`, `level_6`: 11, 15, 20, 16 and 19 `stand-in`. And:

```bash
python3 -I tools/prepare_sfx.py --check
```

## The export: source-ready

**Target:** Web, which needs the Compatibility renderer and GDScript; the game has both. **I did not download the export templates** (about 1.3 GB; brief D2), so I claim **source-ready, not export-ready**. The evidence, all in [TEST-REPORT.md](TEST-REPORT.md), "Export":
- `game/export_presets.cfg`, committed: one preset, `Web`, excluding `tests/*` and `previews/*`, thread support off, no credentials (`.godot/export_credentials.cfg` is never committed);
- the `--export-pack` listing, inspected:

```bash
mkdir -p build/pack build/web ../scratch-home
```

```bash
HOME="$PWD/../scratch-home" godot --headless --path game --export-pack "Web" ../build/pack/game.zip
```

- the `--export-release` attempt and its error, which names the missing template:

```bash
HOME="$PWD/../scratch-home" godot --headless --path game --export-release "Web" ../build/web/index.html
```

Run both from this folder, with `HOME` at the scratch folder as above. A failed `--export-release` leaves an empty `.recovery_mode_lock` in the `user://` folder of the `HOME` it ran under; under the plain `HOME` that is the player's real save folder, and `test_real_folder_after` then fails (RF3). The export paths are relative to `game/`, so the files land in this folder's `build/`.

`build/` is not committed. There is no Web build, no package SHA-256 and no browser playtest. Audio before a key press, Quit on the Web, WebGL 2 particles and whether a browser takes F1, F3 or F9 are unverified.

## The pitch ledger

My Assignment 8 pitch's "will exist" list (`../assignment-8/pitch/PROJECT-BRIEF.md:123-134`), word for word, and what happened. **3 delivered, 8 changed, 1 dropped.** Each change has an entry in [FRICTIONAL.md](FRICTIONAL.md).

| # | Will exist (Assignment 8) | Outcome | Evidence or reason |
|---|---|---|---|
| 1 | Level 2, The Ashen Reach: grey goblins, the beetle, crumbling ledges, the first health pack, the miller. | changed | built (`87f8af90`; `test_level_2`, 17). No miller (item 7); one waystone and one sword stand; stand-in art |
| 2 | Level 3, Giant Wood to the dunes: mushrooms and their spores, swaying vines, quicksand, sand scorpions, the shepherd girl. | changed | built as one level (`17319a64`, `c9dee6b3`; `test_giant_wood`, 22; R1–R15). No shepherd girl; quicksand does not halve the jump (Revision 9, G2); stand-in art |
| 3 | Level 4, The port and the crossing: the first staff stands, goblin archers, climbing ropes and rigging across two ships, the baker's boy. | changed | built (`c90413de`; `test_level_4`, 25). No staff stands, no climbing (footholds and rope swings instead), no baker's boy; stand-in art |
| 4 | Level 5, The border mountains: the avalanche chase (the screen scrolls on its own at 480 px/s), shield guards in the fortress, the blacksmith. | changed | built (`ec81f74f`; `test_level_5`, 18). The avalanche is a snow wall inside the level that follows at 480 px/s, not a screen that scrolls; no blacksmith; stand-in art |
| 5 | Level 6, Ambervale, after: a short approach, then Aldric Voss in three phases (24 health; amber volleys; shards and spike lines; the floor crumbling under a sweeping beam). | delivered | `3b95fb82`; `test_level_6`, 22 (VS1–VS16); LW `level_6`. Every part named is built; its art is stand-ins drawn in code, as my pitch's cut order allowed |
| 6 | Rudy's new moves: the shield block (hold K or C), the magic staff and its bolt, climbing; each a state in his state machine, with edge tests. | changed | the block only (`a7994213`; BL1–BL12), as a state inside play, not a new mode. The staff and climbing are dropped (Revision 10, L2) |
| 7 | Golden hearts from the four villagers: with all four, Rudy has 7 hearts. | dropped | no villagers: the first thing my pitch's cut order removed |
| 8 | The six levels played in order; a title menu with New journey, Continue and a controls hint; a pause menu with Resume, Restart level and Title; the "Level complete" card showing the level's time and its villager. | changed | all as promised (LW0–LW5, `test_menu_title`, `test_menu_pause`, `test_menu_end_card`), plus Quit and a pause line of every key. The card shows the time and the best, not a villager |
| 9 | Saving to `user://`, under rules written before the code: the levels completed, each level's best time and the villagers found, tested to survive a restart. | changed | completion and best time per level (S1–S10, written in `799317c2` before the save code in `d8074a21`); the round-trip test, and my quit-and-relaunch check. No villagers |
| 10 | One enemy driven by my Assignment 9 game-AI technique, with its tests. | delivered | the sand scorpion in Level 3; R1–R15, run three times each; the audit; my play against it |
| 11 | A Web build (`export_presets.cfg`, the package's SHA-256, played in a browser) with its frame time measured on a named machine and browser; or, if it fails, the exact blocker and a macOS build. | changed | the preset, the pack listing and the release attempt; the blocker is the missing templates, which I chose not to download. No macOS build either, since it needs templates too |
| 12 | A test report a stranger can rerun from a clean clone of the final tag. | delivered | [TEST-REPORT.md](TEST-REPORT.md), and its clean-clone rehearsal at `aedfd87d`. The clean clone of the tag `a10` itself can only run after the tag exists; its result is in `SUBMISSION.md`, not in this commit |

## What is not in the game, and why

- **Assignment 3's Blender props** (the waystone, the portal and the spikes in 3D) and Assignment 5's 3D-side work on them. They were made for the world map, which my Assignment 8 pitch cut, and the game is 2D. As for "a 3D interaction with the collision or physics behaviour specified in Assignment 4": my Assignment 4 on Canvas was the GDD, so none was ever specified. The 3D files stay in `../assignment-3/` and `../assignment-5/` (brief D5).
- **Generated art for Levels 2–6.** Their 81 images are stand-ins drawn in code by `tools/draw_stand_ins.py` from one module per level (11, 15, 20, 16 and 19); the grey goblins', the archers' and the pirate goblins' frames are recoloured from my Level 1 goblin. `--check` tells a stand-in from a real image. Level 1 and Rudy are Assignment 2's generated art.
- **Sound:** one new sound, SFX-HEAL for the health pack. The other designed sounds are not made (my decision of 2026-12-20).
- The staff, climbing, villagers and golden hearts, credits after Level 6, the story cards and the 3D world map: [GDD.md](GDD.md), section 13.

Every earlier layer is still in the build: generated art and sound (Assignment 2), the GDD (Assignment 4, now v3), the tint and outline shaders and their material (Assignment 5), the slash sparks and run dust (Assignment 6), Rudy's animation (Assignment 7) and the scorpion (Assignment 9).

## Generated assets and their terms

From `../assignment-2/SOURCES.md` and [SOURCES.md](SOURCES.md):
- Rudy, Level 1, the props and the goblin: the Gemini app (Google's terms).
- SFX-JUMP: Adobe Firefly.
- SFX-STOMP, -HURT, -PORTAL, -SLASH, -PICKUP and -HEAL: ElevenLabs, **free plan: non-commercial use only, and anything published with these sounds must have "elevenlabs.io" or "11.ai" in its title.** So a film that plays the game's sound carries that in its title, or plays the game muted.
- MUS-LOOP-01: Suno, free plan: personal, non-commercial use; Suno keeps the rights.

## The films

Both were made with the course's Brutalist workflow (`brutalist.art` at `ecb63431`) and its `walker` modifier, rendered natively in 4K landscape, and narrated by Liam (Kokoro `am_onyx`). The game is muted in both, my decision ("影片静音", "the films muted"): its sounds are ElevenLabs free-plan sounds (below), so a film that played them would need "elevenlabs.io" in its title. Both show the game source at `ea2b9a47`; `game/`, `teach/` and `scripts/` are unchanged from `5da58145` to the tag. Their gameplay is scripted input recorded by Claude Code on an isolated copy with its own `HOME`, and every gameplay frame says so: it is not a playtest. I watched both final exports to the end on 2026-12-20 and found no problem ("看完了，没问题", "watched it, no problem").

| | Film 1, *godot-walkthrough* | Film 2, *godot-gdd* |
|---|---|---|
| What it shows | what the finished game does: two launches of the real game, Levels 1–6, the scorpion with its debug view, a fall, Voss, the save surviving a relaunch | why it is specified that way: GDD v3 section by section with the four labels, the pitch ledger, the scorpion, the save rules, the export's evidence, and the five capacities |
| Title | Walker Rudy, finished: six levels, a scorpion, and a save that survives | Walker Rudy's GDD, Checked Against the Game. |
| File | `claude-liam-walker-rudy-walkthrough.mp4` | `claude-liam-walker-rudy-gdd.mp4` |
| SHA-256 | `367d0cae5f50f68a637095a1e8c04a159ad2b3715d958c4355ea6c0524262d74` | `21a17d678788512bb418b4bfc282f8aab860f6b39024b185a64bd62da30e1207` |
| Length and format | 447.8 s (7 min 28 s); 3840 × 2160, 30 fps | 668.1 s (11 min 08 s); 3840 × 2160, 30 fps |
| Link (Google Drive) | [claude-liam-walker-rudy-walkthrough.mp4](https://drive.google.com/file/d/1I5oG1JXynxM2D78g7MxUd4f0u7AV8Iu5/view?usp=drive_link) | [claude-liam-walker-rudy-gdd.mp4](https://drive.google.com/file/d/1c24K24DlGpUWAadmuQCemujbD1ZABnND/view?usp=drive_link) |
| Records | [`youtube/claude-liam-walker-rudy-walkthrough/`](youtube/claude-liam-walker-rudy-walkthrough/): beat sheet, script and prompts, capture and coverage, fact-check, review | [`youtube/claude-liam-walker-rudy-gdd/`](youtube/claude-liam-walker-rudy-gdd/): beat sheet, script and prompts, capture, GDD coverage and evidence, fact-check, review |

Film 2 needed one change to the toolkit: its figure grid of the GDD's screenshots tripped a type check meant for designed text, and on my word Claude exempted that figure slot from it, as the toolkit already does for three other checks. The line is only in my local `brutalist.art`; the patch is in Film 2's folder, and its README and [SOURCES.md](SOURCES.md) say why.

## Files

| File | What it is |
|---|---|
| [CHANGE-BRIEF.md](CHANGE-BRIEF.md) | the brief, Revision 1 committed before the first agent run, and Revisions 2–22 |
| [CLAUDE.md](CLAUDE.md) | the project's instructions for Claude Code |
| [HANDOFF.md](HANDOFF.md) | the last run's handoff: files, commands, real results, what is unverified |
| [GDD.md](GDD.md) | the GDD, v3, every feature labelled tested, implemented, proposed or human decision pending |
| [TEST-REPORT.md](TEST-REPORT.md) | every check's real result, on a clean clone, and my human checks |
| [PERFORMANCE.md](PERFORMANCE.md) | the two cost scripts against their `a6` and `a9` numbers |
| [FRICTIONAL.md](FRICTIONAL.md) | what I tried and what happened, and the five Supervisory Capacities |
| [SOURCES.md](SOURCES.md) | every asset, model and tool, and who did what |
| `game/` | the game; `game/export_presets.cfg` is the Web preset |
| `teach/` | Assignment 9's teaching projects, unchanged |
| `scripts/run-test.sh` | the test wrapper |
| `tools/` | the placeholder, stand-in, sound and capture tools; none ships |
| `sessions/` | every agent run's prompt, approval and answer |
| `figures/` | the GDD's figures |
| `youtube/` | both films' records, one folder each; the MP4s are not in git |
| `evidence/clean-clone-aedfd87d/` | the clean-clone rehearsal's logs, pack listing and export output, as TEST-REPORT cites them |
| `evidence/human-checks/` | the records of my human checks (the full session, the scorpion, quit and relaunch), as TEST-REPORT cites them |
| `design/`, `generated/` | SFX-HEAL's prompt, takes and generation log |

## Known limitations

- **Source-ready only:** no Web build and no browser playtest (above).
- **Stand-in art** in Levels 2–6, and no new sound but SFX-HEAL.
- **Tested on one machine:** macOS 15.1 on an Apple M3, Godot 4.7.2. The `HOME` backstop is verified on macOS only.
- **A clean-clone pass shows the build reproduces here.** It does not show that the game is fun, that an export runs elsewhere, or that a screen reader can use it. Every button carries an accessible name; no screen reader was tried.
- **The cost scripts** load Level 1 and the dunes' stage, not Levels 5 or 6.
- **The films** show scripted input, not a playtest, with the game muted. Rebuilding Film 2 needs its toolkit patch (above).
- More in [TEST-REPORT.md](TEST-REPORT.md), "Limitations".
