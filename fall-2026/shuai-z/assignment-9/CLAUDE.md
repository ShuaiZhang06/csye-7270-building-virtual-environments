# CLAUDE.md — Assignment 9 (walker-rudy, 2D: the sand scorpion's state machine, and teaching it)

A scoped Claude Code session drafted this file from `sessions/prompt-1.txt` on 2026-12-10. I review it; the draft is committed unedited (`3768f252`) and my review apart from it. Claude Code made the review's corrections and its checks in our conversation the same day (`evidence/claude-md-review-probe/README.md`), and I approved them. On 2026-12-11, after step 7 (`cb462ddb`), Claude Code brought the project context, the test list, "One authority" and "Unconfirmed" up to date with the game as built, at my request. After assignment Step 3 (`a394b269`), it rewrote "The teaching projects" and "Unconfirmed" to match `teach/` as built, also at my request. After the tutorial, the debugging guide, my fresh-clone walkthrough and the tryout (`b1b18c73`), it added the teaching documents, the licence and the F3 view's new lines to "The teaching projects" and rewrote "Unconfirmed", again at my request. After my in-play check, it updated "Unconfirmed" to match. "Ownership" did not change any of these times.

## Project context

- **Root.** This folder stands in for the game repository's root. The game is `game/`, and `teach/` sits beside it (`CHANGE-BRIEF.md`, "Starting point"). Run every command from this folder; the wrapper `cd`s here itself (`scripts/run-test.sh:47`).
- **Godot 4.7.2 stable**, `v4.7.2.stable.official.ed1daf0bf` (first line of every log). Features `"4.7"`, `"GL Compatibility"` (`game/project.godot:16`).
- **Renderer:** GL Compatibility on desktop and mobile (`game/project.godot:106-107`).
- **Physics:** 60 ticks/s, Godot's default: `game/project.godot` has no `[physics]` section; the cost script prints "Physics ticks per second: 60" (`logs/game_cost_scorpions_60fps.log`).
- **Viewport** 1920 × 1080, `canvas_items` stretch, 1280 × 720 window (`game/project.godot:25-29`).
- **Input map:** `move_left` A/←, `move_right` D/→, `jump` Space/W/↑, `toggle_debug` F1, `restart` Enter/keypad Enter, `slash` J/X, `pause` Esc, `mute_music` M, `mute_sfx` N, and, added in step 2b, `toggle_ai_debug` F3 and `go_on` D/→ (`game/project.godot:31-93`). `go_on` shares D and → with `move_right`; Main reads it only as a fresh press on Level 1's end card (`game/app/main.gd:127-132`). F9 is read in code (`game/app/vsync_debug.gd:15`), the only key read outside the map. `test_input_map_pin.gd` pins all eleven.
- **Rudy's state machine:** `game/content/rudy/rudy.gd`. `enum Mode` (`rudy.gd:41`), `var mode` (`:83`); `_pick_clip()` (`:299`) returns a clip name each physics tick, played through `RudyLook.play_clip()` (`:241`). The sword's hitbox is `_swing()` (`:247`), which defeats a `Goblin` or a `Scorpion` in its live box (`:254-257`).
- **Rudy's public API the scorpion uses:** `mode` and `can_be_touched()` (`rudy.gd:83`, `:113`), `take_hit(from)` (`:133`), `bounce()` (`:164`), and his position and `velocity.y`. The goblin uses them the same way (`game/content/goblin/goblin.gd:57-60`).
- **Main runs one level:** Level 1 by default, or the scene named by `Main.level_path` in its place (`game/app/main.gd:57`, `_take_level()` `:79`); its waystone, portal and pickup are taken from that level (`:70-72`). After a death it calls `reset()` on every child of the level's `Enemies` (`:160-161`).
- **The scorpion:** `game/content/scorpion/scorpion.gd` and `scorpion.tscn`, an `Area2D`. States BURIED, EMERGING, CHASING, BURROWING, DEFEATED; every transition in `_decide()` (`scorpion.gd:203`), each state's setup in `_enter()` (`scorpion.gd:226`); `state` is read-only (`scorpion.gd:81`). Exported `start_state` (`scorpion.gd:74`) and `rng_seed` (`scorpion.gd:78`). Its debug view is `scorpion_debug.gd` on the `AiDebug` node, off at start, flipped by F3.
- **The desert stretch:** `game/content/dunes/dunes.tscn`, reached by `go_on` from Level 1's end card. Scorpions A, B, C, D at x 1300, 2900, 3200, 3850, each seeded with its start x; the sword at 2000, the waystone at 2300, the gap from 4100 to 4300, the teleport circle at 4800.
- **Clips:** one `AnimationPlayer`, `Look/AnimationPlayer` (`game/content/rudy/rudy.tscn:69`), on the physics callback, with the library `game/animations/rudy_animations.tres` (`rudy.tscn:7`). Unchanged by this assignment.
- **Import a fresh copy first:** `godot --headless --path game --import` (`../assignment-7/README.md:24`).

### Tests: always through the wrapper

`[GODOT_PROJECT=<project>] scripts/run-test.sh <test-file in <project>/tests/> <fps|realtime> [timeout-seconds]` (`scripts/run-test.sh:2-3`, `:48-52`).
- `GODOT_PROJECT` defaults to `game` (`:48`). A number runs `--fixed-fps <n>`; `realtime` runs without it (`:54-58`). Timeout 120 s by default; status 124 means a hang (`:66`).
- A `.tscn` runs as the scene; a `.gd` runs with `--script` (`:59-63`). Tests that load Rudy or the scorpion are scenes, because a `--script` run cannot compile code naming the `Sfx` autoload (`../assignment-7/evidence/brief-probe/README.md:5`). The cost script is the exception: it names no game class and loads scenes at runtime.
- The log is `logs/<project folder's basename>_<test>_<fps>fps.log` or `_realtime.log`, e.g. `logs/game_checks_60fps.log`, `logs/solution_test_e1_emerge_60fps.log` (`:65`).
- Exit 0 is not enough: the run fails on `SHADER ERROR`, `SCRIPT ERROR`, the resource-load lines and `couldn't resolve track` (`:68-73`). Many logs end with `ERROR: N resources still in use at exit` and an ObjectDB leak warning; these come and go between runs, and the wrapper does not match them (`TEST-REPORT.md`, step 5).

**The game: earlier tests, the baseline** (`TEST-REPORT.md`, "Baseline"). Each must keep its count with 0 FAIL; the count is on its log's `RESULT` line or in its PASS lines.
```bash
scripts/run-test.sh test_rudy_clips.tscn 60            # 51 PASS
scripts/run-test.sh test_rudy_states.tscn 60           # 99 PASS
scripts/run-test.sh test_rudy_edges.tscn 60            # 108 PASS; and at 30: 66 PASS
scripts/run-test.sh test_rudy_pin.tscn 60              # 20 PASS
scripts/run-test.sh checks.tscn 60                     # 141 PASS, "all checks passed"; its res:// path check counts 124 paths at cb462ddb
scripts/run-test.sh invulnerable_tint_checks.tscn 30   # also 60 and 144: 15 PASS each
scripts/run-test.sh test_slash_sparks_config.gd 60     # 108 checks + summary PASS
scripts/run-test.sh test_slash_sparks_state.tscn 60    # 14 PASS
scripts/run-test.sh test_run_dust_config.gd 60         # 61 checks + summary PASS; also realtime, the same 61
scripts/run-test.sh test_run_dust_state.tscn 60        # 14 PASS
```

**The game: the pins and the scorpion's tests** (`TEST-REPORT.md`, "Pins before the change" and "Technique behaviour"). Every scorpion rule test extends `game/tests/scorpion_rule_test.gd`, runs the real Main at 60 fps, drives Rudy only with `Input.parse_input_event` (D, A, Space, J, Esc, Enter, →, F3), prints `FIXTURE:` for every placement of Rudy, reads `state`, positions, `facing`, hearts, gear and `Sfx` counts, and never calls `_decide()` or sets `state`. Expected values come from the brief, never from the scorpion's constants.
```bash
scripts/run-test.sh test_input_map_pin.gd 60           # 4 PASS (P1-P4)
scripts/run-test.sh test_level_flow_pin.tscn 60        # 5 PASS (L1-L5)
scripts/run-test.sh test_scorpion_r01_buried.tscn 60   # R1: 3 PASS
# likewise, each at 60: r02_wake 3, r03_emerge 4, r04_chase 7, r05_ledge 2, r06_hysteresis 2, r07_give_up 3,
# r08_burrow 4, r09_defeated 3, r10_reset 2, r11_pause 3, r12_debug 3, r13_go_on 9, r14_flow 6, r15_territory 3
scripts/run-test.sh cost_scorpions.gd 60 300           # PASS budget: about 0.0043 ms per scorpion per frame <= 0.05; run in three fresh processes
```
Each rule test's mutations, which make it fail on purpose, are in `evidence/step-*/` and `evidence/r15-territory/`; a test that cannot fail tests nothing.

**The teaching projects** (`evidence/step-3-exercises/README.md`; `TEST-REPORT.md`, "Exercise checks"). `teach/solution/` and `teach/starter/` are standalone Godot 4.7 projects, GL Compatibility, 60 ticks/s. Import each once in a fresh clone: `godot --headless --path teach/solution --import`, likewise `teach/starter`.
```bash
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60   # 3 PASS; likewise test_e2_give_up.tscn 3, test_e3_ledge.tscn 3
GODOT_PROJECT=teach/starter  scripts/run-test.sh test_e1_emerge.tscn 60   # exit 1 on an assertion; likewise e2, e3 (below)
```
- On **the solution** every check passes, 3 PASS each (`logs/solution_test_e*_60fps.log`).
- On **the starter** every check fails on an assertion, never on an error line (`logs/starter_test_e*_60fps.log`):
  - E1 (O1): E1.1 passes; E1.2 fails (Rudy within 250 px, the scorpion still BURIED); E1.3 fails (never EMERGING).
  - E2 (O2): E2.1 and E2.2 pass; E2.3 fails (still CHASING at the seed's give-up time, 88 ticks for seed 600), as section 6 says.
  - E3 (O3): E3.1 passes (flat ground); E3.2 fails (the front passes the gap's edge); E3.3 fails.
- **What differs.** The two projects differ only in `project.godot`'s name and description and in `scorpion/scorpion.gd`; `diff -r --exclude=.godot teach/solution teach/starter` shows nothing else. The learner's parts are the `BURIED` and `EMERGING` branches of `_decide()` (E1), its `CHASING` branch (E2), and `_chase()` with `_ground_ahead()` (E3) (`teach/starter/scorpion/scorpion.gd:120-127`, `:168-189`). Never put solution code in the starter to make a check behave.
- **What they hold**, greybox only, no generated art: the teaching scorpion (`teach/*/scorpion/scorpion.gd`: BURIED, EMERGING, CHASING, BURROWING, with the game's numbers; no touch, stomp, sword or territory) and its F3 debug view (`teach/*/scorpion/scorpion_debug.gd`, one identical file: the state, Rudy's distance, `x …, front …`, and in CHASING the give-up time and `ray x …, ground` or `gap`); `StandIn` (`teach/*/stand_in/stand_in.gd`), a stand-in for Rudy named `Rudy`, on the game's keys and Rudy's run and jump numbers, with modes `WAITING` and `PLAY` and `is_in_play()`; `GroundBlock` (`teach/*/world/ground_block.gd`); one scene per scenario, `scenes/e1_wake.tscn`, `e2_give_up.tscn`, `e3_flat.tscn`, `e3_gap.tscn`. Enter is the action `start` there.
- **The checks** are the same files in both `tests/`. Each extends `teach/*/tests/exercise_check.gd`: it runs its scene at 60 fps, moves Rudy only by key events, prints `FIXTURE:` for every placement, takes its numbers from the brief, and prints one PASS/FAIL line per assertion with a `HINT:` line on a FAIL. Section 6's failure messages are E1.2's, E2.2's and E3.2's hints.
- **The documents.** `teach/TUTORIAL.md` is mine (see "Ownership"); its seven blocks that begin "Note added by Claude Code" were added at my request and are Claude's. `teach/DEBUGGING.md` was drafted by Claude Code from the record: part A, failures that happened; part B, faults written on purpose (m40-m52); part C, my walkthrough and the tryout. `teach/LICENSE` is the MIT licence, for everything in `teach/`. A learner's clone holds only `teach/` and `scripts/` (`teach/TUTORIAL.md`, "Set up a fresh clone").
- **The starter's logs are evidence.** Every run writes its log again. On the unedited starter a run reproduces the committed log byte for byte (`TEST-REPORT.md`, "Fresh-clone walkthrough"), so a changed starter log means the starter or a check changed.
- **Unlike the game**, Rudy comes before the scorpion in every teaching scene, so it senses him on the same tick; each check aborts if a scene puts the scorpion first (`teach/*/tests/exercise_check.gd:60`).
- Their mutations, m40-m51, are in `evidence/step-3-exercises/mutations/`; among them is one for each of the four predicted learner challenges (section 7). m52, run for the debugging guide (`state` written instead of calling `_enter()`), is in `evidence/debugging-guide/`.

## Current change

@CHANGE-BRIEF.md

## Ownership

- Every file in `game/shaders/` (the `.gdshader` files and their `.uid` files) is written by hand by me and is never edited by an agent.
- The tutorial's prose, `teach/TUTORIAL.md`, and the learning objectives, `CHANGE-BRIEF.md` section 3, are mine; agents do not edit them. The same holds for the other parts the brief marks as mine: section 2 (the learner), section 6 (the exercise plan), section 7 (the learner challenges) and answer 4 in section 9 (`CHANGE-BRIEF.md`, "Who wrote what"). In each, my Chinese original is the authority, not the English translation.
- `scripts/run-test.sh` stays as committed in `3eaded29` (`CHANGE-BRIEF.md` section 4.3: unchanged except for the project path, which that commit added).
- Clips live as resources in `game/animations/` or in the scene that owns them, never built in code at runtime. A test may damage an in-memory copy for a negative check and never save it (`game/tests/test_rudy_clips.gd:34-38`).
- Git is read-only for agents: `status`, `diff`, `log`, `show`. No commit, stage, stash, reset, restore, clean, branch switch or file deletion through git. Commits are mine.

## One authority

Exactly one writer for each piece of state. Never add a second.

| What | Its one writer |
|---|---|
| Rudy's `mode`, gear, hearts, position | `rudy.gd`. Main sets `mode` only at the title and play start (`game/app/main.gd:106`, `:140`), as before. Tests place Rudy only as a printed fixture |
| `Look/Sprite` `frame`, `visible`; `Look/SlashRig` and its rig's keyed properties | `Look/AnimationPlayer`; texture set only in `rudy.tscn:34`; `autoplay` empty (`rudy.tscn:74`) |
| `Look`'s `scale.x` (facing), `modulate.a` (flash) | `Rudy` (`rudy.gd:238-239`) |
| Which clip plays | `Rudy`, only through `RudyLook.play_clip()` (`rudy.gd:109`, `:241`) |
| `SwordHitbox/Shape` `disabled`, `position` | `Rudy`'s `_swing()` (`rudy.gd:248-250`); never keyed |
| The scorpion's `state` | its own script: every transition in `_decide()`, each state's setup in `_enter()`; `state` is read-only to tests and the debug view (its setter pushes an error); `start_state` is set only in scene files (the game's scorpions BURIED, the cost arena's CHASING) |
| The scorpion's give-up count (`give_up_ticks`, `out_ticks`) and its RNG | its own script, in `_enter()` and `_decide()`; the RNG is seeded from `rng_seed` in `_ready()` and `reset()`, never `randomize()`d |
| The scorpion's effect on Rudy | only his public API: read `mode`, position and `velocity.y`, call `take_hit()` and `bounce()`. It never sets his state, position or hearts |
| The debug view | `scorpion_debug.gd` writes only its own `visible` and draws; it reads the scorpion's public fields, and nothing reads it (R12, F9) |

No `AnimationTree`, second `AnimationPlayer`, `AnimatedSprite2D` or RESET clip exists for Rudy, and none is added.

## Godot 4 names

- Use Godot 4 class, property and method names for 4.7.2, never Godot 3 names: `loop_mode`, not `loop`; `speed_scale`, not `playback_speed`; `AnimatedSprite2D` with `sprite_frames`, not `AnimatedSprite`/`frames`/`playing` (`../assignment-7/evidence/brief-probe/README.md`); `Area2D` with `monitorable`/`monitoring`; `PhysicsShapeQueryParameters2D` and `intersect_shape()`, as the goblin and the scorpion use them (`goblin.gd:58`, `scorpion.gd:187`); `PhysicsRayQueryParameters2D` and `PhysicsDirectSpaceState2D.intersect_ray()` for the ground probe (`logs/probe_claude_md_review.log:17-20`); `RandomNumberGenerator` with `seed`, which repeats its draws (`:21`).
- An area query finds an `Area2D` whether or not it is `monitorable` (`evidence/step-0-probe/README.md`, fact 3); what keeps a scorpion harmless outside CHASING is its state.
- `draw_string()` on 4.7.2 takes 11 parameters, the last `oversampling` (`evidence/step-0-probe/README.md`, fact 5).
- An `Array`'s `max()` and `min()` return a Variant: type the variable (`var x: float = …`), since `:=` cannot infer it (`evidence/step-7-cost/README.md`).
- `callback_mode_process`: physics is 0 (`../assignment-7/evidence/brief-probe/logs/anim_clock_physics_60fps.log:3`).
- Key times and `Animation.step` are 32-bit floats: compare with `is_equal_approx` or a tolerance (`../assignment-7/logs/probe_headless_facts_60fps.log:12-17`).
- If you are unsure a class, property or method exists in 4.7.2, say so, then check it (`ClassDB`, or load and read back) instead of guessing.

## Out of scope

- How Rudy moves, jumps, swings, gets hurt, flashes and respawns; collision shapes and layers; every existing input action. The only edit to `rudy.gd` is the sword cutting a scorpion (`rudy.gd:256-257`, step 5).
- Main's level states and its reset loop. Main only learned which level to run, with Level 1 as the default, and a `go_on` path on Level 1's end card; the title, the hint "Press Enter to play again" and Enter's effect stay (`CHANGE-BRIEF.md` section 4.3).
- The input map gained exactly `toggle_ai_debug` and `go_on`; nothing else in `game/project.godot` changes (section 4.3).
- Level 1 and its goblins: no scorpion goes there (section 1; `game/tests/checks.gd:1567`).
- Effects, clips and animations, audio and its calls, the HUD beyond the end card's one line, `game/shaders/`, `scripts/run-test.sh`.
- Earlier tests: never edited to pass. A FAIL is classified, not edited away. A re-pin (step 3) changes only the expected values a planned change was predicted to break, in a commit of its own.
- No state-machine or behaviour-tree addon, no `AnimationTree`, no navigation server (section 9, answers 1 and 3), no new generated art (section 4.1).

## Unconfirmed

- The import command and the Assignment 7 evidence live in `../assignment-7/`, not in this folder. I confirmed the files exist and `README.md:24`, but did not reread every cited line.
- The teaching projects were seen in a window in `e1_wake.tscn` (`TEST-REPORT.md`, "Exercise checks"), in my fresh-clone walkthrough, which used the F3 view but did not record which scenes ("Fresh-clone walkthrough"), and in the starter's `e3_gap.tscn` after the view gained its `x …` and `ray x …` lines, which I looked at and reported no problem with ("Fresh-clone walkthrough").
- My in-play check of the game (`TEST-REPORT.md`, "In play, every scenario") does not record which scenarios each run covered.
- Nobody has answered the E1 prediction question (`teach/TUTORIAL.md:108`) yet.
