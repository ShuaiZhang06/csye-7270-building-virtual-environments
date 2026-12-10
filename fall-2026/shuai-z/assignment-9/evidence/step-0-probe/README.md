# step-0-probe — six Godot facts the scorpion plan depends on

Step 0 of the accepted plan (`sessions/plan-2-review.md`): rerun the baseline, and probe six things the plan relies on or was unsure of, before any game change. The probes stay out of `game/` (correction 2 of that review).

**How it was made:** Claude Code (Claude Opus 5.5) wrote the probe and ran it on 2026-12-10, in our conversation, after I accepted the plan. Godot 4.7.2 (`v4.7.2.stable.official.ed1daf0bf`), macOS, Apple M3, at `1b5f1faf`.

## Command, from `assignment-9/`

```bash
cp -R game <scratch>
cp evidence/step-0-probe/probe_scorpion_api.gd evidence/step-0-probe/probe_scorpion_api.tscn evidence/step-0-probe/probe_getter_only.gd <scratch>/tests/
godot --headless --fixed-fps 60 --path <scratch> res://tests/probe_scorpion_api.tscn > evidence/step-0-probe/logs/probe_scorpion_api_60fps.log 2>&1
```

Exit 0. The log has no `SCRIPT ERROR` and ends with the usual `resources still in use at exit` line.

## What it showed (`logs/probe_scorpion_api_60fps.log`)

| # | Question | Result | Log lines | What it means for the plan |
|---|---|---|---|---|
| 1 | Can a test add Main under root, make it `current_scene`, and survive `reload_current_scene()`? | Yes. The assignment holds, the reload returns `OK`, and one frame later `current_scene` is a new Main, the old one is freed, and the probe node is still in the tree | 29-33 | Tests R13 and R14 can run Main's real reload path (`main.gd:208-209`) instead of `restart_requested` |
| 2 | What does assigning to a getter-only property do? | Nothing visible, and nothing printed. After `o.state = 5` and after `o.set("state", 7)`, `state` still reads 1 | 4-6 | A wrong write is silently lost. The plan's fallback applies: give `state` a setter that pushes an error and ignores the write, so the mistake shows in the log |
| 3 | Does `monitorable = false` hide an `Area2D` from an `intersect_shape` query that collides with areas? | **No.** The query finds it in all three cases: on from the start, off from the start, and switched off with `set_deferred` | 7-9 | `monitorable` cannot make a buried scorpion untouchable. Rudy's sword query (`rudy.gd:103-106`) will find it in every state, so `defeat()` must refuse outside CHASING, as the plan already says. A candidate entry for `teach/DEBUGGING.md` |
| 4 | Does the ground ray hit just inside a block's edge and miss just outside? | Yes: hit at y 840.00 at −0.5 px, miss at +0.5 px | 10-11 | The ledge probe (R5) can rely on it |
| 5 | Do the drawing calls exist, and does `_draw()` run headless? | `draw_string`, `draw_arc`, `draw_line` and `queue_redraw` exist; `ThemeDB.fallback_font` is a font; `_draw()` ran with those calls. On 4.7.2 `draw_string` takes `(font, pos, text, alignment, width, font_size, modulate, justification_flags, direction, orientation, oversampling)` | 12-18 | The debug view's calls are valid, and R12's view-on run can draw headless |
| 6 | When does a key sent with `Input.parse_input_event` show as just pressed? | Not in the same call. The event, sent during frame N before `_process`, is just pressed in frame N+1's `_physics_process` and `_process`, and no longer in frame N+2 | 19-28 | Main's `go_on` check in `_process` sees a test's press on the next frame. A test asserts one frame after it sends |

## The baseline rerun

All 14 runs, through the wrapper on 2026-12-10 at `1b5f1faf` (`game/` unchanged since `d0b12ee0`), exited 0 with the same counts as the baseline (`TEST-REPORT.md`, "Baseline"). Two logs differ from the committed ones, in lines that are not counts:
- `logs/game_checks_60fps.log`: the camera-shake offset printed on the hurt line, which is random (`PASS` either way), and the ObjectDB leak warning (35 → 31);
- `logs/game_test_rudy_states_60fps.log`: the ObjectDB leak warning (22 → 24).
