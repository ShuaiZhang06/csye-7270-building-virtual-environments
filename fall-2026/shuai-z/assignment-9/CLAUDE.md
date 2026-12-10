# CLAUDE.md — Assignment 9 (walker-rudy, 2D: the sand scorpion's state machine, and teaching it)

A scoped Claude Code session drafted this file from `sessions/prompt-1.txt` on 2026-12-10. I review it; the draft is committed unedited (`3768f252`) and my review apart from it. Claude Code made the review's corrections and its checks in our conversation the same day (`evidence/claude-md-review-probe/README.md`), and I approved them.

## Project context

- **Root.** This folder stands in for the game repository's root. The game is `game/`, and `teach/` sits beside it (`CHANGE-BRIEF.md`, "Starting point"). Run every command from this folder; the wrapper `cd`s here itself (`scripts/run-test.sh:47`).
- **Godot 4.7.2 stable**, `v4.7.2.stable.official.ed1daf0bf` (`logs/game_checks_60fps.log:1`). Features `"4.7"`, `"GL Compatibility"` (`game/project.godot:16`).
- **Renderer:** GL Compatibility on desktop and mobile (`game/project.godot:95-96`).
- **Physics:** 60 ticks/s, Godot's default: `game/project.godot` has no `[physics]` section (`game/project.godot:1-97`); measured in Assignment 7 (`../assignment-7/evidence/brief-probe/logs/slash_ticks_60fps_frame.log:3`).
- **Viewport** 1920 × 1080, `canvas_items` stretch, 1280 × 720 window (`game/project.godot:25-29`).
- **Input map today:** `move_left` A/←, `move_right` D/→, `jump` Space/W/↑, `toggle_debug` F1, `restart` Enter/keypad Enter, `slash` J/X, `pause` Esc, `mute_music` M, `mute_sfx` N (`game/project.godot:31-83`; decoded by `logs/probe_claude_md_review.log:4-12`). F9 is read in code (`game/app/vsync_debug.gd:15`), the only key read outside the map. F3 (`KEY_F3`, 4194334), the brief's key for `toggle_ai_debug`, is free (`logs/probe_claude_md_review.log:15-16`).
- **Rudy's state machine:** `game/content/rudy/rudy.gd`. `enum Mode` (`rudy.gd:41-49`), `var mode` (`:83`); `_pick_clip()` (`:296`) returns a clip name each physics tick, played through `RudyLook.play_clip()` (`:241`). The sword's hitbox is `_swing()` (`:246-258`), which defeats only a `Goblin` (`:253`).
- **Rudy's public API the scorpion may use:** `mode` (`rudy.gd:83`), `take_hit(from)` (`:133`), `bounce()` (`:164`), and his position. The goblin uses them the same way (`game/content/goblin/goblin.gd:57-60`).
- **Main runs one level:** `$Level1` and its waystone, portal and pickup are `@onready` paths (`game/app/main.gd:58-64`). After a death it calls `reset()` on every child of the level's `Enemies` (`main.gd:129-130`).
- **Clips:** one `AnimationPlayer`, `Look/AnimationPlayer`, on the physics callback (`game/content/rudy/rudy.tscn:76`), with the library `game/animations/rudy_animations.tres` (`rudy.tscn:7`). Unchanged by this assignment.
- **Import a fresh copy first:** `godot --headless --path game --import` (`../assignment-7/README.md:24`).

### Tests: always through the wrapper

`[GODOT_PROJECT=<project>] scripts/run-test.sh <test-file in <project>/tests/> <fps|realtime> [timeout-seconds]` (`scripts/run-test.sh:2-3`, `:48-52`).
- `GODOT_PROJECT` defaults to `game` (`:48`). A number runs `--fixed-fps <n>`; `realtime` runs without it (`:54-58`). Timeout 120 s by default; status 124 means a hang (`:66`).
- A `.tscn` runs as the scene; a `.gd` runs with `--script` (`:59-63`). Tests that load Rudy are scenes, because a `--script` run cannot compile code naming the `Sfx` autoload (`../assignment-7/evidence/brief-probe/README.md:5`).
- The log is `logs/<project folder's basename>_<test>_<fps>fps.log` or `_realtime.log`, e.g. `logs/game_checks_60fps.log`, `logs/solution_test_e1_emerge_60fps.log` (`:65`).
- Exit 0 is not enough: the run fails on `SHADER ERROR`, `SCRIPT ERROR`, the resource-load lines and `couldn't resolve track` (`:68-73`). Ten of the fourteen baseline logs end with `ERROR: N resources still in use at exit` and its `at:` line (e.g. `logs/game_checks_60fps.log:147`); the clips log and the three config logs (`test_slash_sparks_config`, `test_run_dust_config` at 60 and realtime) do not. The wrapper does not match that line.

**The game: earlier tests, the baseline** (run 2026-12-07 on `d0b12ee0`; `TEST-REPORT.md:14-35`). Each must keep its count with 0 FAIL.
```bash
scripts/run-test.sh test_rudy_clips.tscn 60            # 51 PASS (logs/game_test_rudy_clips_60fps.log:56)
scripts/run-test.sh test_rudy_states.tscn 60           # 99 PASS (logs/game_test_rudy_states_60fps.log:7125)
scripts/run-test.sh test_rudy_edges.tscn 60            # 108 PASS (logs/game_test_rudy_edges_60fps.log:6679)
scripts/run-test.sh test_rudy_edges.tscn 30            # 66 PASS (logs/game_test_rudy_edges_30fps.log:734)
scripts/run-test.sh test_rudy_pin.tscn 60              # 20 PASS (logs/game_test_rudy_pin_60fps.log:980)
scripts/run-test.sh checks.tscn 60                     # 141 PASS, "all checks passed" (logs/game_checks_60fps.log:3-144)
scripts/run-test.sh invulnerable_tint_checks.tscn 30   # also 60 and 144: 15 PASS each (logs/game_invulnerable_tint_checks_{30,60,144}fps.log:20)
scripts/run-test.sh test_slash_sparks_config.gd 60     # 108 checks + summary PASS (logs/game_test_slash_sparks_config_60fps.log:3-111)
scripts/run-test.sh test_slash_sparks_state.tscn 60    # 14 PASS (logs/game_test_slash_sparks_state_60fps.log:17)
scripts/run-test.sh test_run_dust_config.gd 60         # 61 checks + summary PASS (logs/game_test_run_dust_config_60fps.log:3-64)
scripts/run-test.sh test_run_dust_config.gd realtime   # the same 61 (logs/game_test_run_dust_config_realtime.log:3-64)
scripts/run-test.sh test_run_dust_state.tscn 60        # 14 PASS (logs/game_test_run_dust_state_60fps.log:17)
```

**The game: the scorpion's rule tests.** Not written yet. The brief plans `game/tests/test_scorpion_*.tscn` at 60 fps, covering R1-R14, with `scripts/run-test.sh test_scorpion_rules.tscn 60` as its example (`CHANGE-BRIEF.md`, sections 4.4 and 5). The scorpion (`game/content/scorpion/`) and the desert stretch (`game/content/dunes/dunes.tscn`) do not exist yet either (sections 1, 4.1, 5). They drive Rudy only with `Input.parse_input_event` on D, A, Space, J (Esc to pause), read only `state`, positions, hearts, gear and `Sfx` counts, never call `_decide()` and never set `state` (section 4.4). `checks.gd` uses `Input.action_press`; leave it.

**The teaching projects.** `teach/starter/` and `teach/solution/` do not exist yet (section 5). Each will be a standalone Godot project with the same three checks in its own `tests/` (sections 3, 5, 6):
```bash
GODOT_PROJECT=teach/starter  scripts/run-test.sh test_e1_emerge.tscn 60    # likewise test_e2_give_up.tscn, test_e3_ledge.tscn
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60    # likewise test_e2_give_up.tscn, test_e3_ledge.tscn
```
- On **the solution**, all three pass (section 6).
- On **the starter**, each fails on its exercise's behaviour assertion, not on an error line (section 6):
  - E1 (O1): BURIED on the title; EMERGING on the first tick Rudy is in play and within 250 px; CHASING 24 ticks later.
  - E2 (O2): its first two assertions pass (keeps chasing between 250 and 450 px for 2 s; a second time out of range counts from zero); the third fails, still `CHASING` on the tick the seed predicts. With the timer not reset, the second fails (section 6, "added 2026-12-10").
  - E3 (O3): the placeholder probe always reports ground, so the gap scene's assertion (x does not pass the edge, y stays on the ground line) fails.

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
| Rudy's `mode`, gear, hearts, position | `rudy.gd`. Main sets `mode` only at the title and play start (`game/app/main.gd:82`, `:109`), as before |
| `Look/Sprite` `frame`, `visible`; `Look/SlashRig` and its rig's keyed properties | `Look/AnimationPlayer`; texture set only in `rudy.tscn:34`; `autoplay` empty (`rudy.tscn:74`) |
| `Look`'s `scale.x` (facing), `modulate.a` (flash) | `Rudy` (`rudy.gd:238-239`) |
| Which clip plays | `Rudy`, only through `RudyLook.play_clip()` (`rudy.gd:109`, `:241`) |
| `SwordHitbox/Shape` `disabled`, `position` | `Rudy`'s `_swing()` (`rudy.gd:246-249`); never keyed |
| The scorpion's `state` (planned) | its own script, `game/content/scorpion/scorpion.gd`: every transition in one `_decide()`, each state's setup in one `_enter(state)`; `state` is read-only to tests and the debug view; an exported `start_state` is set only in scene files (`CHANGE-BRIEF.md` section 4.1) |
| The scorpion's effect on Rudy (planned) | only his public API: read `mode` and position, call `take_hit()` and `bounce()`. It never sets his state, position or hearts (section 4.1) |

No `AnimationTree`, second `AnimationPlayer`, `AnimatedSprite2D` or RESET clip exists for Rudy, and none is added.

## Godot 4 names

- Use Godot 4 class, property and method names for 4.7.2, never Godot 3 names: `loop_mode`, not `loop`; `speed_scale`, not `playback_speed`; `AnimatedSprite2D` with `sprite_frames`, not `AnimatedSprite`/`frames`/`playing` (`../assignment-7/evidence/brief-probe/README.md`); `Area2D` with `monitorable`/`monitoring`; `PhysicsShapeQueryParameters2D` and `intersect_shape()`, as the goblin uses them (`goblin.gd:36`, `:58`); for the ground-ahead probe, `PhysicsRayQueryParameters2D.create(from, to)` and `PhysicsDirectSpaceState2D.intersect_ray()`, both present on 4.7.2 (`logs/probe_claude_md_review.log:17-20`); `RandomNumberGenerator` with `seed`, which repeats its draws (`:21`).
- `callback_mode_process`: physics is 0 (`../assignment-7/evidence/brief-probe/logs/anim_clock_physics_60fps.log:3`).
- Key times and `Animation.step` are 32-bit floats: compare with `is_equal_approx` or a tolerance (`../assignment-7/logs/probe_headless_facts_60fps.log:12-17`).
- If you are unsure a class, property or method exists in 4.7.2, say so, then check it (`ClassDB`, or load and read back) instead of guessing.

## Out of scope

- How Rudy moves, jumps, swings, gets hurt, flashes and respawns; collision shapes and layers; every existing input action. The only edit to `rudy.gd` is letting the live sword cut a scorpion at `rudy.gd:253`.
- Main's level states and its reset loop. Main may only learn which level to run, with Level 1 as the default, and gain a `go_on` path on the end card; the title, the hint "Press Enter to play again" and Enter's effect stay (`CHANGE-BRIEF.md` section 4.3).
- The input map gains exactly `toggle_ai_debug` and `go_on`; nothing else in `game/project.godot` changes (section 4.3).
- Level 1 and its goblins: no scorpion goes there (section 1; `game/tests/checks.gd:1567`).
- Effects, clips and animations, audio and its calls, the HUD beyond the end card's one line, `game/shaders/`, `scripts/run-test.sh`.
- Earlier tests: never edited to pass. A FAIL is classified, not edited away.
- No state-machine or behaviour-tree addon, no `AnimationTree`, no navigation server (section 9, answers 1 and 3), no new generated art (section 4.1).

## Unconfirmed

- `go_on` on → and D: both keys already belong to `move_right` (`game/project.godot:41-42`). The brief expects this (F10, R13); how `go_on` is kept from firing in play is for step 2's plan.
- The import command and the Assignment 7 evidence live in `../assignment-7/`, not in this folder. I confirmed the files exist and `README.md:24`, but did not reread every cited line.
