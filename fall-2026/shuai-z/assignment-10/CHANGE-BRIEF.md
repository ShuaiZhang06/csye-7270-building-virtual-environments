# CHANGE-BRIEF — Assignment 9: a state machine for the sand scorpion, and how to teach it

**Revision 1 — 2026-12-10, committed before the first prompt.** It was drafted from 2026-12-07. Later changes are added as dated revisions at the end, and this revision stays as it is.

**Who wrote what.** The assignment says: "You write the learning objectives, the exercise designs, and the tutorial's explanations, in your own words." So four parts are mine and no agent drafted them: section 2 (the learner), section 3 (the learning objectives), section 6 (the exercise plan) and section 7 (the learner challenges), plus answer 4 in section 9. I wrote them in Chinese on 2026-12-10. Claude Code translated them into English. Each section gives the translation first, then my Chinese original, which is the authority. Claude Code (Claude Opus 5.5) drafted everything else on 2026-12-07 from these sources: the assignment text, `modules/14-game-ai-and-systems/lesson.md` on upstream `main` (`bdb08238`), this folder's game, and my Assignment 8 GDD (`../assignment-8/pitch/GDD.md`). Values and designs marked *proposed* are Claude's. I accepted all of them unchanged on 2026-12-10, and the stretch's layout, its entry and the `go_on` keys earlier, on 2026-12-07. The GDD's own values are marked *GDD*.

**Starting point.** This branch, `shuai-z/assignment-9`, starts from tag `a8` (`7104c57d`). `game/` is `assignment-7/game` as committed there (197 files, unchanged since `a7`). It was copied with `git archive`, and after a headless import it does not differ from its source (`diff -rq`, `.godot` excluded). Godot 4.7.2 stable, GL Compatibility, macOS on an Apple M3. As before, this folder stands in for the game repository's root: the course's `godot/` paths become `game/`, and `teach/` sits beside `game/`.

**The Assignment 8 pitch** was neither a teaching package nor an AI system. It did name this enemy as my first Assignment 9 candidate (`../assignment-8/pitch/PROJECT-BRIEF.md`, "Mostly to learn"; GDD S-04). The pitch put the Level 2 greybox first. This assignment brings forward one Level 3 enemy instead.

## 1. The technique

**What it is.** A finite state machine (FSM) for a non-player character. It has a fixed set of states, exactly one of them current, and for each state the rules for leaving it. Once every physics tick the character senses (where Rudy is, whether there is ground ahead), decides (whether a rule fires) and acts (moves, hurts, hides). Module 14 calls this sense → decide → act.

**Why it is worth teaching.** It is the smallest decision structure that names its decisions. The goblin today decides with a position check and a `facing` flag (`game/content/goblin/goblin.gd:88-97`). That works for one behaviour, but a second behaviour turns it into nested flags, and nobody can say what the goblin is "doing". An FSM gives every moment a name that a test can read and a debug view can draw. It also teaches the ideas that make game AI testable: one clock for decisions, hysteresis so a character does not flicker on a boundary, and timers that belong to a state. Behaviour trees, the next step, keep the same sense → decide → act loop and change only where the rules live (module 14).

**Where it does real work.** It drives the **sand scorpion** (GDD S-04: "buried; bursts out when Rudy is within 250 px, then chases"; its tell is "a ripple in the sand above it"). This is an enemy the player does not control. Nothing in the game decides for it today, because it does not exist: the GDD lists it as *Designed*. It replaces no current behaviour, and the goblin stays as it is.

**Where in the game: a new desert stretch, played after Level 1.** I chose this on 2026-12-07 over putting scorpions in Level 1. My GDD puts the scorpions in Level 3's desert (S-04; section 7, Level 3, part 2), so this stretch is the first piece of the final project's Level 3. Until Level 2 exists, the stretch is reached straight from Level 1's end card. The GDD's order, Level 1 → 2 → 3, stays the plan.

I rejected Level 1 for two reasons that Claude's inspection found:
- The earlier checks walk Rudy over most of Level 1. The route check runs from the waystone to the teleport circle with the enemies switched on (`game/tests/checks.gd:336`, `:400-402`).
- `checks.gd:1567` treats every child of `Level1/Enemies` as a `Goblin`.

**The stretch** (greybox, about 5,100 px; Claude proposed it, and I accepted the layout on 2026-12-07).
- It is `game/content/dunes/dunes.tscn`: sand-coloured rectangles over a plain sky.
- It has the same nodes Main uses in Level 1 (`StartPoint`, `Ground`, `Hazards`, `Enemies`, `SwordPickup`, `Waystone`, `Portal`, `Bounds`), so Main runs it the same way.
- Its scorpions live under its own `Enemies`. Main's reset after a death (`game/app/main.gd:129-130`) then covers them, and `checks.gd:1567` never sees them, because it looks only at Level 1.

The layout, left to right:

| x (px) | What is there | Scenario |
|---|---|---|
| 300 | the start | |
| 1,300 | scorpion A on open sand | S1 |
| 2,000 | the sword pickup | |
| 2,300 | the waystone, so a fall in the gap brings Rudy back here once it is lit | |
| 2,900 and 3,200 | scorpions B and C, with different seeds | S3 |
| 3,850 | scorpion D, 250 px before a gap | S2 |
| 4,100 to 4,300 | the gap | S2 |
| 4,800 | the teleport circle | |

The spacing keeps each scenario apart. No scorpion is within its 250 px sense radius of a respawn point, and D wakes only once Rudy is past C (it needs him beyond x = 3,600).

Rudy meets A before the sword, so a stomp (or running past) is the only answer. B, C and D can be cut once he has it (S4).

**How the player gets there** (Claude proposed it, and I accepted it on 2026-12-07).
- Level 1's end card keeps "Press Enter to play again", and Enter still plays Level 1 again. That is what `checks.gd:425` asserts, and it does not change.
- A new line under it says "Press → to go on to the dunes". A new input action, `go_on` (→ and D), is read only while the end card shows. It starts the stretch in play: no title, full hearts, no gear.
- Inside the stretch the level flow is Main's own. A fall or a defeat sends Rudy back to its start or its lit waystone, with every scorpion back where it started. Its teleport circle shows the end card, where Enter plays the stretch again.

**What this costs.** Main runs only Level 1 today: `main.gd:57-63` hard-codes `$Level1` and its waystone, portal and pickup. Main has to be told which level to run, with Level 1 as the default, so that every earlier check sees the same game. Step 2's plan proposes the smallest way to do that. Checks R13 and R14 test the change, and the baseline rerun of `checks.tscn` (141 PASS) shows it left Level 1 alone.

**Built into Godot?** No (answer 1, section 9).

## 2. The learner — *mine*

*Written by me in Chinese on 2026-12-10. The English is Claude Code's translation; the Chinese original below it is the authority.*

This tutorial is for classmates who have finished the first seven assignments of CSYE 7270 and are writing game AI for an NPC for the first time.

The learners can already:
- open and run a Godot 4 2D project;
- read and write basic GDScript;
- work with nodes, scenes, signals, collision and `_physics_process()`;
- run existing tests and read their PASS and FAIL output.

They have also worked with a player character's states and animation.

What they have to learn is how to make a character with no player input make its own decisions. With the sand scorpion as the example, on every physics tick they read Rudy's distance and the ground ahead, decide from the current state whether to switch, and then move or stop. The tutorial practises three things that are easy to confuse:
- on which tick a state change happens;
- why entering and leaving the chase use different distances;
- how an `Area2D` enemy knows there is a gap ahead.

<details><summary>Original (Chinese)</summary>

这份教程面向已经完成 CSYE 7270 前七次作业、第一次为 NPC 编写游戏 AI 的同学。

学习者已经会打开和运行 Godot 4 的 2D 项目，能读写基本的 GDScript，熟悉节点、场景、信号、碰撞和 _physics_process()。他们也接触过玩家角色的状态与动画，能运行已有的测试并阅读 PASS 和 FAIL 输出。

他们要学的是如何让一个没有玩家输入的角色自己做决定。以沙蝎为例，他们会在每个物理 tick 读取 Rudy 的距离和前方地面，依据当前状态决定是否切换，再执行移动或停下。教程会重点练习三个容易混淆的地方：状态切换发生在哪个 tick、进入与退出追击为什么用不同的距离，以及 Area2D 敌人怎么知道前方有缺口。

</details>

## 3. Learning objectives — *mine*

*Written by me in Chinese on 2026-12-10. The English is Claude Code's translation; the Chinese original below it is the authority.*

| ID | After the tutorial, the learner can… | Exercise | Check (file in `teach/*/tests/`) |
|---|---|---|---|
| O1 | implement the scorpion's state changes from buried to emerging and then to chasing, from the distance, the player's mode and the physics tick. | E1 · Wake and emerge | `test_e1_emerge.tscn` |
| O2 | implement chasing and giving up the chase with a 250 px wake radius, a 450 px lose radius and a timer for continuous time out of range. | E2 · Chase and give up | `test_e2_give_up.tscn` |
| O3 | use a ground-ahead probe so that a chasing scorpion keeps moving on flat ground and stops before a gap. | E3 · Stop before the gap | `test_e3_ledge.tscn` |

<details><summary>Original (Chinese)</summary>

| 编号 | 完成教程后，学习者能够…… | 对应练习 | 对应检查（位于 teach/*/tests/） |
|---|---|---|---|
| O1 | 按照距离、玩家模式和物理 tick 实现沙蝎从埋伏到现身、再到追击的状态转换。 | E1 · 唤醒与现身 | test_e1_emerge.tscn |
| O2 | 用 250 px 的唤醒半径、450 px 的脱离半径和连续超距计时实现追击与放弃追击。 | E2 · 追击与放弃 | test_e2_give_up.tscn |
| O3 | 用前方地面探测让追击中的沙蝎在平地上继续移动，在缺口前停住。 | E3 · 缺口前停步 | test_e3_ledge.tscn |

</details>

## 4. The implementation specification

### 4.1 The machine (proposed)

The states are `BURIED → EMERGING → CHASING → BURROWING → BURIED`, plus `DEFEATED`. The GDD names the first three (S-04). BURROWING and DEFEATED are proposed.

```mermaid
stateDiagram-v2
    [*] --> BURIED
    BURIED --> EMERGING: Rudy within 250 px
    EMERGING --> CHASING: 0.4 s passed
    CHASING --> BURROWING: Rudy beyond 450 px for the give-up time
    BURROWING --> BURIED: 0.4 s passed
    CHASING --> DEFEATED: stomped, or cut by the sword
    DEFEATED --> [*]
```

**Shape (proposed).**
- One script, `game/content/scorpion/scorpion.gd`, an `Area2D` like the goblin. Its state is an `enum` with a read-only `state` property, so tests and the debug view read it and nothing else writes it.
- One `_decide()` holds every transition, and one `_enter(state)` sets what each state starts with (timer, `monitorable`, frame).
- An exported `start_state`, BURIED by default, lets the E2 and E3 teaching scenes start a scorpion in CHASING (section 6). Only a scene file sets it, never a test, and every scorpion in the game starts BURIED.
- Rudy is reached through his public API, as the goblin does: it reads his position and `mode`, and calls `take_hit()` and `bounce()`. It never sets his state, position or hearts.
- The art is greybox shapes for now (a ripple line, a body, a squash). Generated art can come in the final project under Assignment 2's rules.

### 4.2 Observable rules

All values are at 60 physics ticks/s. "Rudy within d" means the distance from the scorpion's origin to Rudy's origin, both at the feet.

| ID | Rule | Values |
|---|---|---|
| R1 | A buried scorpion is harmless and cannot be hurt. Rudy touching its spot takes no hit, and a stomp or a cut does nothing. Its ripple shows where it is | — |
| R2 | BURIED → EMERGING on the first tick that Rudy is within the sense radius while he is in play (`Rudy.Mode.PLAY` or `HURT`). It never wakes while the title shows | 250 px *GDD* |
| R3 | EMERGING is the tell. It lasts a fixed time, harmless and untouchable, then becomes CHASING | 0.4 s, 24 ticks *proposed* |
| R4 | In CHASING it faces Rudy and moves along x toward him at a set speed, slower than his run so he can escape. Touching it costs Rudy a hit, as the goblin does. A stomp from above defeats it and bounces him; one live sword cut defeats it (GDD: stomp "yes, once it is out"; sword 1) | 260 px/s *proposed*; Rudy runs 560 |
| R5 | It never leaves the ground: at a ledge it stops and waits, facing Rudy | front within 10 px of the edge *proposed* |
| R6 | Hysteresis: while Rudy is farther than the sense radius but within the lose radius, a chase goes on with no state change | lose 450 px *proposed* |
| R7 | CHASING → BURROWING once Rudy has stayed beyond the lose radius for the give-up time. Coming back within 450 px resets that timer. The time is drawn each time from the scorpion's own `RandomNumberGenerator`, seeded from an exported `rng_seed`, so two scorpions do not burrow in step | 1.0 s + 0–0.5 s *proposed* |
| R8 | BURROWING lasts a fixed time, harmless and untouchable, then becomes BURIED where it is. From there R2 applies again | 0.4 s *proposed* |
| R9 | DEFEATED: squashed for 0.4 s, then hidden. It ignores every later hit, and a stomp plays one stomp sound, as the goblin's does | 0.4 s, like `goblin.gd:25` |
| R10 | After any death, every scorpion is back where it started: alive, BURIED, with its RNG reseeded (GDD S-04, M-11) | — |
| R11 | While the game is paused, nothing about it advances | — |
| R12 | Debug view: the input action `toggle_ai_debug` shows or hides every scorpion's state name, its 250 px and 450 px circles, a line to Rudy while chasing, the give-up countdown, and the ground-ahead probe with its hit or miss (learner challenge 4 relies on it). It is off at start, and turning it on changes no decision. The teaching projects carry the same view | F3 *proposed*; F1 and F9 are taken |
| R13 | On Level 1's end card, Enter still plays Level 1 again, and `go_on` starts the desert stretch in play: full hearts, no gear, every scorpion BURIED. `go_on` does nothing anywhere else: in play (where D also runs), on the title, or on the stretch's own end card | → and D (proposed by Claude, accepted by me on 2026-12-07) |
| R14 | The stretch runs Main's level flow: a fall or a defeat brings Rudy back to its start or its lit waystone, and its teleport circle shows the end card, where Enter plays the stretch again | — |

**Scenarios** (the assignment asks for "more than one"). All four are in the desert stretch (the layout is in section 1), and each also becomes one scene in `teach/solution/`:
- S1, flat ground: emerge, chase, give up, burrow.
- S2, a ledge: the chase stops at the edge while Rudy jumps the gap.
- S3, two scorpions with different seeds: they burrow at different ticks.
- S4, with the sword and without it: a cut, then a stomp.

### 4.3 Boundaries

These stay unchanged, as the assignment requires: player movement, collision, input, the game-state authority from Assignment 7 (`rudy.gd` alone decides Rudy's state, and `Look/AnimationPlayer` alone writes his look; `CLAUDE.md`, "One authority"), the effects and animations, the shaders (mine, hand-written), `scripts/run-test.sh` except for the project path the assignment adds, and every earlier test. Earlier tests keep their counts with 0 FAIL:

- clips 51
- states 99
- edges 108 at 60 fps and 66 at 30 fps
- pin 20
- checks 141
- invulnerable tint 15 at each of three rates
- slash sparks 108 + 14
- run dust 61 + 14

These are the counts in `CLAUDE.md`. They are rerun here as the baseline before any change.

**Known touch points.** Step 2's plan must name these and keep each one minimal:
- **The sword.** Rudy's slash defeats only a `Goblin` (`game/content/rudy/rudy.gd:252-253`). Letting it cut a scorpion changes that one test. It is the only edit to Rudy's script, and the pin, states and edges tests must keep their counts.
- **Main runs one level, Level 1** (`game/app/main.gd:57-63`). It has to be told which level to run, with Level 1 as the default. Its level states (TITLE → PLAYING ⇄ DYING → COMPLETE) and its reset after a death (`main.gd:129-130`) stay as they are, and the reset covers the scorpions because they sit under the stretch's own `Enemies`.
- **The end card** gains one line for `go_on`. Its title, its hint ("Press Enter to play again") and Enter's effect stay unchanged.
- **The input map** gains two actions, `toggle_ai_debug` and `go_on`. No existing action changes.

### 4.4 Evidence split

**Headless tests.** They live in `game/tests/test_scorpion_*.tscn` (scenes, because the `Sfx` autoload rules out `--script` for anything that loads Rudy; `CLAUDE.md`, "Tests").
- Each one runs the real game loop at `--fixed-fps 60`.
- Rudy moves only through input: `Input.parse_input_event` on the existing D, A, Space and J keys.
- Each scorpion's `rng_seed` is fixed, and so are the spawn positions. Placing Rudy is allowed only as a fixture, and the test prints that it is one.
- Tests read only `state`, positions, Rudy's hearts and gear, and `Sfx` counts. They never call `_decide()` and never set `state`.

| Rule | Evidence | How |
|---|---|---|
| R1 | headless | In play Rudy wakes it before he can reach it. So the test opens the stretch with Main's title up (a fixture: in the game the title shows only over Level 1) and places Rudy on its spot: no hit and no wake while he waits, and R2 fires on the first tick of play |
| R2 | headless | Rudy walks toward it; the tick he first comes within 250 px and the tick the state turns EMERGING are the same tick or the next |
| R3 | headless + eyes | 24 ticks of EMERGING, no hit inside them; whether the tell reads in time is a human check |
| R4 | headless + eyes | its x moves toward Rudy at 260 px/s ± 1 px/tick; a touch costs one heart or the gear; stomp and cut each defeat it; whether it is fair to escape is a human check |
| R5 | headless | S2: its x never passes the ledge and its y never leaves the ground line while Rudy jumps the gap |
| R6 | headless | Rudy parked between 250 and 450 px for 2 s during a chase: zero state changes |
| R7 | headless | Rudy runs out to more than 450 px: BURROWING after exactly the tick the seed gives, the same in three fresh processes; S3: two seeds, two different ticks; coming back resets the timer |
| R8 | headless | 24 ticks of BURROWING, then BURIED at the same x |
| R9 | headless | after the defeat, a second stomp or cut changes nothing; one stomp sound |
| R10 | headless | a death after a chase: every scorpion is at its start, BURIED, and the R7 tick repeats |
| R11 | headless | Esc pauses: state and position frozen for 60 ticks |
| R12 | headless + eyes | the rule tests pass with the view on and off; whether the drawn state matches what the scorpion does is a human check in play |
| R13 | headless | from Level 1's end card: Enter emits one restart (as `checks.gd:425` counts) and leaves Level 1 running; `go_on` loads the stretch with 3 hearts, no gear and four BURIED scorpions; D held and pressed during play changes no level |
| R14 | headless | a defeat before the waystone brings Rudy back to the start; a fall in the gap brings him back to the waystone, which he lit on the way; the circle shows the end card; Enter plays the stretch again |

Human checks only: whether the ripple and the emerge read as a tell (GDD P2), whether a chase is fair and escapable, whether the debug view shows the decisions the tests assert, and whether every boundary holds in play.

### 4.5 Budget

- **Target and maximum.** 60 fps, a 16.67 ms frame. The design allows at most **8 scorpions in one level** (*proposed*; the GDD gives no count for Level 3).
- **Budget.** At most **0.05 ms of CPU per scorpion per frame, at 8 scorpions all CHASING**, the worst case. That is at most 0.4 ms in all, 2.4 % of a frame.
- **Method.** The Assignment 6 cost-script method, as the assignment specifies:
  1. an empty-scene baseline;
  2. 60 warm-up frames, then 300 timed frames;
  3. three repeats, each in a fresh process, all at `--fixed-fps 60`;
  4. 8 scorpions with the debug view off;
  5. on the Apple M3.

## 5. Layout and commands (proposed)

New in this folder:
- `game/content/scorpion/`, the scorpion, and `game/content/dunes/`, the desert stretch, with their tests in `game/tests/`;
- `teach/solution/` and `teach/starter/`, two standalone Godot projects, each with its own `tests/`;
- `teach/TUTORIAL.md` (mine), `teach/DEBUGGING.md`, `teach/REPORT.md` and a licence for `teach/`.

**The teaching projects** (proposed).
- Each holds only what the technique needs: greybox shapes, the scorpion, one scene per scenario, and the three checks in its `tests/`.
- Rudy's generated art is not shared with a learner. Instead, a greybox stand-in for Rudy moves on the game's keys and has the game's modes.
- E1's scene opens on a title line, with the stand-in waiting until Enter, as in the game. That is the "title screen" in E1's check; I confirmed this reading on 2026-12-10.

The wrapper has the assignment's `GODOT_PROJECT` (default `game`) and keeps Assignment 7's additions: `.tscn` tests, the `$GODOT` lookup, and failing on resource-load lines (`3eaded29`). Logs are named `logs/<project>_<test>_<fps>fps.log`.

```bash
scripts/run-test.sh test_scorpion_rules.tscn 60
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60   # and test_e2_give_up, test_e3_ledge
GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60
```

The scorpion decides and moves in `_physics_process`, once per physics tick, like the goblin and Rudy. Using no navigation server avoids the first-path timing trap that module 14 describes.

## 6. The exercise plan — *mine*

*Written by me in Chinese on 2026-12-10. The English is Claude Code's translation; the Chinese original below it is the authority.*

Both teaching projects use the same check files. Every check observes the scorpion's behaviour through the scene's physics loop. On the starter it is expected to trigger that exercise's behaviour assertion, and on the solution to pass. E2 and E3 use separate teaching scenes that start in CHASING, so a learner can run those two checks on their own.

**E1 · Wake and emerge (O1)**
- *The starter provides* the scorpion scene, the state enum, the read-only `state`, the distance sensing, and runnable placeholder logic for the state changes. The scorpion starts in BURIED.
- *The learner writes* the wake condition and the emerge timing. When Rudy is in a game mode that can wake it and is no more than 250 px away, the scorpion enters EMERGING. After 24 physics ticks it enters CHASING.
- *The check asserts* three things. While Rudy approaches on the title screen, the scorpion stays BURIED. Once play starts, it switches to EMERGING on the first tick it senses Rudy within range. It enters CHASING after the specified 24 ticks.
- *Typical failure message:* "Rudy is within 250 px, but the scorpion is still BURIED. Check whether the player's mode and the wake distance are judged in the same physics tick."

**E2 · Chase and give up (O2)**
- *The starter provides* the chase scene, the distance readout, the fixed-seed random number generator, and a runnable framework for the chasing and burrowing states.
- *The learner writes* the condition for giving up the chase:
  - A scorpion that has started chasing keeps chasing between 250 and 450 px.
  - Once Rudy is beyond 450 px, time starts accumulating. It resets to zero when he comes back within 450 px.
  - Only when he has been out of range continuously for this time's give-up duration does the scorpion enter BURROWING.
- *The check asserts* three things, and records the actual distance at each stage:
  - When Rudy stays between 250 and 450 px for 2 seconds, the scorpion keeps chasing.
  - When Rudy briefly goes beyond 450 px, comes back and goes out again, the second time is counted from zero.
  - When he stays out of range, the scorpion enters BURROWING on the tick the current seed predicts.
- *Typical failure message:* "Rudy came back within 450 px and left again, and the scorpion entered BURROWING early. Check whether the out-of-range timer is reset to zero when he comes back within range."
- *Which assertion fails on the starter as given* (added 2026-12-10): the first two pass. The third fails when the continuous time out of range reaches the tick the seed predicts, because the scorpion is still in `CHASING`.
- *Which assertion fails when the timer is not reset to zero* (added 2026-12-10): the second.

**E3 · Stop before the gap (O3)**
- *The starter provides* a flat-ground scene and a gap scene, the basic chase movement, and a placeholder ground-probe function that always returns "there is ground ahead".
- *The learner writes* a probe for the ground just ahead of the feet, in the direction of the chase, and uses its result for the horizontal move. With ground ahead, the scorpion keeps chasing. When Rudy jumps over the gap, the scorpion stays at the edge, still facing Rudy.
- *The check asserts* two things. On flat ground the scorpion moves toward Rudy. In the gap scene, after Rudy jumps to the far side, the scorpion stops within the specified range of the edge: its horizontal position does not pass the edge, and its height stays on the ground line.
- *Typical failure message:* "The scorpion chased past the edge of the gap. Check whether the ray probes in front of the character, and whether its result is read before this tick's horizontal move is applied."

<details><summary>Original (Chinese)</summary>

两套教学项目使用相同的检查文件。每项检查都通过场景的物理循环观察沙蝎行为，预期在 starter 上触发该练习的行为断言，在 solution 上通过。E2 和 E3 使用从 CHASING 开始的独立教学场景，便于学习者单独运行这两项检查。

E1 · 唤醒与现身（O1）
- 起始项目提供沙蝎场景、状态枚举、只读的 state、距离感知和可运行的状态转换占位逻辑。沙蝎初始处于 BURIED。
- 学习者编写唤醒条件和现身计时。Rudy 进入可触发的游戏模式且距离不超过 250 px 时，沙蝎进入 EMERGING，持续 24 个物理 tick 后进入 CHASING。
- 检查断言标题画面中靠近沙蝎时，它保持 BURIED。进入游玩后，它在首次感知到 Rudy 进入范围时切到 EMERGING，并在规定的 24 个 tick 后进入 CHASING。
- 典型失败提示：Rudy 已进入 250 px，沙蝎仍处于 BURIED。检查玩家模式和唤醒距离是否在同一个物理 tick 中判断。

E2 · 追击与放弃（O2）
- 起始项目提供追击场景、距离读数、固定种子的随机数生成器，以及可运行的追击和钻回沙中状态框架。
- 学习者编写放弃追击的条件。已经开始追击的沙蝎在 250–450 px 之间会继续追击。Rudy 超过 450 px 后开始累计时间，回到 450 px 以内时清零。只有连续超距达到本次放弃时长，沙蝎才进入 BURROWING。
- 检查断言Rudy 在 250–450 px 之间停留 2 秒时，沙蝎持续追击。Rudy 短暂越过 450 px、返回后再出去时，第二次从零计时。持续超距时，沙蝎在当前种子所对应的预期 tick 进入 BURROWING。检查会记录各阶段的实际距离。
- 典型失败提示：Rudy 返回 450 px 以内后再次离开，沙蝎提前进入 BURROWING。检查回到范围内时是否清零了超距计时。
- Starter 原样运行时，前两条断言通过。第三条在连续超距达到该种子对应的预期 tick 时失败，因为沙蝎仍处于 `CHASING`。
- 计时未清零时，第二条断言失败。

E3 · 缺口前停步（O3）
- 起始项目提供平地和缺口场景、基础追击移动，以及一个默认返回“前方有地面”的地面探测占位函数。
- 学习者编写沿追击方向探测脚前地面，并把探测结果用于水平移动。前方有地面时继续追击。Rudy 跳过缺口时，沙蝎留在边缘，保持朝向 Rudy。
- 检查断言平地上的沙蝎会向 Rudy 移动。缺口场景中，Rudy 跳到对岸后，沙蝎停在边缘的规定范围内，水平位置未越过边缘，高度保持在地面线上。
- 典型失败提示：沙蝎追过了缺口边缘。检查射线是否探测到角色前方，并在应用本 tick 的水平位移前读取结果。

</details>

## 7. Predicted learner challenges — *mine*

*Written by me in Chinese on 2026-12-10. The English is Claude Code's translation; the Chinese original below it is the authority.*

1. **Emerging off by one tick.** A learner may initialise the timer on the tick that enters EMERGING and also take one step off it, so the scorpion starts chasing one tick early. I will watch whether they can tell from the check output on which tick it entered emerging and on which it entered chasing.
2. **Remembering only the 250 px distance.** A learner may use the wake condition to decide when to stop chasing as well. I will ask them to predict first what a buried scorpion and an already chasing scorpion each do when Rudy is at 350 px, and then check it in the scene.
3. **Adding up the two times out of range.** A learner may pause the timer when Rudy comes back and keep accumulating when he leaves again. I will watch whether, from the sequence "leave, come back, leave again", they can find in the check output at which step the timer should be reset to zero.
4. **The ground probe placed too far back.** A learner may put the ray right under the scorpion's body. Then, when the ground just ahead of its feet is already a gap, the ray still hits the ground under its body. I will watch whether they can use the debug view to point out where the probe should reach.

All of these are predictions, to be compared later with the tryout and with the walkthrough of the tutorial from a fresh clone.

<details><summary>Original (Chinese)</summary>

1. 现身时间差一个 tick。 学习者可能在进入 EMERGING 的同一个 tick 初始化计时又减去一格，导致沙蝎早一格开始追击。我会观察他们能否根据检查输出指出进入现身和进入追击分别发生在哪一格。
2. 只记住 250 px 这一个距离。 学习者可能把唤醒条件也用来判断何时停止追击。我会请他们先预测 Rudy 在 350 px 时，埋伏中的沙蝎和已经开始追击的沙蝎各会怎么做，再用场景验证。
3. 把两次超距的时间加起来。 学习者可能在 Rudy 回来时暂停计时，等他再次离开时接着累计。我会观察他们能否用“离开、回来、再离开”的顺序，从检查输出定位计时器该在哪一步清零。
4. 地面探测的位置太靠后。 学习者可能把射线放在沙蝎身体正下方，导致脚前已经是缺口时，射线仍能碰到身下的地面。我会观察他们能否用调试视图指出探测应该覆盖的位置。这些都是预测，之后会和试做及从全新克隆开始的教程走查对照。

</details>

## 8. Predicted failure cases in the implementation

| ID | Prediction | The check that catches it |
|---|---|---|
| F1 | The decision reads Rudy's position from the tick before he moves, or the test reads `state` before the scorpion's tick, so EMERGING lands one tick late or early | R2's tick comparison |
| F2 | One radius for both waking and giving up: a Rudy on the boundary flips it between CHASING and BURROWING (module 14's hysteresis case) | R6 |
| F3 | An `Area2D` has no gravity, so a chase over a gap walks on air | R5, in S2 |
| F4 | `monitorable` or the touch query is left on in BURIED, EMERGING or BURROWING, so a hidden scorpion hurts Rudy or can be stomped | R1, R3, R8 |
| F5 | The sword passes through it because `rudy.gd:253` tests `is Goblin` | R4's cut |
| F6 | Teaching Main a second level breaks Level 1: an `@onready` path or a signal still points at Level 1's waystone, portal or pickup, or the default level is no longer Level 1 | the baseline rerun of `checks.tscn` (141 PASS) and R14; the wrapper fails on any SCRIPT ERROR |
| F7 | The give-up timer is not reset when Rudy comes back within 450 px, so it burrows during a chase | R7's "coming back resets the timer" |
| F8 | `randomize()`, a shared global RNG, or no reseed on reset makes the give-up tick vary between runs | R7 run in three fresh processes, and R10 |
| F9 | The debug view's drawing reads or writes state in a way that changes a decision | R12, the rule tests with the view on and off |
| F10 | `go_on` shares D with `move_right`, so a press during play or on the title moves Rudy to the stretch mid-level | R13, D pressed and held during play |

## 9. Short answers

1. **Is it built into Godot?** No. Godot 4.7 has no state-machine node for game logic. `AnimationTree`'s state machine drives animation, and Assignment 7 chose not to use it. The behaviour-tree and state-machine addons module 14 names (LimboAI, Beehave) are not used. The whole machine is in my own code, so the tutorial shows all of it and there is nothing hidden underneath.
2. **On which clock does it decide, and what does that cost?** Every physics tick, 60 per second, in `_physics_process`, deciding and acting on the same tick. Per scorpion per tick the work is:
   - a distance comparison;
   - one shape query for touching Rudy, as the goblin does (`goblin.gd:57-58`);
   - one short ray for ground ahead while chasing.
   
   At 8 scorpions the budget is 0.4 ms (4.5). The measured cost replaces this estimate.
3. **What makes it deterministic enough to test?**
   - the time step pinned with `--fixed-fps 60`;
   - one `RandomNumberGenerator` per scorpion, seeded from its exported `rng_seed` and never `randomize()`d;
   - spawn positions fixed in the scene;
   - Rudy driven by input from a known start, with any placement printed as a fixture;
   - no navigation server, so no path arrives on a varying frame.
4. **Which objectives can a headless check verify, and which only a real learner?** *Mine.* *Written by me in Chinese on 2026-12-10. The English is Claude Code's translation; the Chinese original below it is the authority.*

   Headless checks can verify the code behaviour for O1, O2 and O3:
   - on which physics tick the scorpion wakes and starts chasing;
   - that the give-up timer resets when Rudy comes back within 450 px;
   - that the scorpion moves on flat ground and stops before a gap.

   A real learner's tryout can show whether they understand these rules, and whether they can use the check output to find a problem. For example, I will ask the classmate trying E2 to predict first what happens when Rudy stops at 350 px, and then to explain why the same distance gives different results in the buried and the chasing state. Whether the sand ripple and the emerging movement let a player notice the danger in time has to be judged by actually playing in a window.

   <details><summary>Original (Chinese)</summary>

   无头检查能验证 O1、O2、O3 的代码行为。它能记录沙蝎在哪个物理 tick 唤醒和开始追击，确认 Rudy 回到 450 px 以内时放弃计时会清零，也能检查沙蝎在平地上移动、在缺口前停住。

   真实学习者的试做能展示他们是否理解这些规则，以及能否用检查输出定位问题。例如，我会请试做 E2 的同学先预测 Rudy 停在 350 px 时会发生什么，再解释为什么同一个距离在埋伏和追击两种状态下会产生不同结果。沙面波纹和现身动作能否让人及时察觉危险，则需要在窗口中实际游玩判断。

   </details>

## Revision 2 — 2026-12-10, from the review of the Step 1 CLAUDE.md draft

*Claude Code wrote this revision at my request during the review; I approved it. Revision 1 above stays as it was committed (`d18faf00`).*

- **A line reference.** Section 1 ("What this costs") and section 4.3 ("Main runs one level") cite `game/app/main.gd:57-63` for Main's hard-coded `$Level1` and its waystone, portal and pickup. The lines are **`main.gd:58-64`**: line 57 is blank, and `@onready var _level: Node2D = $Level1` is line 58. The Step 1 session found it (`sessions/session-1-answer.md`), and Claude Code checked it against the file. Nothing else in those sections changes.
- **R12's key, now checked.** R12 proposed F3 for `toggle_ai_debug` because F1 and F9 are taken. A probe confirms it on Godot 4.7.2: `toggle_debug` is bound only to F1, no input action uses F3, and the only key read outside the input map is F9 (`evidence/claude-md-review-probe/README.md`, `logs/probe_claude_md_review.log:7`, `:13-16`). R12 itself does not change.

## Revision 3 — 2026-12-11, after my playtest of step 4a

*Claude Code drafted this revision at my request, from my playtest and my decision; I approved it. Revisions 1 and 2 above stay as committed.*

**What I saw.** On 2026-12-11 I played step 4a (`847bf5c8`) in a window. Scorpions B, C and D all chased Rudy to the gap's edge and stopped there on top of one another, and after I jumped back they kept moving together as one (my words are in `TEST-REPORT.md`, "Human check for 4a"). No rule kept scorpions apart: they share a speed, and R5 stops each one where its front reaches the edge, so they end at the same x. The give-up of 4b would not part them either, since each burrows where it is (R8).

**What I decided.** I proposed limiting each scorpion's range around where it starts. Claude proposed that it stop at the edge of that range and wait, as it does at a ledge, instead of turning and walking home, which would need a sixth state. I accepted that on 2026-12-11 ("按你的建议做"), with a radius of 300 px. Walking home can come in the final project.

**New rule.**

| ID | Rule | Values |
|---|---|---|
| R15 | Territory: a scorpion never chases beyond its territory, its start x ± the territory radius. At the edge of its territory it stops and waits in CHASING, facing Rudy, as at a ledge (R5); the give-up of R7 then applies as anywhere. Every scorpion's territory is its own | 300 px (proposed by Claude, accepted by me): more than the 250 px sense radius, so it can always reach the spot where it sensed Rudy, and less than the 450 px lose radius |

**Evidence for R15.**

| Rule | Evidence | How |
|---|---|---|
| R15 | headless + eyes | `test_scorpion_r15_territory.tscn`. (1) Rudy wakes A and runs left past A's territory: A never goes below x 1000, stops there, still CHASING and facing him, for 60 ticks. (2) Rudy, placed between B and C (a fixture), wakes both and runs right past C: B stops at 3200 and C at 3500, 300 px apart, each inside its own territory on every tick. In a window: my 4a case again, the run to the gap and the jump back |

**Tests this changes.** R4's part 1 ran R4.2 between R4.1 and R4.3: Rudy ran left about 200 px, and A followed him past x 1000. With A's territory ending at 1000, A never reaches him there, so R4.2 moves to a part of its own; no assertion changes. R14.6 is unchanged: A still defeats Rudy from its edge.

**A new predicted failure.**

| ID | Prediction | The check that catches it |
|---|---|---|
| F11 | The territory is checked against the position before the step, so a scorpion at its edge creeps past it by one step on every tick | R15: its x never leaves start ± 300 |

**What R15 does not do.** B's territory (2600 to 3200) and C's (2900 to 3500) overlap by 300 px. While Rudy is in that overlap, both can reach him and overlap there; they part as soon as he leaves it. Keeping scorpions apart everywhere would need a separation rule, which this revision does not add.

**R12.** The debug view (step 6) also draws each scorpion's territory.

**The teaching projects.** My learning objectives and exercises (sections 3 and 6) do not change: R15 is a rule of the game's scorpion. Whether the territory appears in `teach/`, for example as the tutorial's challenge, is mine to decide when I write the tutorial.

**Shape changes from step 4a**, accepted with its commit (`847bf5c8`; `TEST-REPORT.md`, "Differences from the plan"):
- `_enter()` does not set `monitorable`: an area query finds an area whether or not it is monitorable (`evidence/step-0-probe/README.md`, fact 3). What keeps a scorpion harmless and untouchable outside CHASING is its state.
- The scorpion senses a touch on every tick, and only CHASING acts on it, so a stomp, like every other transition, happens in `_decide()`.
- Its stomp margin is 4 px, not the goblin's 14. With 14, the hop of a knockback counted as a stomp on the 36 px scorpion (found by R14.6, checked by R4.6).
