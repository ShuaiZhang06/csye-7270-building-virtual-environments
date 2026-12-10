# step-3-repin — the re-pinned pins, and why they still mean something

Step 2b changed what the two step-1 pins assert about, on purpose: two input actions were added and Level 1's end card gained a line that goes on to the desert stretch. Step 3 updates exactly the five checks that 2b made fail (P2, P3, P4, L1, L2) and nothing else (`sessions/plan-2-review.md`, steps 2b and 3; the assignment: "keep the change and the re-pin apart").

**How it was made:** Claude Code (Claude Opus 5.5) edited the two pins and ran these checks on 2026-12-10, in our conversation, during step 3. Godot 4.7.2, macOS, Apple M3, at `28495071` plus the re-pin (`repin.diff`).

## What changed (`repin.diff`)

`game/tests/test_input_map_pin.gd`:
- **P1** is unchanged: the nine earlier actions keep their keys.
- **P2** now expects exactly the nine earlier actions plus `toggle_ai_debug` (F3) and `go_on` (D, →), each with its keys.
- **P3** now expects F3 on `toggle_ai_debug` and nothing else.
- **P4** now expects D and → on `move_right` and `go_on` and nothing else.

`game/tests/test_level_flow_pin.gd`:
- **L1** now expects Level 1's card to show exactly three lines, the third "Press → to go on to the dunes".
- **L2** now asserts that a fresh press of D on Level 1's card goes on to the desert stretch, in play. It moved after L3: D now leaves Level 1, so L3 (Enter replays Level 1) has to run first, and L2 reaches a second card in the replayed Level 1 (a `FIXTURE:` placement 300 px before the circle, as L1's).
- **L3, L4, L5** keep their assertions.

## Two runs

**1. On the game after 2b** (`logs/game_test_input_map_pin_60fps.log`, `logs/game_test_level_flow_pin_60fps.log`): P1-P4 PASS, 4 checks; L5, L4, L1, L3, L2 PASS, 5 checks, 492 frames. Both exit 0.

**2. On the game before 2b**, the tree at `e007b36e` (step 2a) with the two re-pinned pins copied in. This shows the re-pinned checks still fail when the 2b behaviour is missing, so they test something.

```bash
git archive e007b36e fall-2026/shuai-z/assignment-9/game | tar -x -C <scratch> --strip-components 4
cp game/tests/test_input_map_pin.gd game/tests/test_level_flow_pin.gd game/tests/test_level_flow_pin.tscn <scratch>/tests/
godot --headless --path <scratch> --import
godot --headless --fixed-fps 60 --path <scratch> --script res://tests/test_input_map_pin.gd > evidence/step-3-repin/logs/pre2b_test_input_map_pin_60fps.log 2>&1
godot --headless --fixed-fps 60 --path <scratch> res://tests/test_level_flow_pin.tscn > evidence/step-3-repin/logs/pre2b_test_level_flow_pin_60fps.log 2>&1
```

Both exit 1.

| Pin | After 2b | Before 2b (`logs/pre2b_*`) |
|---|---|---|
| `test_input_map_pin.gd` | P1-P4 PASS | P1 PASS; **P2** FAIL (9 actions; toggle_ai_debug and go_on missing); **P3** FAIL (on F3: none); **P4** FAIL (on D and Right: move_right only) |
| `test_level_flow_pin.tscn` | all 5 PASS | L5, L4, L3 PASS; **L1** FAIL (two lines, no go-on line); **L2** FAIL (same Main after 30 frames: D did nothing on the card) |

The re-pinned checks fail on exactly the five that 2b changed, and the four that 2b should not touch (P1, L3, L4, L5) pass on both games.
