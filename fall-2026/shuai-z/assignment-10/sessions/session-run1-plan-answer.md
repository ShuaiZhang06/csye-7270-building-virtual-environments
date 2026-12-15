I've read everything the task touches, rerun the 17 baseline tests, and edited nothing.

## Baseline rerun (all at 60 fps, through `./scripts/run-test.sh`)

| Test | Result | Exit |
|---|---|---|
| `test_input_map_pin.gd` | 4 PASS, 0 FAIL | 0 |
| `test_level_flow_pin.tscn` | 5 PASS, 0 FAIL | 0 |
| R1 buried 3 · R2 wake 3 · R3 emerge 4 · R4 chase 7 · R5 ledge 2 · R6 hysteresis 2 · R7 give up 3 · R8 burrow 4 | all PASS, 0 FAIL | 0 each |
| R9 defeated 3 · R10 reset 2 · R11 pause 3 · R12 debug 3 · R13 go on 9 · R14 flow 6 · R15 territory 3 | all PASS, 0 FAIL | 0 each |

Every count matches `CLAUDE.md`, and the 15 rule tests add up to 57 assertions. No log has a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. Every scene log except the `--script` input-map test ends with the known `ERROR: N resources still in use at exit` (2–7) and an ObjectDB leak warning. Those are shutdown leak reports from freeing nodes at exit; they say nothing about the run's correctness and the wrapper doesn't match them.

## Plan for Run 1

### New files (nothing else changes)
1. **`game/tests/audit_scorpion_after_hit.gd`**: extends `res://tests/scorpion_rule_test.gd` without changing it. It reuses `start_main`, `fresh_main`, `place` (which prints `FIXTURE:`), `key`, `wait`, `scorpion` and `abort`.
2. **`game/tests/audit_scorpion_after_hit.tscn`**: a single `Node` with that script, built like `test_scorpion_r15_territory.tscn`.
3. **`audit_scorpion_after_hit.gd.uid`**: this session can only run the wrapper, not `--import`. If a wrapper run doesn't create the file, your gate's import will, and I'll say which happened.
4. **`HANDOFF.md`**

**One scene, one script, timeout 300 s.** The audit runs about 26 cases of at most ~600 ticks each, roughly 16,000 frames. The longest existing test is 1,822 frames, so 120 s is too tight to rely on.

### What it reads (brief section 2 only)
- **The scorpion:** `state`, `global_position` and `facing`.
- **Rudy:** `hearts`, `gear`, `mode` and `global_position`.
- **It never reads** `velocity`, `is_on_floor()`, `Main.state` or anything starting with `_`, and never calls or sets anything on the scorpion.

**How it detects a hit.** On a tick where Rudy's gear goes from SWORD to NONE, or his hearts drop, while his mode becomes HURT or DEFEATED, that's a hit. A fall is different: `fall_out()` sets FALLEN, not HURT.

**How it detects a fall into the gap:** `rudy.mode == Rudy.Mode.FALLEN`. Only `fall_out()` sets that mode, and Main calls it only once his y passes the kill line at 1300. The audit also prints his y on that tick as a cross-check.

### (a) A still Rudy after a hit: scorpion A
**Why A.** It's on flat ground, 1,600 px from B, and the gap is 2,800 px away. Its territory, 1000–1600, overlaps no other scorpion's. B and C sit only 300 px apart, and D's territory reaches the ledge.

**The setup.** One estimate drives where Rudy stands: a knockback should carry him about 70 px. That's my own arithmetic from `rudy.gd`'s exported values, it's never asserted, and the audit measures the real number. So each later hit lands about 70 px further right. If Rudy stopped right after waking A, near x 1550, the third hit would be near A's territory edge at 1600, and the audit would be measuring the territory, not the still Rudy. So he walks in to x ≤ 1350 first. Four hits then end near x 1560, inside the territory.

**Two cases, each in a fresh Main, both entering A's wake radius the same way from x 1550:**
- **No gear:** `FIXTURE` at (1700, 840). That's 400 px from A, so A stays buried, and 300 px from the sword, out of the pickup's 45 px radius. Hold A until Rudy's x ≤ 1350, then release.
- **Sword:** `FIXTURE` at (1900, 840), as R4.5 does. Hold D until his gear is SWORD, release, then hold A until x ≤ 1350 and release.

**No input after that,** and in either case the key is also released at the first hit if that comes first.

**What it prints:**
- one `HIT` line per hit: its number, the tick, the ticks since the previous hit, what it cost (gear or heart), hearts after, Rudy's x, A's x and state, and which side A was on;
- then a `CASE` line with the number of hits until DEFEATED.

If no hit comes for 600 ticks, it prints that, with both positions and A's state. That is a finding, not a failure.

### (b) The ledge: scorpion D
**Starts:** x = 3860, 3870, …, 4090 (24 starts), each in a fresh Main, with no input at all.
- **Why it begins at 3860:** that's the first 10 px step right of D's start at 3850. At exactly 3850 the x offset is 0, and `take_hit` then knocks Rudy by his facing, not away from D, so the hit wouldn't come from D's side.
- **Why it ends at 4090:** Rudy's collision capsule has a rounded bottom, radius 20 (`rudy.tscn:13`). From 4100 on, its lowest point is over the gap, so he could fall with no hit at all.

**What it prints per start:**
- the start x and the tick D first reaches CHASING;
- the first hit: its tick, Rudy's and D's x, and which side D was on;
- the number of hits;
- whether he fell, and whether that was before any hit or after which hit, with his x and y on the FALLEN tick;
- his hearts at placement and when the case ends (FALLEN, DEFEATED, or a 600-tick window).

Starts where D waits at the ledge and never reaches him print "not hit, did not fall".

### Exit status and repeatability
**It asserts nothing about P1.** It exits 1 through `abort()` only if its own setup fails:
- (a): A never reaches CHASING, Rudy is never hit, he never gets the sword, or he never reaches x ≤ 1350;
- (b): D never reaches CHASING within 120 ticks in any start, or no start at all records a hit.

Otherwise it prints `AUDIT END` and quits 0. Its last line is a SHA-1 of every `HIT` and `CASE` line, as R12 does, so the two runs can be compared at a glance as well as line by line.

### Runs after implementing
1. `./scripts/run-test.sh audit_scorpion_after_hit.tscn 60 300`, twice, recording each output before the next run.
2. Each of the 15 rule tests three times at 60 fps (45 runs), recording PASS, FAIL, exit status and `ERROR:` lines. If any count differs, I stop and report.
3. Write `HANDOFF.md`: files changed, commands and pasted results, the repetition table, what the next run may rely on, and what's unverified. The `.uid` question is unverified unless a wrapper run settles it.

### What must not change
- Every existing file: `scorpion_rule_test.gd`, `scorpion.gd`/`.tscn`, `scorpion_debug.gd`, `dunes.tscn`, `rudy.gd`, `main.gd`, all tests, `game/shaders/`, `scripts/run-test.sh` and `teach/`.
- No commit.
- `git status --short` at the end should show only the two or three new game files and `HANDOFF.md`, besides the untracked `logs/` and `sessions/`.

Shall I go ahead?
