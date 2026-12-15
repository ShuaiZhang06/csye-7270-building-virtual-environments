# HANDOFF — Run 1: the scorpion in the finished game

Written by Claude Code (Claude Opus 5.5) at the end of Run 1, 2026-12-14. The task is `CHANGE-BRIEF.md` section 9, Run 1: the audit of section 6, P1, plus R1–R15 run three times each at 60 fps. The author approved the plan with one change: run `godot --headless --path game --import` once after writing the audit, then `git status --short`. Nothing was committed.

## Files changed

New files only. No file that existed before this run was changed (`git diff --stat` is empty).

| File | What |
|---|---|
| `game/tests/audit_scorpion_after_hit.gd` | the audit's script. It extends `res://tests/scorpion_rule_test.gd`, which is unchanged |
| `game/tests/audit_scorpion_after_hit.tscn` | one `Node` with that script, built like the rule tests' scenes |
| `game/tests/audit_scorpion_after_hit.gd.uid` | `uid://uvlj6nbpnhn5`. **The import created it.** No `.uid` existed before `godot --headless --path game --import` ran, and the file was there afterwards. The import changed no tracked file |
| `HANDOFF.md` | this file |

`git status --short` after the import, and again at the end of the run:
```
?? game/tests/audit_scorpion_after_hit.gd
?? game/tests/audit_scorpion_after_hit.gd.uid
?? game/tests/audit_scorpion_after_hit.tscn
?? logs/
?? sessions/
```
(`HANDOFF.md` is new as well; this file was written after that listing.) `logs/` and `sessions/` were untracked before the run.

**One change after the audit's first run.** The first run labelled a scorpion "right" of Rudy when their x values were exactly equal. That happened on every defeating hit in (a): A at x 1450.3 with Rudy at x 1450.3. `_side()` now prints "same x" for that case. Every number stayed the same; only that word changed. The two runs below were both made after the change.

## The start of the run: baseline before any edit

`HANDOFF.md` did not exist, so on the author's instruction I reran these tests once at 60 fps before editing: `test_input_map_pin.gd`, `test_level_flow_pin.tscn` and the 15 rule tests. Every one exited 0, with 4 PASS (input map), 5 PASS (level flow), and R1–R15 at 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6 and 3 PASS (57 in all), 0 FAIL. Those counts match `CLAUDE.md`. None of these logs had a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line.

## The audit (CHANGE-BRIEF.md section 6, P1)

```bash
./scripts/run-test.sh audit_scorpion_after_hit.tscn 60 300
```
Timeout: 300 s. The run is 6,804 frames, and the timeout leaves room for that. It is one scene. It asserts nothing about P1's predictions, and it exits 1 only when its own setup fails.

**What it reads:**
- each scorpion's `state`, `global_position` and `facing`;
- Rudy's `hearts`, `gear`, `mode` and `global_position`.

**How it recognizes a hit:** on that tick his gear goes from SWORD to NONE, or his hearts drop, while his mode becomes HURT or DEFEATED.

**What counts as "fell into the gap":** Rudy's mode becomes `FALLEN`. Only `Rudy.fall_out()` sets that mode, and Main calls it only after he passes the kill line at y 1300. The audit prints his y on that tick, and every fall shows y 1373–1382.

Positions are read after each tick, so Rudy's x on a hit tick already includes the first step of the knockback.

### Run 1 of 2 (real output)
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

FIXTURE: Rudy placed at (1700.0, 840.0), 400 px right of scorpion A (1300), out of its 250 px reach, 300 px left of the sword (2000)
INPUT: A held until Rudy is at x <= 1350 or is hit; no input after that
INPUT: A released at tick 47, Rudy at x 1350.0
HIT: a-no-gear #1 at tick 51, - ticks after the previous hit, cost heart, hearts 2, gear NONE, Rudy HURT at x 1335.6; A CHASING at x 1304.3 facing 1, on his left
HIT: a-no-gear #2 at tick 123, 72 ticks after the previous hit, cost heart, hearts 1, gear NONE, Rudy HURT at x 1395.1; A CHASING at x 1390.8 facing 1, on his left
HIT: a-no-gear #3 at tick 195, 72 ticks after the previous hit, cost heart, hearts 0, gear NONE, Rudy DEFEATED at x 1450.3; A CHASING at x 1450.3 facing 1, on his same x
CASE: a-no-gear: 3 hits, ended DEFEATED; A first CHASING at tick 51; ticks between hits [72, 72]; at the end Rudy DEFEATED at x 1450.3, hearts 0, gear NONE; A CHASING at x 1450.3
FIXTURE: Rudy placed at (1900.0, 840.0), left of the sword (2000), 600 px right of scorpion A (1300), out of its reach
INPUT: D held until Rudy has the sword
INPUT: A held until Rudy is at x <= 1350 or is hit; no input after that
INPUT: A released at tick 75, Rudy at x 1349.3
HIT: a-sword #1 at tick 79, - ticks after the previous hit, cost gear, hearts 3, gear NONE, Rudy HURT at x 1334.9; A CHASING at x 1304.3 facing 1, on his left
HIT: a-sword #2 at tick 151, 72 ticks after the previous hit, cost heart, hearts 2, gear NONE, Rudy HURT at x 1394.5; A CHASING at x 1390.2 facing 1, on his left
HIT: a-sword #3 at tick 223, 72 ticks after the previous hit, cost heart, hearts 1, gear NONE, Rudy HURT at x 1454.0; A CHASING at x 1449.7 facing 1, on his left
HIT: a-sword #4 at tick 295, 72 ticks after the previous hit, cost heart, hearts 0, gear NONE, Rudy DEFEATED at x 1509.2; A CHASING at x 1509.2 facing 1, on his same x
CASE: a-sword: 4 hits, ended DEFEATED; A first CHASING at tick 79; ticks between hits [72, 72, 72]; at the end Rudy DEFEATED at x 1509.2, hearts 0, gear NONE; A CHASING at x 1509.2
FIXTURE: Rudy placed at (3860.0, 840.0), 10 px right of scorpion D (3850), 240 px left of the gap (4100); no input
CASE: ledge start 3860: D first CHASING at tick 25; first hit tick 25, Rudy x 3864.3, D x 3854.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 3979.0
FIXTURE: Rudy placed at (3870.0, 840.0), 20 px right of scorpion D (3850), 230 px left of the gap (4100); no input
CASE: ledge start 3870: D first CHASING at tick 25; first hit tick 25, Rudy x 3874.3, D x 3854.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 3989.0
FIXTURE: Rudy placed at (3880.0, 840.0), 30 px right of scorpion D (3850), 220 px left of the gap (4100); no input
CASE: ledge start 3880: D first CHASING at tick 25; first hit tick 25, Rudy x 3884.3, D x 3854.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 3999.0
FIXTURE: Rudy placed at (3890.0, 840.0), 40 px right of scorpion D (3850), 210 px left of the gap (4100); no input
CASE: ledge start 3890: D first CHASING at tick 25; first hit tick 25, Rudy x 3894.3, D x 3854.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4009.0
FIXTURE: Rudy placed at (3900.0, 840.0), 50 px right of scorpion D (3850), 200 px left of the gap (4100); no input
CASE: ledge start 3900: D first CHASING at tick 25; first hit tick 25, Rudy x 3904.3, D x 3854.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4019.0
FIXTURE: Rudy placed at (3910.0, 840.0), 60 px right of scorpion D (3850), 190 px left of the gap (4100); no input
CASE: ledge start 3910: D first CHASING at tick 25; first hit tick 26, Rudy x 3914.3, D x 3858.7, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4029.0
FIXTURE: Rudy placed at (3920.0, 840.0), 70 px right of scorpion D (3850), 180 px left of the gap (4100); no input
CASE: ledge start 3920: D first CHASING at tick 25; first hit tick 29, Rudy x 3924.3, D x 3871.7, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4039.0
FIXTURE: Rudy placed at (3930.0, 840.0), 80 px right of scorpion D (3850), 170 px left of the gap (4100); no input
CASE: ledge start 3930: D first CHASING at tick 25; first hit tick 31, Rudy x 3934.3, D x 3880.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4049.0
FIXTURE: Rudy placed at (3940.0, 840.0), 90 px right of scorpion D (3850), 160 px left of the gap (4100); no input
CASE: ledge start 3940: D first CHASING at tick 25; first hit tick 33, Rudy x 3944.3, D x 3889.0, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4059.0
FIXTURE: Rudy placed at (3950.0, 840.0), 100 px right of scorpion D (3850), 150 px left of the gap (4100); no input
CASE: ledge start 3950: D first CHASING at tick 25; first hit tick 36, Rudy x 3954.3, D x 3902.0, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4060.9
FIXTURE: Rudy placed at (3960.0, 840.0), 110 px right of scorpion D (3850), 140 px left of the gap (4100); no input
CASE: ledge start 3960: D first CHASING at tick 25; first hit tick 38, Rudy x 3964.3, D x 3910.7, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4062.3
FIXTURE: Rudy placed at (3970.0, 840.0), 120 px right of scorpion D (3850), 130 px left of the gap (4100); no input
CASE: ledge start 3970: D first CHASING at tick 25; first hit tick 40, Rudy x 3974.3, D x 3919.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4063.8
FIXTURE: Rudy placed at (3980.0, 840.0), 130 px right of scorpion D (3850), 120 px left of the gap (4100); no input
CASE: ledge start 3980: D first CHASING at tick 25; first hit tick 43, Rudy x 3984.3, D x 3932.3, D on his left; hits 3; fell into the gap: no; hearts 3 -> 0; ended DEFEATED; D CHASING at x 4060.9
FIXTURE: Rudy placed at (3990.0, 840.0), 140 px right of scorpion D (3850), 110 px left of the gap (4100); no input
CASE: ledge start 3990: D first CHASING at tick 25; first hit tick 45, Rudy x 3994.3, D x 3941.0, D on his left; hits 2; fell into the gap: yes, at tick 157, after hit 2, Rudy x 4122.4 y 1377.9; hearts 3 -> 0; ended FALLEN; D CHASING at x 4062.4
FIXTURE: Rudy placed at (4000.0, 840.0), 150 px right of scorpion D (3850), 100 px left of the gap (4100); no input
CASE: ledge start 4000: D first CHASING at tick 25; first hit tick 47, Rudy x 4004.3, D x 3949.7, D on his left; hits 2; fell into the gap: yes, at tick 156, after hit 2, Rudy x 4142.5 y 1381.3; hearts 3 -> 0; ended FALLEN; D CHASING at x 4063.8
FIXTURE: Rudy placed at (4010.0, 840.0), 160 px right of scorpion D (3850), 90 px left of the gap (4100); no input
CASE: ledge start 4010: D first CHASING at tick 25; first hit tick 50, Rudy x 4014.3, D x 3962.7, D on his left; hits 2; fell into the gap: yes, at tick 153, after hit 2, Rudy x 4167.5 y 1377.7; hearts 3 -> 0; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4020.0, 840.0), 170 px right of scorpion D (3850), 80 px left of the gap (4100); no input
CASE: ledge start 4020: D first CHASING at tick 25; first hit tick 52, Rudy x 4024.3, D x 3971.3, D on his left; hits 2; fell into the gap: yes, at tick 155, after hit 2, Rudy x 4177.5 y 1377.7; hearts 3 -> 0; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4030.0, 840.0), 180 px right of scorpion D (3850), 70 px left of the gap (4100); no input
CASE: ledge start 4030: D first CHASING at tick 25; first hit tick 54, Rudy x 4034.3, D x 3980.0, D on his left; hits 2; fell into the gap: yes, at tick 157, after hit 2, Rudy x 4187.5 y 1377.7; hearts 3 -> 0; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4040.0, 840.0), 190 px right of scorpion D (3850), 60 px left of the gap (4100); no input
CASE: ledge start 4040: D first CHASING at tick 25; first hit tick 56, Rudy x 4044.3, D x 3988.7, D on his left; hits 2; fell into the gap: yes, at tick 159, after hit 2, Rudy x 4197.5 y 1377.7; hearts 3 -> 0; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4050.0, 840.0), 200 px right of scorpion D (3850), 50 px left of the gap (4100); no input
CASE: ledge start 4050: D first CHASING at tick 25; first hit tick 59, Rudy x 4054.3, D x 4001.7, D on his left; hits 1; fell into the gap: yes, at tick 96, after hit 1, Rudy x 4132.9 y 1373.0; hearts 3 -> 1; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4060.0, 840.0), 210 px right of scorpion D (3850), 40 px left of the gap (4100); no input
CASE: ledge start 4060: D first CHASING at tick 25; first hit tick 61, Rudy x 4064.3, D x 4010.3, D on his left; hits 1; fell into the gap: yes, at tick 98, after hit 1, Rudy x 4142.7 y 1381.8; hearts 3 -> 1; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4070.0, 840.0), 220 px right of scorpion D (3850), 30 px left of the gap (4100); no input
CASE: ledge start 4070: D first CHASING at tick 25; first hit tick 63, Rudy x 4074.3, D x 4019.0, D on his left; hits 1; fell into the gap: yes, at tick 94, after hit 1, Rudy x 4168.0 y 1377.7; hearts 3 -> 1; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4080.0, 840.0), 230 px right of scorpion D (3850), 20 px left of the gap (4100); no input
CASE: ledge start 4080: D first CHASING at tick 25; first hit tick 66, Rudy x 4084.3, D x 4032.0, D on his left; hits 1; fell into the gap: yes, at tick 97, after hit 1, Rudy x 4178.0 y 1377.7; hearts 3 -> 1; ended FALLEN; D CHASING at x 4062.3
FIXTURE: Rudy placed at (4090.0, 840.0), 240 px right of scorpion D (3850), 10 px left of the gap (4100); no input
CASE: ledge start 4090: D first CHASING at tick 25; first hit tick 68, Rudy x 4094.3, D x 4040.7, D on his left; hits 1; fell into the gap: yes, at tick 99, after hit 1, Rudy x 4188.0 y 1377.7; hearts 3 -> 1; ended FALLEN; D CHASING at x 4062.3
AUDIT END: setup ok, 33 HIT/CASE lines, 6804 frames
AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193
WARNING: 11 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
ERROR: 3 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
```
Exit 0.

### Run 2 of 2
Every `FIXTURE`, `INPUT`, `HIT` and `CASE` line is identical to run 1, character for character. Its final lines:
```
AUDIT END: setup ok, 33 HIT/CASE lines, 6804 frames
AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193
WARNING: 9 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
ERROR: 3 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
```
Exit 0. **The two runs print the same numbers.** The digest covers all 33 `HIT` and `CASE` lines and is the same in both runs. Only the leak count at exit differs, 11 against 9.

### What it measured (my summary; judging it is the author's)
- **(a) A still Rudy, scorpion A.**
  - **No gear:** 3 hits until DEFEATED, 72 ticks apart each time.
  - **With the sword:** 4 hits (the gear first, then the three hearts), also 72 ticks apart.
  - **Where A stood:** after each hit, A was back on him within those 72 ticks. On the next hit A stood 4.3 px from his x, and on the defeating hit at his exact x.
  - **The territory did not interfere:** A's x stayed between 1304 and 1510, inside 1000–1600.
- **(b) The ledge, scorpion D, 24 starts from 3860 to 4090.** Every first hit came from D's side (D on his left), and Rudy never fell before a hit.
  - **3860–3980** (13 starts): 3 hits and DEFEATED on the ledge, no fall.
  - **3990–4040** (6 starts): the first hit leaves him on the ledge, and the second knocks him into the gap (hearts 3 → 0).
  - **4050–4090** (5 starts): the first hit knocks him into the gap (hearts 3 → 1: one heart for the hit, one for the fall).
  - **So:** one hit and one fall from every start within 50 px of the edge, and a fall after a second hit from every start 60–110 px from it.

## The repetitions: R1–R15, three times each at 60 fps

Each command was `./scripts/run-test.sh test_scorpion_rNN_<name>.tscn 60`, run three rounds after the audit. In each round the 15 tests ran side by side, so no two runs of the same test overlapped or shared a log. Every result line was read from that run's own output before the next run overwrote its log.

**Exit status.** The commands were run in exactly the form above, so no `echo $?` was printed. "0" in the table means the tool reported no non-zero exit. The tool reports any non-zero exit as an error, and none was reported.

| Test | Expected | Run 1 PASS / FAIL / exit | Run 2 PASS / FAIL / exit | Run 3 PASS / FAIL / exit | `ERROR:` lines (all three runs) |
|---|---|---|---|---|---|
| R1 `test_scorpion_r01_buried` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 2 resources still in use at exit |
| R2 `test_scorpion_r02_wake` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 2 resources still in use at exit |
| R3 `test_scorpion_r03_emerge` | 4 | 4 / 0 / 0 | 4 / 0 / 0 | 4 / 0 / 0 | 3 resources still in use at exit |
| R4 `test_scorpion_r04_chase` | 7 | 7 / 0 / 0 | 7 / 0 / 0 | 7 / 0 / 0 | 7 resources still in use at exit |
| R5 `test_scorpion_r05_ledge` | 2 | 2 / 0 / 0 | 2 / 0 / 0 | 2 / 0 / 0 | 3 resources still in use at exit |
| R6 `test_scorpion_r06_hysteresis` | 2 | 2 / 0 / 0 | 2 / 0 / 0 | 2 / 0 / 0 | 2 resources still in use at exit |
| R7 `test_scorpion_r07_give_up` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 3 resources still in use at exit |
| R8 `test_scorpion_r08_burrow` | 4 | 4 / 0 / 0 | 4 / 0 / 0 | 4 / 0 / 0 | runs 1 and 3: 4 resources still in use at exit; **run 2: none** (no leak lines at all) |
| R9 `test_scorpion_r09_defeated` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 6 resources still in use at exit |
| R10 `test_scorpion_r10_reset` | 2 | 2 / 0 / 0 | 2 / 0 / 0 | 2 / 0 / 0 | 3 resources still in use at exit |
| R11 `test_scorpion_r11_pause` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 2 resources still in use at exit |
| R12 `test_scorpion_r12_debug` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 4 resources still in use at exit |
| R13 `test_scorpion_r13_go_on` | 9 | 9 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 | 3 resources still in use at exit |
| R14 `test_scorpion_r14_flow` | 6 | 6 / 0 / 0 | 6 / 0 / 0 | 6 / 0 / 0 | 4 resources still in use at exit |
| R15 `test_scorpion_r15_territory` | 3 | 3 / 0 / 0 | 3 / 0 / 0 | 3 / 0 / 0 | 2 resources still in use at exit |

All 45 runs gave `CLAUDE.md`'s counts: 57 PASS and 0 FAIL in every round. The measured values on the PASS lines, such as ticks, positions and R12's trace SHA-1 `a0d5c72c…`, were the same in all three rounds.

**What the `ERROR:` lines mean.** The only `ERROR:` line in any log of this run, the audit included, is `ERROR: N resources still in use at exit`, always beside a `WARNING: N ObjectDB instances were leaked at exit`. Godot prints these at shutdown, when the test quits while nodes and resources are still referenced. They are not a game or test failure. They come and go between runs: R8 run 2 had none, and R13 printed 11 or 13 leaked instances. The wrapper does not match them (`../assignment-9/TEST-REPORT.md:201`).

**Clean by `CLAUDE.md`'s rule:** every run in this file exited 0, and no log had a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. The wrapper's other error patterns did not fire either: it would have printed `run-test.sh: FAILED on an error line`, and it never did.

## What the next run may rely on
- The game is unchanged from `a68ef4f6` plus these new files. The baseline counts in `CLAUDE.md` still hold for the tests rerun here: the input map 4, the level flow 5, and R1–R15 57.
- R1–R15 are repeatable at 60 fps: the same counts and measured values in 3 of 3 rounds.
- The audit is deterministic at `--fixed-fps 60`: two runs with SHA-1 `3793a39b6d0533e388e9a8d72abb973856f16193` over 6,804 frames. A later run that changes nothing about Rudy, the scorpion or the dunes should print the same digest.
- The audit reads only public fields, so it needs no change unless Rudy's or the scorpion's public API changes. It does not depend on the end card, the title or the level order, so Runs 2–4 should leave it as it is. Runs 2 and 3 should rerun it as a regression check, with `./scripts/run-test.sh audit_scorpion_after_hit.tscn 60 300`.
- **Tests to rerun at the start of Run 2:** `test_input_map_pin.gd`, `test_level_flow_pin.tscn`, the 15 `test_scorpion_r*.tscn`, and `audit_scorpion_after_hit.tscn` (exit 0, the same digest). All at 60 fps; give the audit a 300 s timeout.

## What is unverified
- **The rest of the baseline.** It was not rerun in this run: clips, states, edges, pin, checks, invulnerable tint, slash sparks, run dust, both cost scripts and the teaching projects. Their last confirmed counts are from step 0 on `4a3029c8`. Nothing they load changed.
- **Exit statuses** were not printed as numbers (see above).
- **The audit's numbers at other frame rates, and in real time.** It was run only at `--fixed-fps 60`.
- **Whether the audit's findings are unfair.** That judgment belongs to the author, in play (brief section 1, the HUMAN CHECK; section 6, P1).
- **Rudy's x on a hit tick** is read after that tick, so it includes one knockback step. The audit does not record his x before the hit.
- **Starts at x 4100 and beyond** were not measured, by design: Rudy's rounded capsule would be over the gap, so he could fall without a hit.
