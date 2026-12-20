Run 7 is built and the final rerun is clean: every game test kept `HANDOFF.md`'s count, and the new `test_pause_controls` gives `RESULT PASS: 5 checks, 0 failed, 17 frames` under the scratch `HOME` and plain. Nothing is committed.

**What changed** (`git status --short`):
- `M game/ui/hud.tscn`: one node, `Paused/Controls`, placed before `Fade`. It is the same as the probe copy: K2's place and style, K3's two rows. `hud.gd` did not change.
- `?? game/tests/test_pause_controls.gd`, `.tscn`, and the `.gd.uid` the import made: PC1–PC5.
- `M HANDOFF.md`: rewritten for Run 7.
- Nothing else was touched. `logs/`, `sessions/` and `../scratch-home/` are untracked, as before.

**What PC3 measured:**

| Measure | Value |
|---|---|
| Font, as the game resolves it | Open Sans SemiBold, size 28, outline 10 |
| Row 1 width, outline included | 1414.0 px |
| Row 2 width, outline included | 1302.0 px |
| Limit (R21.4) | 1840 px |
| Label rect | x 0–1920, y 930–1030 |
| Menu rect | x 750–1170, y 494–786 |

The rows match R21.1's widths before the outline (1404 and 1292 px). The gap between the menu and the line is 144 px.

**PC4** found all 21 bound keys named on the line, with none unnamed and none missing. As you accepted, it reads every action except the built-in `ui_*` ones, which is more than R21.4's twelve. `HANDOFF.md` says this next to PC4.

**The final rerun:**
- **Imports:** one import of the game, exit 0, with no `ERROR` line.
- **Real folder:** the pair ran first and last, plain. RF0–RF4 passed, and your save was unchanged at both ends (168 bytes, `99dac845…389402`).
- **Walk test, twice:** 31 PASS each time. The `COUNTED` lines were the same on both runs: 734, 931, 1329, 1206, 1214, 3511.
- **Menu suites:** `test_menu_pause` 7 (203 frames) and `test_menu_title` 9 (123 frames).
- **Level suites:** Levels 2, 4, 5 and 6, Giant Wood and the block all at their counts, in scratch and in plain where both were run.
- **Rest of the list:** clips 51, states 99, edges 108 and 66, pin 20, checks 141, and the audit's digest `3793a39b…` unchanged.
- **Costs:** the scorpions came in at 0.0044 ms against the 0.05 ms budget.
- **Tools:** both self-tests passed, and `--check` gave 11, 15, 20, 16 and 19 `stand-in`.
- **Teaching checks:** the solution passed 3/3 on each exercise. The starter failed 2, 1 and 2, each on assertions, as designed.
- **Forbidden lines:** no `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track` anywhere.
- **Other `ERROR:` lines:** only the two usual kinds. "N resources still in use at exit" is exit-time noise, and `level_9 is not in the level list` comes from WR6, which checks it on purpose.

**Still unverified** (listed in `HANDOFF.md`):
- How the two rows read on the dimmed screen at 1280 × 720, where the 28 px text draws at about 19 px. Only your play can judge that.
- Whether a browser takes F1, F3 or F9 before the game does. That can't be checked without templates.
- The new Label's mouse filter, which I inferred from Godot's default rather than measured.
- Mutations k1–k6, which I did not run; they are yours at your gate. `HANDOFF.md` predicts which check each one fails.

`HANDOFF.md` also has the "Stale in `CLAUDE.md`" list for the main session.