Run 4 is done and the final rerun is clean. Every game test exits 0 with the counts the plan expected, and no current log has a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. Nothing is committed, and Run 5 has not started.

**What changed.** After the import, `git status --short` shows exactly the eleven files the plan named, plus untracked `logs/`, your `sessions/` files and `../scratch-home/`:
- **`game/app/main.gd`:** only the comment on `level_path` (lines 75–78), which now describes what D4 does. No game behaviour changed.
- **The ten test files:** each row of R2.3 and R4.2 changed as its column says. The table in `HANDOFF.md` puts each old message and expected value beside the new one.
- **New helpers:** `checks.gd`, `invulnerable_tint_checks.gd` and `test_run_dust_state.gd` each get a `_tap_key` helper that sends both key codes. Level flow, R13 and R14 each get a read-only tick counter, kept per Main, so their expected times are exact.

**Results:**

| Test | Result |
|---|---|
| `checks` | 141 PASS, all checks passed |
| invulnerable tint at 30, 60 and 144 | 15 PASS each |
| run dust state | 14 PASS |
| R1 | 3 PASS |
| level flow | 5 PASS |
| R13 | 9 PASS |
| R14 | 6 PASS |
| `test_save_game_unwritable` | 2 PASS |
| real-folder pair | 3 PASS before, 3 PASS after |
| every other test in HANDOFF.md, the audit and both cost scripts | Run 3b's numbers; audit digest `3793a39b…` unchanged |
| teaching projects | the solution passes 3/3 on each exercise; the starter fails on assertions, 2, 1 and 2, as designed |

- **"Tests that fail on purpose" is now empty.** Every "follows" row passes without being touched. The `_start_level()` fixture removed all 18 SCRIPT ERRORs in `checks`.
- **R14.4 with the deaths counted:** Main's card shows 4.77 s, which equals the test's own count of 286 ticks with both falls and respawns included. This is the first exact timing of a run that has deaths in it, so falls are timed as S10 says.
- **Your save at both ends:** `progress.json` in the real folder was `168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402` before and after. RF3 found no changes.

**Other `ERROR:` lines.** Only these two kinds appear, both expected:
- "N resources still in use at exit", as at every earlier gate;
- `Progress.record: level_9 is not in the level list`, which WR6 triggers on purpose in `test_save_write`.

**Still unverified** (all listed in `HANDOFF.md`):
- None of the re-pinned rows has been made to fail on purpose with a mutation run.
- No test times a death by a hit; R14.4 times only falls.
- The cost scripts ran once each, not in three fresh processes.
- Quit and the Web-only behaviour remain untested.

`CLAUDE.md`'s list "Assertions that change on purpose" now describes finished work. Whether to reword it is up to you.