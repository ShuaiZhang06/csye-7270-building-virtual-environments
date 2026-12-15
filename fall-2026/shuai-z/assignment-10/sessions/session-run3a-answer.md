# Run 3a stopped at the probe: fact 2 holds only for full key events

I stopped before changing Main or the HUD. The probe shows that the game's earlier tests can't operate the menus, so the failing set after 3a would no longer match R2.3. Nothing else was edited, and nothing is committed.

## What the probe found

The probe is `game/tests/probe_menu_input.{gd,tscn}`. I ran it with `HOME=…/scratch-home ./scripts/run-test.sh probe_menu_input.tscn 60`; it exits 1, `RESULT FAIL: 8 checks, 1 failed`, with no error lines.

```
P0 ui_accept: Enter (keycode 4194309, physical 0), Kp Enter (keycode 4194310, physical 0), Space (keycode 32, physical 0)
P0 ui_up: Up (keycode 4194320, physical 0), …   ui_down / ui_left / ui_right / ui_cancel likewise: keycode only
PASS  P1 F4: a focused Button receives neither ui_accept nor restart sent with Input.action_press  (presses 0 -> 0, focus Plain/A)
FAIL  P2 (physical_keycode only) …  (presses 0 -> 0 after Enter, 0 after Space; focus Plain/A after Down, Plain/A after Up)
PASS  P2 (keycode and physical_keycode) …  (presses 0 -> 1 after Enter, 2 after Space; focus Plain/B after Down, Plain/A after Up)
PASS  P3 … acts on the release of ui_accept  (action_mode 1; presses while held 0; press seen 1 frame(s) after the release was sent)
PASS  P5 … ("accessibility_name" in Button: true; read back New journey)
PASS  P6 … Right and Left leave the focus where it is  (focus after Right Plain/B, after Left Plain/B)
PASS  P7 hiding a focused Button's container leaves nothing focused
PASS  P4 paused: pausable presses 0; ALWAYS: focus Always/Q, presses 1; WHEN_PAUSED: focus WhenPaused/W, presses 1
```

- **Facts 1, 3, 4 and 5 hold**, as R2.1 says.
- **Fact 2 holds only for events that carry a `keycode`.** Godot's built-in `ui_*` actions match on `keycode` (P0). This project's own actions match on `physical_keycode`, and every earlier test builds its events with `physical_keycode` only: `scorpion_rule_test.gd:159-163` and `test_level_flow_pin.gd:182-186`. Events built that way never reach the menus: no press, no focus move.
- **A real keyboard is not affected.** Its events carry both codes, so players would see the menus work.
- **P3, P4 and P6 use full events.** In the first probe run they used physical-only events and failed vacuously: no key ever matched, so P3 and P4 failed and P6 passed for the wrong reason. I changed only those three to send full events; P2 keeps both forms on purpose.

## What this changes in the failing set after 3a (inferred from the code)

R2.3 assumed the earlier tests' Enter and Space would reach the menu. They won't, so:

| Test | R2.3 expects | What 3a would actually give |
|---|---|---|
| `test_level_flow_pin` | all 5 pass | L5 passes. Enter on the title (`:68`) starts nothing, so the setup stops at `:70`, and L4, L1, L3 and L2 don't run |
| R13 | all 9 pass | R13.1 passes. It stops at `:38`, so R13.2–R13.9 don't run |
| `test_save_game_title` | all 5 pass | TT1 passes. It stops at `:30`, so TT2–TT5 don't run |
| R1 | R1.1–R1.3 fail | Space at `:29` no longer starts play, so **R1.1 and R1.2 pass**. Enter at `:54` doesn't start play either, so **R1.3 fails** |
| `checks.tscn`, `invulnerable_tint_checks`, `test_run_dust_state` | the rows in R2.3 | unchanged: they use `Input.action_press`, as R2.3 says |

That is one row that passes instead of failing, plus about 15 assertions in three tests that don't run, none of which R2.3 lists. Under your rule I stop here.

## Your options

1. **Keep the design; full key events in tests (my recommendation).** The new tests send events with both `keycode` and `physical_keycode`, as a real keyboard does. A Revision 3 adds the rows above. Their kind is "new input": Run 4 makes the two key helpers set `keycode` as well, and that one change brings L1–L5, R13 and TT2–TT5 back unchanged. With full events, Space in R1 does reach New journey, so R2.3's plan for R1 still stands (send W). I'd still have to check what `keycode` on D, A and J does in play; I expect nothing, because no menu has focus then.
2. **Remap `ui_accept`, `ui_up` and `ui_down` to physical keys in `project.godot`.** The earlier tests would keep working unchanged. But it changes the input map, which section 8 forbids. `test_input_map_pin` would still pass only because it skips `ui_*` actions.
3. **Make Main read `restart` on the title again.** Your plan rejected this, and so do I.

## State of the folder

- **New, untracked:** `game/tests/probe_menu_input.gd` and `.tscn`. Their `.uid` files will appear at the next import.
- **Unchanged:** `main.gd`, `hud.gd` and `hud.tscn`.
- **`HANDOFF.md`** is still Run 2b's. I didn't rewrite it, because 3a never really started. If you'd rather keep this probe result in a file, I can write it to `HANDOFF.md` or a notes file.

The start-of-session rerun earlier in this session was clean, and nothing in the game has changed since. I'll continue once you pick an option and, for option 1, add Revision 3.