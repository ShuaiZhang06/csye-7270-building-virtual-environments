# step-2b-mutations — R13 fails on the right assertion

Two subtle ways to get `go_on` wrong, each tried on a scratch copy of `game/` with one line of `app/main.gd` changed. R13 must FAIL on the assertion that names the mistake, not pass and not crash.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the mutations and ran them on 2026-12-10, in our conversation, during step 2b. Godot 4.7.2, macOS, Apple M3.

| Mutation | The line (`mutation_*.diff`) | R13 on it | Log |
|---|---|---|---|
| `held`: go_on read while the key is held, not on a fresh press | `Input.is_action_pressed(&"go_on")` | R13.1-R13.4 PASS; **R13.5 FAIL**: "same Main false: the scene was replaced while D was held from play"; exit 1 | `logs/mutated_held_test_scorpion_r13_go_on_60fps.log` |
| `no_level_guard`: go_on on every end card, not only Level 1's | no `level_path == ""` | R13.1-R13.6 PASS; **R13.7 FAIL**: "same Main false: the scene was replaced"; exit 1 | `logs/mutated_no_level_guard_test_scorpion_r13_go_on_60fps.log` |

Commands, from `assignment-9/`, for each mutation `m`:

```bash
cp -R game <scratch>   # then apply mutation_<m>.diff to <scratch>
godot --headless --fixed-fps 60 --path <scratch> res://tests/test_scorpion_r13_go_on.tscn > evidence/step-2b-mutations/logs/mutated_<m>_test_scorpion_r13_go_on_60fps.log 2>&1
```

## What went wrong first

The first version of R13 failed both mutations for the wrong reason. When the mutation replaced the scene, the test went on reading the HUD of the freed Main: `SCRIPT ERROR: Cannot call method 'get_node' on a previously freed instance.`, then the coroutine stopped, the test never quit, and the run ended at the 110 s timeout, exit 124 (`logs/first_version_mutated_*`). Claude changed R13.5 and R13.7 to check first whether the scene was replaced, and to FAIL with that measurement. The same R13 passes 8 of 8 on the real game.
