I've only read files: nothing is edited, staged or run. The baseline counts below come from CLAUDE.md, and step 0 reruns them.

# Part 1 — Inspection

## 1.1 What the technique replaces

**Nothing.** No scorpion and no desert stretch exist, and no code in the game decides for one. The nearest existing thing is the goblin. The scorpion copies its patterns but leaves it alone.

**What decides the goblin's behaviour today** (`game/content/goblin/goblin.gd`):
- **Patrol.** `_patrol()` (`:88-97`) is a position check plus a `facing` flag: turn at `_start_x + patrol_distance`, or at `_start_x`.
- **Order each tick** (`:49-60`): if dead, count the squash down and hide. Otherwise patrol, then make one `intersect_shape` query on the Player layer (`:36`, `:44-46`, `:57-58`).
- **Touch** (`:100-109`): a stomp if Rudy is falling and his soles were within `STOMP_MARGIN` of its top before his last move; otherwise `take_hit(global_position)`.
- **Defeat** (`:65-73`) is guarded by `dead`. It turns `monitorable` off with `set_deferred` and plays one stomp sound.
- **Reset** (`:77-85`) is what Main calls after a death (`game/app/main.gd:129-130`).
- **Placement:** `Area2D` on layer 4 (Enemy), mask 2, `monitoring = false` (`goblin.tscn:10-13`). Level 1 places three goblins (`level_1.tscn:67-77`), all at y = 840.

**Tests that cover goblins.** None changes.
- `checks.gd` 1c (`:471-474` onward): stomps and hits.
- `checks.gd` 1d: the sword cut (`:765-788`).
- `checks.gd` 2c (`:1065-1094`): box and frames.
- The route helper treats every `Level1/Enemies` child as a `Goblin` (`:1567-1568`).
- `test_rudy_states.gd`: S6 and S7 (`:446-493`), plus the goblin route helper (`:595`).
- `test_slash_sparks_state.gd`: S11 (`:260`) and S12 (`:275`).

## 1.2 Existing code the change touches, and what pins it

| Touch point | Where it is now | Existing tests that pin it | New pin first? |
|---|---|---|---|
| **Main's level loading** | `$Level1` and its waystone, portal and pickup are `@onready` (`main.gd:58-64`). The level's nodes are read by name (`:68`, `:71`, `:129`, `:146`). The title is gated by `static var title_shown` (`:49`, `:80-83`) | Every test that instantiates `main.tscn` runs Level 1 by default: `checks.gd:57`, `:135-144` (and `REQUIRED_NODES` `:59` requires `Level1`, `Level1/Waystone` and `Level1/Portal` in `main.tscn`); `test_rudy_states.gd:43`; `test_rudy_edges.gd:64`; `invulnerable_tint_checks.gd:24`; `test_run_dust_state.gd:21`; `test_slash_sparks_state.gd:18` | **Yes, a small one.** Every test adds Main as a child, so `_restart()` always emits `restart_requested` (`main.gd:210-211`). The real path, `reload_current_scene()` (`:208-209`), is not pinned anywhere |
| **The end card** | `_on_portal_reached` (`main.gd:184-197`) sets `_end_card_shown`, and `_process` reads `restart` only while it is set (`:100-102`). `Hud.show_end_card` (`hud.gd:71-74`). Nodes: `hud.tscn:137-186` (`Title` "Level complete", `Hint` "Press Enter to play again") | `checks.gd:425`: Enter on the card emits one restart. `checks.gd:73` requires `EndCard/Lines/Title` and `/Hint` to exist. **No test checks the text, the number of lines, or that D or → does nothing on the card** | **Yes.** go_on changes what D and → do on this card, so that is pinned first |
| **The input map** | `game/project.godot:31-83`: 9 actions, with D and → on `move_right` | No test. Only the probe log decodes them (`logs/probe_claude_md_review.log:4-16`) | **Yes.** A pin of the 9 actions and their keys, and that F3 is free |
| **The sword** | `_swing()` (`rudy.gd:246-258`). The query uses mask 4 and areas only (`:103-106`). Only `contact.collider is Goblin` is defeated (`:253-254`) | `checks.gd` 1d (`:767`, `:781`, `:788`); `test_slash_sparks_state.gd` S4 (`:152`) and S11 (`:260`); `test_rudy_states.gd:1052` (the hitbox's live window); `test_rudy_pin.gd` I8 (`:658`) | **No.** What changes is only what happens to a target that doesn't exist yet. The goblin's side stays pinned by the tests listed, which must keep their counts (pin 20, states 99, edges 108/66, checks 141, sparks 14) |

# Part 2 — The plan

## 2.1 Nodes and scripts

**New files**
- `game/content/scorpion/scorpion.gd` and `scorpion.tscn`.
  - `Scorpion`, an `Area2D`: layer 4, mask 2, `monitoring = false`, as the goblin.
  - Children: `Shape` (a 72 × 36 rectangle at (0, −18), *proposed*), `Ripple` (Line2D), `Body` and `Squash` (Polygon2D greybox), and `AiDebug` (step 6).
- `game/content/scorpion/scorpion_debug.gd`: the debug view (step 6).
- `game/content/dunes/dunes.tscn`. It has no script: StaticBody2D blocks with sand-coloured `ColorRect`s, and a `CanvasLayer` at layer −10 holding a plain sky `ColorRect`.
  - It has the nodes Main reads: `StartPoint` (300, 840), `Ground` (0–4100 and 4300–5100, top at y = 840), `Hazards` (empty), `Enemies` (A 1300, B 2900, C 3200, D 3850, each with its own `rng_seed`), `SwordPickup` 2000, `Waystone` 2300, `Portal` 4800, and `Bounds/Left` and `Bounds/Right` (x = 5100).

**The machine** (CHANGE-BRIEF 4.1)
- `enum State { BURIED, EMERGING, CHASING, BURROWING, DEFEATED }`.
- `@export var start_state := State.BURIED` and `@export var rng_seed := 0`.
- `var state: State` is a getter only, over `_state`, which only `_enter()` writes.
- Timers count physics ticks as integers, not float seconds, so the counts are exact: EMERGE 24, BURROW 24, SQUASH 24.
- Give-up: on each entry to CHASING, `_give_up_ticks = ceili((1.0 + _rng.randf_range(0.0, 0.5)) * 60)`. `_rng` is the scorpion's own `RandomNumberGenerator`. `_ready()` and `reset()` both set `_rng.seed = rng_seed`, and nothing calls `randomize()`.

**Each `_physics_process(delta)`: sense, then decide, then act**
1. **Sense:** distance to Rudy (feet to feet), and whether Rudy is in play (`mode == PLAY or HURT`).
2. **Decide:** `_decide()` holds every transition and calls `_enter(new)` once.
3. **Act:** what the state (after any change) does:
   - **CHASING:** face Rudy unless he is within 2 px in x. Ray-probe the ground at the front edge after this tick's step. Step `260 * delta` only if the probe hits, so the front stops 0–4.3 px from an edge (R5 allows 10). Then run the touch query and goblin-style stomp-or-hit logic (copied from `goblin.gd:100-109`).
   - **DEFEATED:** count the squash down.
   - **Other states:** nothing; there is no touch query.
- `defeat(cause)` acts only in CHASING. It is the guard for R1, R3, R8 and R9 whether or not the query still sees the area (see step 0, probe 3).
- `reset()` puts it back at its start x, reseeds the RNG, calls `_enter(start_state)` and sets `visible = true`.

**Tick order.** Main's level is child 0, ahead of Rudy (`main.tscn`), so each tick a scorpion reads where Rudy was at the end of the previous tick, the same as the goblin. Every test samples after both have moved. So the scorpion's decision on tick t+1 uses exactly the distance the test saw on tick t, and the tests can assert exact ticks (below).

## 2.2 How the AI reads game state without writing it

**Finding Rudy.** In `_ready()` it walks up its ancestors to the first one with a child named `Rudy` (Main in the game, the arena in the cost script, the stand-in's scene in `teach/` later). This touches no existing file. Adding Rudy to a group would mean editing `rudy.tscn`, which is out of scope.

**What it uses from Rudy:**
- reads: `global_position`, `velocity.y` (the stomp test, as `goblin.gd:104-105` does) and `mode`;
- calls: `take_hit(global_position)` and `bounce()`.
It never writes to Rudy, Main, the level or another scorpion.

**What it exposes for the debug view:** read-only getters `state`, `facing`, `sensed_distance`, `give_up_ticks_left`, `probe_from`, `probe_to` and `probe_hit`. They come from the scorpion's own last tick, so the view never makes a query of its own.

## 2.3 The touch-point changes (step 2)

**Main** (`main.gd`):
- Add `static var level_path := ""`, following `title_shown` (`:49`). "" means the scene file's `Level1`.
- In `_ready()`, if `level_path` is set, free `$Level1`, instantiate that path, `add_child` it and `move_child(..., 0)` so it draws and ticks where Level 1 did.
- `_waystone`, `_portal` and `_pickup` stop being `@onready` `$Level1/...` paths (`:62-64`) and are read from `_level` in `_ready()`.
- With `level_path == ""` this does exactly what it does today. `main.tscn` is unchanged, so `checks.gd:59` still finds `Level1`.

**go_on** (settling CLAUDE.md "Unconfirmed"): read only in Main's `_process`, in an `elif` after the existing restart line (`:100-102`):

```gdscript
elif _end_card_shown and level_path == "" and Input.is_action_just_pressed(&"go_on"):
    _end_card_shown = false
    level_path = "res://content/dunes/dunes.tscn"
    _restart()
```

Why it can't fire in play:
- `_end_card_shown` is true only after COMPLETE and the card's fade (`:197`). It is false on the title, in play and while dying.
- `level_path == ""` means only Level 1's card offers it, never the stretch's.
- `is_action_just_pressed` needs a fresh press on the card. D held from play into the card doesn't count, and Rudy is CELEBRATING there anyway, so move_right does nothing.

**Arriving in the stretch.** `_restart()` reloads `main.tscn` (or emits `restart_requested` in a test harness). The static `level_path` survives the reload, so the stretch loads in play (`title_shown` is already true) with a fresh Rudy: 3 hearts, no gear. Enter on the stretch's card reloads with the same `level_path`, so it plays the stretch again (R14). If D is still held when the stretch loads, Rudy starts running. That is harmless; scorpion A is 1,000 px away.

**End card:**
- `hud.tscn` gains `EndCard/Lines/GoOn`, "Press → to go on to the dunes", hidden by default.
- `show_end_card(duration, offer_go_on := false)` shows it. Main passes `level_path == ""`.
- The title, the hint and Enter are untouched.

**Input map:** append `toggle_ai_debug` (F3, physical keycode 4194334) and `go_on` (D 68 and → 4194321) in the existing format. Nothing else in `project.godot` changes.

**Sword** (step 5, its own step): after `rudy.gd:253-254`, add

```gdscript
elif contact.collider is Scorpion:
    (contact.collider as Scorpion).defeat(&"slash")
```

The goblin branch is untouched. This is the only edit to `rudy.gd`.

## 2.4 The debug view and its action

**`AiDebug`** is a Node2D child of each scorpion running `scorpion_debug.gd`:
- `z_index` 100, `visible = false` at start, `process_mode = ALWAYS` so F3 works while paused.
- In `_unhandled_input`, `event.is_action_pressed(&"toggle_ai_debug")` flips its own `visible`. This copies the HUD's F1 pattern (`hud.gd:118-120`). Every view starts off, so they stay in step.
- While visible, `_process` calls `queue_redraw()`, and `_draw()` shows:
  - the state name (`draw_string` with `ThemeDB.fallback_font`);
  - circles at 250 and 450 px (`draw_arc`);
  - in CHASING, a line to Rudy and the give-up countdown, `out 0.42 / 1.17 s`;
  - the probe segment, green on a hit and red on a miss.
- It only reads the getters in 2.2. The scorpion never reads anything from `AiDebug` (F9).

## 2.5 One headless test per rule

**Setup**
- Files: `game/tests/test_scorpion_rNN_<name>.tscn`, each with a thin `.gd` that extends a shared `game/tests/scorpion_rule_test.gd`, at `--fixed-fps 60`. The brief's example name `test_scorpion_rules.tscn` becomes these 14 scenes plus one view-on run (R12).
- The base:
  - sets `Main.level_path` to the dunes and `Main.title_shown`;
  - adds Main under root as `current_scene` if probe 1 holds (otherwise as a child, the way `checks.gd:135-144` does);
  - drives Rudy only with `Input.parse_input_event` on D, A, Space, J, Esc and Enter (and → and F3 for R13 and R12);
  - runs its own `_physics_process` after Main's, with `PROCESS_MODE_ALWAYS` so it keeps counting during a pause;
  - prints every placement of Rudy as `FIXTURE: …`.
- Tests read `state`, positions, `facing`, hearts, gear and `Sfx` counts. R1 also reads `Ripple.visible`/`Body.visible`, and R12 reads `AiDebug.visible`; both extras are named here. They never call `_decide()` and never set `state`.
- Expected give-up ticks are computed in the test from the seed with the documented formula (k-th draw = k-th entry to CHASING).
- Output: one line per assertion, `PASS R7.2 <what> (<measured: ticks, px>)` or `FAIL R7.2 <what> (<measured>) — <hint>`. Then `N PASS, M FAIL`, and exit 1 if M > 0.

**Tick convention.** "t0" is the first tick the test observes the triggering condition. Exact ticks below follow from 2.1's tick order. That is stricter than R2's "same tick or the next", and each log prints the measured tick.

| Rule | Test scene | Assertions (each tied to that rule) |
|---|---|---|
| R1 | `r01_buried` | FIXTURE: title up over the stretch, Rudy placed on A's spot. For 120 ticks: A stays BURIED, hearts 3, `hurt` 0, `stomp` 0, Ripple visible, Body hidden. Space and J on the title do nothing to it. After Enter: EMERGING on the first tick the test sees `mode == PLAY` (R2 applies at once). **Not reachable in play:** a stomp or cut on a BURIED scorpion, because getting near wakes it. The test says so; R3 and R8 cover being untouchable while visible |
| R2 | `r02_wake` | Rudy walks right from the start. t0 = first tick within 250 px of A. A is BURIED on every tick up to t0 and EMERGING on t0 + 1. B, C and D stay BURIED |
| R3 | `r03_emerge` | Rudy walks in and stops on A's spot. EMERGING on exactly 24 ticks, then CHASING on tick 24. During those 24 ticks, with Rudy overlapping it (overlap ticks printed): hearts unchanged, `hurt` 0, `stomp` 0. A fall onto it while EMERGING (FIXTURE: placed 260 px above): no bounce, no stomp sound |
| R4 | `r04_chase` | While CHASING with Rudy 300 px away and still, every tick's \|Δx\| = 4.333 ± 1 px toward him, and `facing` = the sign of Rudy's dx. Rudy running away at 560 px/s: the distance grows every tick. Touch without gear: hearts −1 and `hurt` +1. With gear (B, after the pickup): gear lost, hearts unchanged. Stomp: DEFEATED, `stomp` 1, Rudy's `velocity.y` < 0 the next tick, hearts unchanged. **Step 5 adds:** a J cut on a chasing B gives DEFEATED with `slash` 1, `stomp` 0, `hurt` 0 |
| R5 | `r05_ledge` (S2) | FIXTURE: Rudy placed at 3650. He holds D, wakes D and jumps the gap. On every tick the scorpion's front x ≤ 4100 and y = 840. Once stopped: front ≥ 4090, `facing` toward Rudy, and x unchanged for 60 ticks |
| R6 | `r06_hysteresis` | Chasing D stopped at the edge, Rudy parked across the gap at 250–450 px (distance printed each 0.5 s): 0 state changes in 120 ticks. The same 350 px for a BURIED scorpion (FIXTURE: Rudy placed 350 px from A): BURIED for 120 ticks (learner challenge 2) |
| R7 | `r07_give_up` | (a) Rudy wakes A, then runs left to the left bound. t0 = first tick beyond 450 px. BURROWING exactly on t0 + N₁ (N₁ from seed A, printed) and CHASING before it. (b) After a reset: out for 30 ticks, back within 450, out again from t0′. Not BURROWING during the first stretch, and BURROWING on exactly t0′ + N₁, so the timer was reset (F7). (c) S3: B and C, each from its own t0, burrow at N_B and N_C with N_B ≠ N_C. The seeds are chosen so the draws differ by at least 2 ticks. **Three fresh processes:** this scene is run three times, and the three `R7 burrow tick` lines must match |
| R8 | `r08_burrow` | After R7's (a): BURROWING for exactly 24 ticks, then BURIED, with x unchanged on every tick. FIXTURE: Rudy placed on it during BURROWING: no hit, no stomp sound, no bounce. Then, BURIED with Rudy within 250 px: EMERGING on the next tick (R2 again). **Step 5 adds:** a cut during BURROWING does nothing |
| R9 | `r09_defeated` | Stomp A: Squash shows for 24 ticks, then `visible` false. A second fall onto the spot (FIXTURE): `stomp` stays 1, no bounce, no hit. **Step 5 adds:** a cut after the defeat changes nothing |
| R10 | `r10_reset` | Wake A and let it chase to x ≠ 1300. Rudy, without gear, takes three touches and is defeated. After the respawn, all four scorpions are at their start x, BURIED and visible. Rerunning R7's (a) gives the same tick N₁ (F8) |
| R11 | `r11_pause` | Esc at EMERGING tick 10, held 60 ticks: state, x and y identical on every tick. After Esc again, CHASING after exactly 14 more ticks. Esc during CHASING: x frozen for 60 ticks |
| R12 | `r12_debug` | All views hidden on load. One F3 press shows all four, a second hides them. In one process, run R2/R3/R4's sequence and R5's sequence twice from a fresh Main, once with the view on and once off. The traces (tick, state, x to 0.001 px) must be identical (F9). The other rule tests run with the view off |
| R13 | `r13_go_on` | **Written in step 2.** On Level 1's card, the go_on line shows. Enter: one reload, Level 1, title not shown. D held for 60 ticks and tapped 5 times during play, and D tapped on the title: same Main instance, still Level 1 (F10). From Level 1's card, → (and, in a second run, D): the stretch loads in PLAYING with 3 hearts and no gear. On the stretch's card, the go_on line is hidden and → does nothing. **Step 4 adds:** four scorpions, all BURIED |
| R14 | `r14_flow` | **Written in step 2.** Rudy falls into the gap before lighting the waystone and is back at the start. He lights the waystone (Rudy's route via FIXTURE placement at 2200, printed), falls into the gap, and is back at the waystone. He reaches the circle: end card. Enter: the stretch again, from its start. **Step 4 adds:** a defeat by a scorpion before the waystone, then back at the start with every scorpion where it started |

**Human checks only:**
- whether the ripple and the emerge read as a tell in time (R1, R3; GDD P2);
- whether a chase is fair and escapable (R4);
- whether the drawn state, circles, countdown and probe match what the scorpion visibly does (R12);
- whether the go_on line reads and → feels right on the card;
- whether every boundary holds in a real played session.

## 2.6 The cost script (step 7)

- `game/tests/cost_scorpions.gd` is a `--script` `SceneTree` that loads scenes at runtime, as `cost_effects.gd:71-97` does. It works with `game/tests/cost_scorpions_arena.tscn`:
  - a middle block at x 1000–1400 with Rudy (mode PLAY, idle) at 1200;
  - pits at 900–1000 and 1400–1500, and outer blocks on either side;
  - 8 scorpions, 4 on each side, with `start_state = CHASING` set in the scene file and the debug view off. They chase to the pit edges and stay CHASING within 450 px, so each one runs its ray probe and touch query every tick (the worst case).
- **Cases, in each process:** empty `Node2D`; arena without its scorpions (removed before it enters the tree); arena with 8. Each case gets 60 warm-up frames, then 300 timed frames.
- **Output:** per-case mean and spread in ms/frame; (8 − 0)/8 as ms per scorpion; and "CHASING on all 2400 scorpion-frames: yes or no".
- **Prints** `PASS budget: 0.0xx ms per scorpion ≤ 0.05`, or `FAIL …` with exit 1. It also exits 1 if any scorpion left CHASING (the measurement doesn't count then), and keeps A6's "within 5 % of the empty scene" warning.
- **Three fresh processes:** `for i in 1 2 3; do scripts/run-test.sh cost_scorpions.gd 60 300; grep -E "per scorpion|CHASING on" logs/game_cost_scorpions_60fps.log; done`. The wrapper overwrites the log each run, so I'll show all three runs' lines.

## 2.7 Steps, one approval each

Every step reruns all 14 baseline runs, plus the pins and the rule tests that exist by then.

| Step | What it does | Prints when it passes | Prints when it fails |
|---|---|---|---|
| **0** Baseline + API probe | No game edits. Only `game/tests/probe_scorpion_api.tscn` and a note in `evidence/step-0-probe/`. Probes, all on 4.7.2: (1) a node added under root can be set as `current_scene`, and `reload_current_scene()` keeps a sibling test node; (2) what assigning to a getter-only property does (if it silently stores, I'll add a setter that pushes an error and ignores the write); (3) whether `intersect_shape` with areas returns an `Area2D` whose `monitorable` is false (the plan doesn't rely on it); (4) `PhysicsRayQueryParameters2D.create` + `intersect_ray` hits 0.5 px inside a block's edge and misses 0.5 px outside; (5) `draw_string`, `draw_arc` and `ThemeDB.fallback_font` exist in ClassDB; (6) a `parse_input_event` key press is seen by `is_action_just_pressed` in the next `_process` | The 14 counts exactly as in CLAUDE.md, 0 FAIL. One `FACT n: …` line per probe | Any count off, or a SCRIPT ERROR. A probe printing an unexpected fact changes the plan; I report it before step 1 |
| **1** Pins | `game/tests/test_input_map_pin.gd`: P1 the 9 actions with their exact keys; P2 exactly those 9 non-`ui_` actions; P3 F3 unbound; P4 D and → only on move_right. `game/tests/test_level_flow_pin.tscn` (FIXTURE: Rudy placed left of the portal, walks on): L1 the card's lines are exactly "Level complete" and "Press Enter to play again"; L2 D and → on the card do nothing (same instance, card still up); L3 Enter reloads Level 1 in play with 3 hearts, no gear, no title; L4 D during play changes no level; L5 D on the title changes no level | All P and L PASS on the unchanged game | Any FAIL: the pin is wrong, so fix the pin before step 2 |
| **2** The touch points | Input map +2 actions, Main's `level_path` and go_on, the end card's line, `dunes.tscn` (Enemies empty), R13 and R14 tests | Baseline 14 at their counts (checks 141 shows Level 1 is untouched, F6). R13 and R14 PASS. **Exactly** these pin FAILs: P2, P3, P4, L1, L2, each saying what changed; every other pin passes | A baseline count changes, R13 or R14 fails, or a FAIL appears that isn't on that list |
| **3** Re-pin | Only the pins' expected values: P2 is 11 actions; P3 F3 only on `toggle_ai_debug`; P4 D and → only on `move_right` and `go_on`; L1 three lines; L2 D and → on Level 1's card load the stretch | All pins PASS | Any FAIL |
| **4a** The machine, part 1 | `scorpion.gd`/`.tscn` with every state. In CHASING it doesn't give up yet. A–D placed. R1, R2, R3, R4 (without the cut), R5, R9 (stomp), R11, and the step-4 parts of R13 and R14 | All PASS. Baseline unchanged | The FAIL line with the measured tick or px |
| **4b** The machine, part 2 | Give-up, burrow and reset. R6, R7 (three fresh processes), R8, R10 | All PASS. Three matching `R7 burrow tick` lines | A FAIL, or the three ticks differ |
| **5** The sword | `rudy.gd`: the one `elif` after `:253-254`. The cut assertions in R4, R8 and R9 | Those PASS. pin 20, states 99, edges 108/66, checks 141, sparks 14 unchanged | Any baseline count changes |
| **6** The debug view | `scorpion_debug.gd`, the `AiDebug` node, the R12 test. Every rule test rerun | R12 PASS with identical traces. All rules still PASS | Trace mismatch (F9), or any rule FAIL |
| **7** Cost | `cost_scorpions.gd` and the arena, three processes | `PASS budget` three times, CHASING on all frames | `FAIL budget` (a finding; I report it and don't tune it away), or a run that didn't count |

`teach/` comes after step 7, as you asked.

## 2.8 Still needs a human at a screen, after each step

- **2:** play Level 1 to the card. Check the line reads, → and D go on, Enter replays, and D in play does nothing to the level.
- **4a/4b:** whether the ripple and emerge read as a tell, whether the chase is fair and escapable, and how the greybox looks in the stretch.
- **5:** whether the cut on a scorpion feels like the goblin's.
- **6:** whether the drawn view matches the scorpion's behaviour, and whether F3 works while paused.
- **7:** the numbers are wall-clock on your M3. Whether they're representative with other apps running is your call.

**Four things I'm unsure of and will check, not guess:**
- whether `current_scene` can be assigned to a node a test adds (probe 1);
- what a getter-only property does when assigned (probe 2);
- whether `monitorable = false` hides an area from `intersect_shape` (probe 3; the plan doesn't depend on it);
- the exact `draw_string` signature on 4.7.2 (probe 5).
