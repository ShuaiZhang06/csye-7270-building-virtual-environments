<!-- The prose below is mine. On 2026-12-11, at my request, Claude Code added the Markdown formatting (headings, paragraph breaks, code blocks, the table, inline code, the bold "Objective." labels) and chose the targets of the five links; it changed no words. The notes that begin "Note added by Claude Code" are Claude Code's, also added at my request on 2026-12-11. -->

# Build a Sand Scorpion AI in Godot

In Walker Rudy, a ripple in the sand marks a buried scorpion. When Rudy gets close, the scorpion emerges, chases him, and eventually burrows again. In this tutorial, you’ll build that behavior in a small Godot project with a stand-in for Rudy.

This tutorial is for CSYE 7270 classmates who have completed the first seven assignments and are writing NPC AI for the first time. It assumes you can read basic GDScript and have worked with scenes, collision layers, and `_physics_process()`.

## Set up a fresh clone

These commands use macOS Terminal.

> [!NOTE]
> *Note added by Claude Code.* These steps have been tried only on macOS (15.1, on an Apple M3). On Windows or Linux, the test script still needs Bash and GNU `timeout`; that route has not been tried.

1. Install Git if `git --version` prompts you to install the command-line tools. [Git installation guide](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
2. Download the Standard macOS build of Godot 4.7.2 stable, unzip it, and move `Godot.app` into `/Applications`. [Godot 4.7.2 downloads](https://godotengine.org/download/archive/4.7.2-stable/)
3. The test script uses Bash and GNU `timeout`. If `command -v timeout` returns nothing, install Homebrew if needed, follow its instructions to add it to your shell, then run `brew install coreutils`. Open a new Terminal window if your shell still can’t find `timeout`. [Homebrew Coreutils](https://formulae.brew.sh/formula/coreutils)

Run these commands from the folder where you want the checkout.

```bash
git --version
command -v bash
command -v timeout

export GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
"$GODOT" --version

git clone --depth 1 --filter=blob:none --sparse \
  --branch shuai-z/assignment-9 \
  https://github.com/ShuaiZhang06/csye-7270-building-virtual-environments.git \
  csye7270-a9

cd csye7270-a9
git sparse-checkout set \
  fall-2026/shuai-z/assignment-9/teach \
  fall-2026/shuai-z/assignment-9/scripts

cd fall-2026/shuai-z/assignment-9
"$GODOT" --headless --path teach/starter --import
```

The Godot version should start with `4.7.2.stable`. If you installed Godot somewhere else, set `GODOT` to the binary inside your app bundle. Set it again if you open a new terminal. Run the rest of the tutorial’s commands from the `assignment-9` directory. [Godot command-line guide](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html)

To open the starter in the editor, run the following command. Press F5 to run the main scene, then Enter to begin. Use A/D or ←/→ to move, Space to jump, and F3 to toggle the AI debug view. Stop the running scene before editing.

```bash
"$GODOT" --editor --path teach/starter
```

> [!NOTE]
> *Note added by Claude Code.* On macOS the editor's shortcuts differ: ⌘B runs the main scene (F5 is the key on Windows and Linux), ⌘R runs the scene that is open, and ⌘. stops it (Godot 4.7.2, `editor/run/editor_run_bar.cpp`). On a Mac keyboard F3 may open Mission Control instead: press fn+F3, or turn on "Use F1, F2, etc. keys as standard function keys" in System Settings → Keyboard → Keyboard Shortcuts → Function Keys.

## How the scorpion decides

A finite state machine gives the scorpion one active state at a time. Each state has its own rules for when to switch and what to do. At 350 px, a buried scorpion stays buried, while one that is already chasing keeps going. Rudy’s distance is the same in both cases. The scorpion’s current state determines what that distance means.

```mermaid
stateDiagram-v2
    [*] --> BURIED
    BURIED --> EMERGING: Rudy is in play and at most 250 px away
    EMERGING --> CHASING: 24 physics ticks have elapsed
    CHASING --> BURROWING: Rudy stays beyond 450 px for the give-up time
    BURROWING --> BURIED: 24 physics ticks have elapsed
```

On each physics tick, Rudy updates first. The scorpion then increments its state timer and runs sense → decide → act.

- `_sense()` reads Rudy’s play mode and the distance between their feet.
- `_decide()` checks the current state’s transition rules. Calling `_enter()` switches state and resets `_ticks_in_state` to zero.
- `_act(delta)` uses the state selected for this tick. A transition into EMERGING, for example, starts the emerge animation on that same tick.

The starter already has this loop, the scenes, and the F3 overlay. Edit `teach/starter/scorpion/scorpion.gd` at the `TODO (E1)`, `TODO (E2)`, and `TODO (E3)` markers. For each exercise, run its check before editing, fill in the relevant TODOs, save, and run the same check again. E2 and E3 start their scorpions in CHASING, so you can also run those checks independently.

> [!NOTE]
> *Note added by Claude Code.* A worked solution is in `teach/solution/`: the same project with every TODO filled in, on which all three checks pass. Import it once before you open it or run its checks:
>
> ```bash
> "$GODOT" --headless --path teach/solution --import
> ```

> [!NOTE]
> *Note added by Claude Code, after the fresh-clone walkthrough.* Every run of a check writes the same file again (`logs/starter_test_e1_emerge_60fps.log` for E1 on the starter), so the run after your edit replaces the failing log from before it, and the repository tracks those three starter logs. To keep the failure, copy its log after the first run and before you edit:
>
> ```bash
> mkdir -p logs/before
> cp logs/starter_test_e1_emerge_60fps.log logs/before/
> ```
>
> Likewise for E2 and E3. The committed log also stays in Git: `git show HEAD:./logs/starter_test_e1_emerge_60fps.log`.

## E1 — Wake and emerge

**Objective.** Use Rudy’s play mode, distance, and the physics tick to move the scorpion from BURIED through EMERGING into CHASING.

In `_decide()`, fill in the BURIED and EMERGING cases.

1. Wake the scorpion on the first tick when both `_rudy_in_play` is true and `sensed_distance` is at most `SENSE_RADIUS` (250 px). Use `_enter()` to switch to EMERGING.
2. In EMERGING, use `_ticks_in_state` and `EMERGE_TICKS` to decide when to enter CHASING. The tick that enters EMERGING has a timer value of 0. The F3 overlay displays that as 1/24.

| Physics tick | State after `_decide()` | F3 state label |
|---|---|---|
| t, the wake tick | EMERGING | EMERGING 1/24 |
| t + 23 | EMERGING | EMERGING 24/24 |
| t + 24 | CHASING | CHASING |

**Predict before running the check.** If the scorpion enters `EMERGING` on tick 96 and you write `_ticks_in_state > EMERGE_TICKS` instead of `_ticks_in_state >= EMERGE_TICKS`, on which tick will it first enter `CHASING`?

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60
```

The check places Rudy close to the scorpion while the title is showing, then starts play and walks him into range. On the untouched starter, E1.1 passes and E1.2 and E1.3 fail because the scorpion stays buried. After your edit, all three should pass. The fixture enters EMERGING on tick 96 and CHASING on tick 120. If the transition is one tick early, trace the timer from the tick `_enter()` sets it to zero.

## E2 — Chase and give up

**Objective.** Use separate wake and lose radii, and count consecutive ticks outside the lose radius.

The two radii create hysteresis. At distances above 250 px and up to 450 px, an already-chasing scorpion stays in pursuit. A small movement around the wake boundary therefore won’t interrupt the chase.

In the CHASING case of `_decide()`, update `out_ticks` from the distance sensed on this tick.

- If Rudy is farther than `LOSE_RADIUS` (450 px), add one tick. At 450 px or closer, reset the count to zero.
- After updating the count, enter BURROWING on the tick it reaches `give_up_ticks`. `_enter()` already draws that threshold once per chase using the scorpion’s seeded generator. The duration varies from 1.0 to 1.5 seconds. The check’s seed gives 88 ticks.
- The starter already handles the transition from BURROWING back to BURIED.

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh test_e2_give_up.tscn 60
```

On the untouched starter, E2.1 and E2.2 pass and E2.3 fails because the scorpion keeps chasing. After your edit, all three should pass. If E2.2 reports an early burrow, trace the sequence out → back in → out again. At the first tick back within 450 px, the count should be zero. You can watch it in `scenes/e2_give_up.tscn` with F3.

> [!NOTE]
> *Note added by Claude Code.* To open that scene from Terminal, as for the gap scene in E3:
>
> ```bash
> "$GODOT" --path teach/starter res://scenes/e2_give_up.tscn
> ```
>
> With F3 on, the overlay's `out` line shows the time counted beyond 450 px and the give-up time, both in seconds.

## E3 — Stop before the gap

**Objective.** Keep moving toward Rudy on flat ground and stop at a gap by probing the ground under the scorpion’s proposed next position.

The scorpion is an `Area2D`, and `_chase(delta)` moves it directly along x. Before applying the existing signed step, ask whether there is ground under the front of the body after that step.

```mermaid
flowchart TD
    A["Update facing and compute the signed step"] --> B{"Is the step zero?"}
    B -->|Yes| C["Stay at the current x"]
    B -->|No| D["Find the x of the front after the proposed step"]
    D --> E{"Does the downward ray hit World?"}
    E -->|Yes| F["Apply the horizontal step"]
    E -->|No| G["Wait at the current x, facing Rudy"]
```

1. In `_chase()`, start with the current global x, add `step`, then add `HALF_WIDTH` (36 px) in the direction of the step. Use that x for `_ground_ahead()`. Apply the move only when the probe hits.
2. In `_ground_ahead(x)`, use the supplied `probe_from` and `probe_to`. They span 10 px above and 10 px below the feet. Create a `PhysicsRayQueryParameters2D` with `WORLD_LAYER` as its collision mask, then call `get_world_2d().direct_space_state.intersect_ray()`. An empty result means the ray missed. Set `probe_hit` from the result and keep `probe_fresh` true when you cast the ray. [Godot 4.7 ray-casting guide](https://docs.godotengine.org/en/4.7/tutorials/physics/ray-casting.html)

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh test_e3_ledge.tscn 60
```

On the untouched starter, E3.1 passes because the scorpion moves on flat ground. E3.2 and E3.3 fail because it moves past the edge. After your edit, all three should pass. In the gap scene, the front should stay on or before the edge at x = 1000 and stop within 10 px of it. The scorpion should stay at ground height, in CHASING, and facing Rudy across the gap.

To see where the ray lands, run the gap scene, turn on F3, then hold D and jump across with Space. The ray shows green over ground and red when the proposed step reaches the gap. If the check reports that the body crossed the edge, inspect the ray’s x position and the order of the probe and the move.

```bash
"$GODOT" --path teach/starter res://scenes/e3_gap.tscn
```

Rerun the checks in E1, E2, and E3 before moving on. Each should end with `RESULT PASS: 3 checks, 0 failed`. The wrapper saves its output under `logs/`. On a failed assertion, read the first FAIL and the `HINT:` beneath it. If you see `SCRIPT ERROR` or `Parse Error`, fix the reported line and rerun the check.

## Challenge — Give each scorpion a territory

Two scorpions that chase at the same speed can end up drawn on top of each other. Give each one a territory extending 300 px to either side of its spawn x. It should wait at its own boundary, still facing Rudy, while the normal give-up timer continues to apply.

Duplicate `scenes/e3_flat.tscn` for the challenge. Place two scorpions at x = 700 and x = 1000, both starting in CHASING, and put Rudy at x = 1420 on the same ground line. Keep Rudy still. Predict where both scorpions will stop, then check their positions in the running scene.

> [!NOTE]
> *Note added by Claude Code.* With Rudy at x = 1420, the scorpion at x = 700 starts 720 px from him, so its give-up timer counts for its first 63 ticks, until it is within 450 px. A copy of the scorpion in `e3_flat.tscn` keeps its seed, 1000, whose first give-up time is 65 ticks, so it arrives with 2 ticks to spare. With seed 150, 200 or 850 (63 or 62 ticks) it burrows before x = 1000 (at x = 964–969 in my runs). With Rudy at x = 1320 the timer counts for only 40 ticks, below the shortest give-up time of 60, so any seed works, and the two scorpions still stop at x = 1000 and x = 1300.

Their origins should stop at x = 1000 and x = 1300. Neither should cross its boundary, including when a full step would overshoot it. Once you have it working on flat ground, try a gap inside the territory and check that the ground probe can still stop the scorpion first. Enable the territory rule in your challenge scene and rerun E1–E3 to check the original scenarios.

> [!NOTE]
> *Note added by Claude Code.* One way to enable the territory rule only in the challenge: an exported setting on the scorpion, off by default so that the E1–E3 scenes behave as before, and on in your challenge scene.
