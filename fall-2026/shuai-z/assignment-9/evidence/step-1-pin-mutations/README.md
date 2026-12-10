# step-1-pin-mutations — the two pins fail for the right reason

A pin that passes on the unchanged game has only shown half of its job. This folder shows the other half: on a copy of `game/` changed the way step 2b will change it, each pin fails on exactly the checks the plan expects, with its own message (`sessions/plan-2-review.md`, steps 1 and 2b).

**How it was made:** Claude Code (Claude Opus 5.5) wrote the pins and this mutation and ran them on 2026-12-10, in our conversation, during step 1. Godot 4.7.2, macOS, Apple M3, at `8201ad96` plus the two pins.

## The mutation (`mutation.diff`)

A scratch copy of `game/` with three changes, close to what step 2b plans:
- `project.godot`: `go_on` on D and the right arrow, and `toggle_ai_debug` on F3;
- `ui/hud.tscn`: the end card's hint reads "Press Enter to play again, or → to go on";
- `app/main.gd:100`: on the end card, `go_on` restarts as Enter does.

It is not the real step 2b. That step adds a separate line and loads the desert stretch.

## Commands, from `assignment-9/`

```bash
cp -R game <scratch>   # then apply mutation.diff to <scratch>
godot --headless --fixed-fps 60 --path <scratch> --script res://tests/test_input_map_pin.gd > evidence/step-1-pin-mutations/logs/mutated_test_input_map_pin_60fps.log 2>&1
godot --headless --fixed-fps 60 --path <scratch> res://tests/test_level_flow_pin.tscn > evidence/step-1-pin-mutations/logs/mutated_test_level_flow_pin_60fps.log 2>&1
```

Both exit 1.

## Result

| Pin | Unchanged game (`logs/game_test_*_pin_60fps.log`) | Mutated copy (`logs/mutated_*`) |
|---|---|---|
| `test_input_map_pin.gd` | P1-P4 PASS, exit 0 | P1 PASS; **P2** FAIL (11 actions, not pinned: go_on, toggle_ai_debug); **P3** FAIL (on F3: toggle_ai_debug); **P4** FAIL (on D and Right: move_right, go_on); exit 1 |
| `test_level_flow_pin.tscn` | L5, L4, L1, L2, L3 PASS, exit 0 | L5 and L4 PASS; **L1** FAIL (the hint's text changed); **L2** FAIL (the scene was replaced); L3 not reached, since the scene is gone; exit 1 |

These are the five FAILs the plan expects in step 2b: P2, P3, P4, L1 and L2. P1, L3, L4 and L5 hold.
