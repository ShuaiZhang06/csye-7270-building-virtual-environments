# REPORT — teaching the sand scorpion's state machine

<!-- Provenance: Claude Code (Claude Opus 5.5) drafted this report on 2026-12-11 at my request, from CHANGE-BRIEF.md, TEST-REPORT.md, the evidence folders and the documents in teach/. I review it. -->

*Claude Code drafted this report on 2026-12-11 at my request, from the brief, the test report, the evidence and the teaching documents; I review it. The learner, the learning objectives and the predicted learner challenges are mine: I wrote them in Chinese in [`CHANGE-BRIEF.md`](../CHANGE-BRIEF.md) sections 2, 3 and 7, and they are quoted here in Claude Code's translation. The Chinese there is the authority.*

**How far the evidence goes.** One real person, a classmate, worked one exercise, E1, on 2026-12-11. What the report says about E1 is observed. Everything it says about how well E2, E3 and the challenge teach is **predicted**: no learner has tried them yet.

The assignment asks for three things, and the report has one part for each:
1. [the learner, the objectives and why the exercises come in this order](#1-the-learner-the-objectives-and-the-progression);
2. [the implementation: its architecture, its measured cost and its limits](#2-the-implementation);
3. [the predicted learner challenges set beside what the tryout and the fresh-clone walkthrough showed](#3-predicted-learner-challenges-against-what-happened).

## 1. The learner, the objectives and the progression

### The learner

From brief section 2 (mine):

> This tutorial is for classmates who have finished the first seven assignments of CSYE 7270 and are writing game AI for an NPC for the first time.

They can already open and run a Godot 4 2D project, read and write basic GDScript, work with nodes, scenes, signals, collision and `_physics_process()`, and run tests and read PASS and FAIL. They have worked with a player character's states and animation. What they have not done is make a character *with no player input* decide for itself. The same section names three things that are easy to confuse, and the exercises are built on them:
- on which tick a state change happens;
- why entering and leaving the chase use different distances;
- how an `Area2D` enemy knows there is a gap ahead.

### The objectives

From brief section 3 (mine). Each objective has one exercise and one check, and the check is the same file in both projects (`teach/starter/tests/`, `teach/solution/tests/`).

| ID | After the tutorial, the learner can… | Exercise | Check | On the starter | On the solution |
|---|---|---|---|---|---|
| O1 | implement the scorpion's state changes from buried to emerging and then to chasing, from the distance, the player's mode and the physics tick | E1 · Wake and emerge | `test_e1_emerge.tscn` | E1.1 PASS, E1.2 and E1.3 FAIL | 3 PASS |
| O2 | implement chasing and giving up the chase with a 250 px wake radius, a 450 px lose radius and a timer for continuous time out of range | E2 · Chase and give up | `test_e2_give_up.tscn` | E2.1 and E2.2 PASS, E2.3 FAIL | 3 PASS |
| O3 | use a ground-ahead probe so that a chasing scorpion keeps moving on flat ground and stops before a gap | E3 · Stop before the gap | `test_e3_ledge.tscn` | E3.1 PASS, E3.2 and E3.3 FAIL | 3 PASS |

Every starter failure is on an assertion, never on a script error, and each FAIL prints a `HINT:` line; the hints of E1.2, E2.2 and E3.2 are the failure messages of my exercise plan (brief section 6). The logs are `logs/starter_test_e*_60fps.log` and `logs/solution_test_e*_60fps.log`; [`TEST-REPORT.md`](../TEST-REPORT.md), "Exercise checks", has both runs of every check.

**What a check can and cannot show** (brief section 9, answer 4, mine): a headless check verifies the code's behaviour for O1, O2 and O3. Whether the learner understands the rule, and can use the check's output to find a mistake, only a real learner shows.

### Why the exercises come in this order

1. **They follow one scorpion through its life.** E1 is BURIED → EMERGING → CHASING; E2 is CHASING → BURROWING; E3 is how it moves while it is CHASING. The learner meets the states in the order the scorpion does, and the state diagram in the tutorial ("How the scorpion decides") is the map for all three.
2. **Each exercise adds one idea.**
   - E1: a transition, and a timer that belongs to a state, counted in physics ticks. This is the "which tick" confusion of section 2.
   - E2: a second radius (hysteresis), and a count that belongs to a condition, "beyond 450 px in a row", not to the state. This is the "different distances" confusion.
   - E3: sensing the world instead of the player, with a ray query, and using the answer before the move. This is the "how does an `Area2D` know" confusion.
3. **From comparing numbers to asking the physics server.** In E1 and E2 the learner only compares values the starter already senses (`_rudy_in_play`, `sensed_distance`, `_ticks_in_state`, `out_ticks`). E3 is the first exercise that builds a query (`PhysicsRayQueryParameters2D`, `intersect_ray()`), so it comes last.
4. **Each exercise also stands alone.** E2's and E3's scenes start the scorpion in CHASING (brief section 6), so a learner stuck on E1 can still do E2 and E3, and each check can be run on its own.
5. **The starter gives everything but the decisions.** It has the loop (sense → decide → act), `_enter()`, the scenes, the stand-in for Rudy and the F3 debug view. The learner writes only the parts the objectives name: the `BURIED` and `EMERGING` branches of `_decide()` (E1), its `CHASING` branch (E2), and `_chase()` with `_ground_ahead()` (E3) (`teach/starter/scorpion/scorpion.gd:120-127`, `:168-189`). The decisions are the technique; the scaffolding is not the lesson. The two projects differ only in that file and in `project.godot`'s name.
6. **Run the check first.** The tutorial has the learner run each check on the starter before editing ("How the scorpion decides"), so the first thing they read is a FAIL with a hint, and the same check then tells them when they are done.
7. **The challenge comes from a real failure.** Giving each scorpion a territory comes from my own playtest of the game, where three scorpions stacked into one at the gap's edge ([`DEBUGGING.md`](DEBUGGING.md), A9; brief Revision 3). It uses all three exercises: the scorpion waits in CHASING (E1's states), at a limit like a ledge (E3), while the give-up count still runs (E2). It has no check: the learner predicts where both scorpions stop and then looks, with the F3 view's `x …` line.

## 2. The implementation

### Where it works in the game

The scorpion is an enemy the player does not control. Before this assignment nothing decided for it, because it did not exist: my GDD listed it as designed (S-04). It works in a new desert stretch, `game/content/dunes/dunes.tscn`, reached from Level 1's end card with → or D (`go_on`); Enter there still replays Level 1. The stretch is the first piece of my GDD's Level 3. Four scorpions, A to D, give the brief's four scenarios: open sand (S1), a gap (S2), two scorpions with different seeds (S3), and with the sword and without it (S4); the territory rule (R15) was added after my playtest.

### Architecture

```mermaid
stateDiagram-v2
    [*] --> BURIED
    BURIED --> EMERGING: Rudy in play and within 250 px
    EMERGING --> CHASING: 24 ticks
    CHASING --> BURROWING: Rudy beyond 450 px for the give-up time, in a row
    BURROWING --> BURIED: 24 ticks
    CHASING --> DEFEATED: stomped, or cut by the sword
    DEFEATED --> [*]
```

- **One script, one clock.** `game/content/scorpion/scorpion.gd` is an `Area2D`. On every physics tick, 60 a second, `_physics_process()` (`:143`) runs:
  - `_sense()` (`:175`): Rudy's mode and the distance between their feet, and a touch from one shape query (`_feel_for_rudy()`, `:185`), as the goblin does;
  - `_decide()` (`:203`): every transition, in one place;
  - `_act()` (`:253`): the current state's work. In CHASING, `_chase()` (`:272`) faces Rudy and asks `_ground_ahead()` (`:288`), one short ray under the front of the body after the proposed step, before it moves.
- **Each state's setup in one place.** `_enter()` (`:226`) sets the state, zeroes its tick count, and on entering CHASING draws the give-up time, 1.0 s + 0–0.5 s, from the scorpion's own `RandomNumberGenerator`, seeded from its exported `rng_seed`.
- **One writer.** `state` is read-only (`:81`): its setter pushes an error. Tests and the debug view only read it. The scorpion reaches Rudy only through his public API (it reads `mode`, his position and `velocity.y`, and calls `take_hit()` and `bounce()`), so Rudy's movement, collision, input and Assignment 7's state authority are unchanged.
- **The debug view.** `game/content/scorpion/scorpion_debug.gd` on each scorpion's `AiDebug` node, off at start, flipped by F3 (`toggle_ai_debug`): the state with its tick count, Rudy's distance, the 250 px and 450 px circles, the territory, and in CHASING a line to Rudy, the give-up count and the ground ray, green on ground and red on a gap. It reads the scorpion and nothing reads it; R12 shows a 900-tick run gives the same result with it on and off.
- **What Main learned.** Which level to run (`level_path`, with Level 1 as the default) and `go_on` on Level 1's end card. Its level states and its reset after a death are unchanged, and the reset covers the scorpions because they sit under the stretch's own `Enemies`.
- **The teaching version** (`teach/*/scorpion/scorpion.gd`, 212 lines in the solution against 321 in the game) is the same machine without DEFEATED, touch, stomp, sword and territory. A greybox `StandIn` takes Rudy's place, on his keys, with his run and jump numbers and a waiting mode and a play mode, so no generated art goes to a learner. One deliberate difference: in the teaching scenes Rudy comes before the scorpion, so it senses him on the same tick; in the game the level comes first, so it senses where he was on the tick before (`evidence/step-3-exercises/README.md`). That makes "the tick Rudy came within 250 px" and "the tick it woke" the same number in E1's output.

**Who built it.** Claude Code wrote the scorpion, the stretch, the tests, the cost script and both teaching projects, in steps I approved one at a time; the proposed values in the brief are Claude's, and I accepted them. I played the game in a window after each step a player can see (2b, 4a, R15, 4b, 5 and 6). After 4a I proposed limiting each scorpion's range, and accepted Claude's design for it, waiting at the edge, with a 300 px territory (brief Revision 3). I wrote the learner, the objectives, the exercise plan, the predicted learner challenges and the tutorial.

### Tests

- **15 rule tests, 57 assertions, all PASS** at `--fixed-fps 60` (`logs/game_test_scorpion_r01_buried_60fps.log` to `r15_territory`). Each runs the real Main, moves Rudy only with `Input.parse_input_event`, prints a `FIXTURE:` line for every placement of Rudy, uses the scorpions' fixed seeds and positions, and never calls `_decide()` or sets `state`. R7, the seeded give-up, gives the same ticks in three fresh processes.
- **Every rule test can fail.** Each has at least one deliberate fault that makes it fail (`evidence/step-*/`, `evidence/r15-territory/`; the "Can it fail?" column of [`TEST-REPORT.md`](../TEST-REPORT.md), "Technique behaviour").
- **The boundaries held.** Every earlier test kept its count with 0 FAIL: clips 51, states 99, edges 108 at 60 fps and 66 at 30, pin 20, checks 141, invulnerable tint 15 at each of three rates, slash sparks 108 + 14, run dust 61 + 14. Two pins, written before the change, cover the input map (P1–P4) and Level 1's flow (L1–L5); the change made exactly the five checks fail that the plan predicted (P2, P3, P4 for the two new actions, L1 and L2 for the end card's new line and `go_on`), and step 3 re-pinned only those five, in a commit of its own.

### Measured cost

The Assignment 6 cost-script method (`game/tests/cost_scorpions.gd`): an empty-scene baseline, an arena without scorpions, and the arena with the 8 scorpions the design allows in one level, all CHASING within 450 px of Rudy and stopped at pit edges, so each runs its touch query and its ground ray on every tick. 60 warm-up frames, then 300 timed frames, 5 rounds per process, three fresh processes, `--fixed-fps 60`, headless, debug view off, Apple M3, Godot 4.7.2.

| Process | Empty scene (ms/frame) | Arena, no scorpions | Arena, 8 scorpions CHASING | Per scorpion (mean) | Upper bound | Budget 0.05 ms |
|---|---|---|---|---|---|---|
| 1 | 0.0036 | 0.0423 | 0.0771 | 0.0044 | 0.0047 | PASS |
| 2 | 0.0034 | 0.0443 | 0.0779 | 0.0042 | 0.0046 | PASS |
| 3 | 0.0035 | 0.0437 | 0.0775 | 0.0042 | 0.0047 | PASS |

- **Result:** about 0.0043 ms per scorpion per frame, at most 0.0047, under a tenth of the budget. All 8 cost about 0.034 ms, 0.2 % of a 16.67 ms frame. The arena itself, without scorpions, costs more than the 8 scorpions add to it.
- **The measurement held its worst case:** CHASING on 12000 of 12000 scorpion-frames, the ray cast on 12000 of 12000.
- **It can fail.** With the scorpions left buried the script prints `FAIL worst case not held` (m30). Extra work in `_decide()` raises the figure in step: 3000 loop steps give 0.0424 ms and still pass (m31), 5000 give 0.0688 ms and `FAIL budget` (m32).
- Details: [`TEST-REPORT.md`](../TEST-REPORT.md), "Price"; `evidence/step-7-cost/`.

### Limits

- **What the cost does not cover:** drawing (headless, view off), any machine but the M3, more than 8 scorpions.
- **Scorpions can still overlap.** Each one's territory keeps it within 300 px of its start, but B's (2600–3200) and C's (2900–3500) overlap by 300 px. While Rudy is in that overlap both can reach him and overlap there. Keeping them apart everywhere needs a separation rule, which this assignment does not add (brief Revision 3).
- **It lives on one ground line.** As an `Area2D` it has no gravity: it moves along x at a fixed height and stops where the ray finds a gap. It cannot fall, climb or follow a slope.
- **At its territory's edge it waits; it does not walk home.** Walking home would be a sixth state, left for the final project.
- **One part of R1 cannot happen in play.** Rudy in play always wakes a scorpion before he reaches it, so "a buried scorpion cannot be stomped or cut" is tested with the title shown over the stretch, a printed fixture.
- **The art is greybox.** The sword's cut box (`CutShape`) reaches above the 36 px body to where the sword passes, so its top front is empty air in the drawing; the greybox tail is at the back.
- **Human checks still open:** "in play, every scenario, several times" is not done yet, and the F3 view's new `x …` and `ray x …` lines have been seen only in a headless probe (TEST-REPORT, "Human checks").

## 3. Predicted learner challenges against what happened

My four predictions are from brief section 7. "Caught by" is a wrong answer written on purpose in Step 3, to show that the check catches the mistake (`evidence/step-3-exercises/`; [`DEBUGGING.md`](DEBUGGING.md), B1). The tryout was one classmate on E1, on 2026-12-11; the walkthrough was mine, from a fresh clone, the same day.

| # | Predicted (brief section 7, mine) | Caught by the check? | The tryout | The walkthrough |
|---|---|---|---|---|
| 1 | **Emerging off by one tick**: the timer is started and also stepped on the tick that enters EMERGING, so the chase starts a tick early | Yes: m42 fails E1.3, "EMERGING on ticks 96-118 (23 ticks), then CHASING on tick 119" | **Not seen.** E1 was done without getting stuck and passed 3/3 (EMERGING on tick 96, CHASING on 120). E1's text spells each step out, down to the table of tick labels, so the off-by-one had no chance to show | Nothing about this challenge |
| 2 | **Only the 250 px distance**: the wake radius is also used to stop the chase | Yes: m45 fails E2.1, "BURROWING on tick 88, Rudy 337.0 px away" | Not tried: nobody did E2. **Predicted only** | Nothing |
| 3 | **Adding up the times out of range**: the count is paused when Rudy comes back, not reset | Yes: m44 fails E2.2, BURROWING "after 40 ticks in a row beyond 450 px; the seed gives 88" | Not tried. **Predicted only** | Nothing |
| 4 | **The probe too far back**, under the body, so it still hits ground when the front is over the gap | Yes: m48 fails E3.2 and E3.3, the front "3.3 px past the edge; it went on to x 1033.7" | Not tried. **Predicted only** | **Partly.** I planned to watch whether a learner could point out with the debug view where the probe should reach, but the view showed no position at all. It now shows `x …, front …` and `ray x …` ([`DEBUGGING.md`](DEBUGGING.md), C2) |

### What the tryout showed

- **Who and what.** A classmate, on 2026-12-11, worked E1 from the starter using the tutorial. They did not get stuck, and the check passed 3/3.
- **Their words**, as I relayed them: "no problems found; the code is clear; following the tutorial, it can be done step by step" (my Chinese and Claude's translation are in [`TEST-REPORT.md`](../TEST-REPORT.md), "Tryout").
- **What that means for challenge 1.** "Step by step" is the finding. E1 tells the learner which variables to compare and gives the tick labels, so a PASS shows the classmate could follow the steps, not that they could work out on which tick the chase begins. The tryout did not test challenge 1.
- **What I changed in response.** A prediction question in E1, before its check (`teach/TUTORIAL.md:108`): with `>` instead of `>=`, on which tick does CHASING begin? Its answer is tick 121, which is what that wrong answer printed when it was run on purpose (m41). Nobody has answered the question yet, so whether it exposes the off-by-one is **predicted**.
- **The same may hold for challenges 3 and 4.** E2 says "At 450 px or closer, reset the count to zero" (`TUTORIAL.md:124`), and E3 says to "add `HALF_WIDTH` (36 px) in the direction of the step" (`TUTORIAL.md:159`). These are the fixes for challenges 3 and 4. I predict, without a tryout, that a learner following them will pass E2 and E3 without meeting either mistake, as the classmate did with E1. Claude Code pointed this out in its review of my draft; the tutorial's wording is unchanged so far.

### What the walkthrough showed

Following the tutorial exactly from a fresh clone, I found two places where it broke. Neither was among my predictions; both are about the tools around the exercises, not the state machine:
1. **A rerun replaced the failing log.** Each run writes the same log file again, and the three starter logs are tracked by Git, so after an edit the evidence of the failure was gone. A note before E1 now says to copy the log first ([`DEBUGGING.md`](DEBUGGING.md), C1).
2. **The F3 view showed no position**, which the challenge and E3 ask the learner to read. The view now shows `x …, front …` and, while chasing, `ray x …` with `ground` or `gap` (C2).

### Where the predicted mistakes did happen

Two of the predicted confusions did happen during development, though not to a learner:
- **Off by one tick (challenge 1).** The first version of the game's debug view counted a timed state from 0, `EMERGING 0/24` to `23/24` ([`DEBUGGING.md`](DEBUGGING.md), A1). It was Claude's code.
- **"In a row" (challenge 3).** Claude's R7.3 test counted the give-up time from Rudy's first tick beyond 450 px, though a jump had brought him back within it for a moment; the scorpion was right to start counting again (A2).

Both were found and fixed within their step ([`TEST-REPORT.md`](../TEST-REPORT.md), "What went wrong first" for 4b and 6). They suggest the two confusions are real, even for code written with the rules in front of it; they are not evidence about learners.

### What the checks prove, and what they don't

A PASS proves the learner's code meets the check: the right states on the right ticks, the count reset, the front kept behind the edge. It does not prove the learner understood why, and the one tryout shows how easily the two come apart: the classmate passed E1 by following steps that left the tick counting nothing to work out. The next tryout I would run is E2, with the question from brief answer 4 asked first: what does a buried scorpion do with Rudy at 350 px, and what does a chasing one do? The prediction question in E1 should be asked the same way, before the check runs.
