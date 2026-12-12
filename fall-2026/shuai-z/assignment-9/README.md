# walker-rudy — a state machine for the sand scorpion, and how to teach it (Assignment 9)

CSYE 7270, Assignment 9: *Teach One Game-AI Technique: Explain, Show, Try*. By Shuai Zhang.

**How this README was made.** Claude Code (Claude Opus 5.5) drafted it on 2026-12-11 at my request, from this folder's files and commits. It is committed only after my review.

walker-rudy is my 2D side-scroller from Assignment 2: Rudy crosses Level 1, past spikes, goblins and a waystone checkpoint, to the teleport circle. This assignment adds one game-AI technique and teaches it, as [CHANGE-BRIEF.md](CHANGE-BRIEF.md) specifies:
- **the technique:** a finite state machine for the sand scorpion, an enemy the player does not control. Buried in the sand, it wakes when Rudy comes within 250 px, emerges, chases him, stops at gaps and at the edge of its territory, and gives up and burrows again when he stays away. It works in a new desert stretch, played after Level 1;
- **the teaching:** two standalone Godot projects, `teach/starter/` and `teach/solution/`, three exercises with headless checks, my tutorial, a debugging guide built from failures that happened, and a report.

| | |
|---|---|
| Starting point | Tag `a8`. `game/` is `../assignment-7/game/` as committed there, copied with `git archive` (`d0b12ee0`, 197 files). The game itself started in Assignment 2 from an empty repository, with no starter code or art. No change of game since Assignment 2 |
| Godot | 4.7.2.stable.official.ed1daf0bf, GL Compatibility renderer, 60 physics ticks per second |
| Machine | macOS 15.1, Apple M3. Not tested on any other system |
| Branch | `shuai-z/assignment-9`; the submission will be tagged `a9` |
| Film | [`claude-liam-walker-rudy-scorpion.mp4`](https://drive.google.com/file/d/1JPDO0TV3PDrcAlI9N3JmzO0v8r8PqreS/view?usp=drive_link) on Google Drive, the course media storage (not in git). 11 min 56 s, 3840 × 2160, H.264, 30 fps, 132 MB. SHA-256 `a88de2a11efd054c06948b518adb9aef13b6302f7f170d033dba733fbef2d298`. It shows the source at `98906be9`. Nothing the game runs has changed since `5754d322`; only the cost script and its arena were added to `game/tests/` after it, at `cb462ddb`. Its records are in [youtube/claude-liam-walker-rudy-scorpion/](youtube/claude-liam-walker-rudy-scorpion/README.md) |

## Run it

From this folder, import the project once in a fresh clone, then run it. Or open `game/project.godot` in Godot 4.7.2 and run it (F5; ⌘B on a Mac).

```bash
godot --headless --path game --import
```

```bash
godot --path game
```

**To reach the desert stretch:** press Enter on the title, cross Level 1 to the teleport circle (x 7200), and on the end card press → or D. Enter there plays Level 1 again, as before.

## Controls

- A/D or ←/→ move. Space, W or ↑ jump. J or X slash, once Rudy has the sword.
- Enter starts play on the title, and plays the level again on the end card.
- → or D on Level 1's end card goes on to the desert stretch (`go_on`). It does nothing anywhere else.
- **F3 shows and hides the scorpions' debug view** (`toggle_ai_debug`). It is off at start and works while paused. On a Mac keyboard F3 may open Mission Control: press fn+F3, or turn on "Use F1, F2, etc. keys as standard function keys" in System Settings.
- Esc pauses and resumes. M mutes the music and N the sound effects. F1 shows the game's debug line, and F9 turns vsync off and on.

## The desert stretch

Greybox, about 5,100 px (`game/content/dunes/dunes.tscn`). A sand ripple marks each buried scorpion.

| x (px) | What is there |
|---|---|
| 300 | the start |
| 1300 | scorpion A, on open sand, before the sword: stomp it once it is out, or run past |
| 2000 | the sword pickup |
| 2300 | the waystone |
| 2900, 3200 | scorpions B and C, with different seeds, so they give up at different times |
| 3850 | scorpion D, before the gap |
| 4100–4300 | the gap: a chasing scorpion stops at its edge |
| 4800 | the teleport circle |

Each scorpion chases only within 300 px of where it started. A stomp from above defeats a chasing scorpion; so does one sword cut. Touching one any other way costs Rudy a heart, or the sword. A buried, emerging or burrowing scorpion is harmless and cannot be hurt.

**The debug view (F3)** shows, around each scorpion: its state, with the tick count for EMERGING and BURROWING (1/24 to 24/24); Rudy's distance and whether he is in play; the 250 px wake circle and the 450 px lose circle; its territory, as a bar under the ground; and while it chases, a line to Rudy, the give-up count and this tick's ground ray, green over ground and red over a gap.

## Tests

Run every test through the wrapper, from this folder. `GODOT_PROJECT` picks the project (default `game`):

```bash
[GODOT_PROJECT=<project>] scripts/run-test.sh <test-file in <project>/tests/> <fps|realtime> [timeout-seconds]
```

It writes `logs/<project folder>_<test>_<fps>fps.log`, and fails on `SHADER ERROR`, `SCRIPT ERROR`, resource-load lines and `couldn't resolve track`, whatever Godot's exit code. Every result, mutation and human check is in [TEST-REPORT.md](TEST-REPORT.md).

**The game,** every test at 60 fps unless shown, all PASS with 0 FAIL:

| Tests | Result |
|---|---|
| The earlier tests, the baseline | clips 51, states 99, edges 108 (and 66 at 30 fps), pin 20, checks 141, invulnerable tint 15 at 30, 60 and 144, slash sparks 108 + 14, run dust 61 (also realtime) + 14: the same counts as before this assignment |
| The pins, written before the change | `test_input_map_pin.gd` 4 (P1–P4), `test_level_flow_pin.tscn` 5 (L1–L5) |
| The scorpion's rules, R1–R15 | `test_scorpion_r01_buried.tscn` to `test_scorpion_r15_territory.tscn`: 57 assertions in 15 tests |
| The cost | `cost_scorpions.gd`, run as `scripts/run-test.sh cost_scorpions.gd 60 300`: about 0.0043 ms per scorpion per frame with 8 scorpions chasing, against a budget of 0.05 ms |

**The teaching projects.** Import each once in a fresh clone (`godot --headless --path teach/solution --import`, likewise `teach/starter`), then:

```bash
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60
```

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60
```

Likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`. On the solution each passes 3 of 3. On the starter each fails on an assertion, with a hint: E1 fails 2, E2 fails 1, E3 fails 2.

## The teaching package

Start with [teach/TUTORIAL.md](teach/TUTORIAL.md). A learner's clone needs only `teach/` and `scripts/`; the tutorial gives the commands.

| File | What it is |
|---|---|
| [teach/TUTORIAL.md](teach/TUTORIAL.md) | My tutorial: how the scorpion decides, exercises E1–E3 with the command for each check, and a challenge. Seven notes in it, each labelled, are Claude Code's |
| `teach/starter/`, `teach/solution/` | The two projects. They differ only in `scorpion/scorpion.gd` and the project's name |
| [teach/DEBUGGING.md](teach/DEBUGGING.md) | Failures that happened, each with its symptom, the output that showed it and the fix; what the checks print for wrong answers written on purpose; what my walkthrough and the tryout found |
| [teach/REPORT.md](teach/REPORT.md) | The learner, the objectives and the progression; the implementation, its cost and limits; my predicted learner challenges beside what happened |
| [teach/LICENSE](teach/LICENSE) | MIT, for everything in `teach/` |

## What this assignment added

| What | Where |
|---|---|
| The scorpion: its state machine and its debug view | `game/content/scorpion/` |
| The desert stretch | `game/content/dunes/dunes.tscn` |
| Main runs Level 1 or the level `Main.level_path` names; `go_on` on Level 1's end card; the card's new line | `game/app/main.gd`, `game/ui/hud.gd`, `hud.tscn` |
| Two input actions, `toggle_ai_debug` (F3) and `go_on` (→, D) | `game/project.godot` |
| The sword cuts a chasing scorpion: one `elif`, the only edit to Rudy | `game/content/rudy/rudy.gd:256-257` |
| The pins, the rule tests and their shared base, the cost script and its arena | `game/tests/` |
| The wrapper's project path | `scripts/run-test.sh` |
| The teaching projects and documents | `teach/` |
| The probes, the mutations and the cost runs | `evidence/` |
| The film's script, beat sheet, coverage, captures' records, fact check and review (the MP4 is on Google Drive) | `youtube/claude-liam-walker-rudy-scorpion/` |

## Known limitations

- **Scorpions can still overlap.** Each one's territory keeps it within 300 px of its start, but B's and C's overlap between x 2900 and 3200. While Rudy is there, both can reach him and overlap. No separation rule.
- **At its territory's edge a scorpion waits; it does not walk home.** Walking home would need another state.
- **It lives on one ground line.** It moves along x at a fixed height and stops where its ray finds a gap: it cannot fall, climb or follow a slope.
- **The cost was measured only** on the Apple M3, headless, without drawing, and up to 8 scorpions.
- **One rule cannot happen in play.** Rudy wakes a buried scorpion before he can reach it, so "a buried scorpion cannot be stomped or cut" is tested with the title shown over the stretch, a printed fixture.
- **Greybox art.** The scorpion and the stretch are shapes. The sword's cut box reaches above the body, so its top front is empty air in the drawing.
- **Enter on Level 1's end card plays Level 1 again.** I would rather it went on to the next level; that is left for the final project.
- **The human checks have limits.** I played the game several times in a window and found no problem, but did not record which scenarios each run covered. The tryout covered one exercise, E1, so what [teach/REPORT.md](teach/REPORT.md) says about E2, E3 and the challenge is predicted.

## Files

- [CHANGE-BRIEF.md](CHANGE-BRIEF.md): the technique, the learner, the objectives, the specification and the predictions, committed before the first prompt, with Revisions 2 and 3.
- [CLAUDE.md](CLAUDE.md): the agent's project facts; Step 1's draft and my review committed apart.
- [TEST-REPORT.md](TEST-REPORT.md): every check of "Use It", the walkthrough and the tryout.
- [FRICTIONAL.md](FRICTIONAL.md): the dated log of what was tried, what happened, and who did what.
- [SOURCES.md](SOURCES.md): credits, tools, and the human and AI contributions.
- `sessions/`: the two `claude -p` prompts, their answers and my decision on the plan. `sessions/transcripts/` holds each session's stream, all three under 1 MB and so in full, redacted by `tools/redact_transcripts.py`: local paths and session IDs replaced, the machine's set-up and rate-limit events dropped. The raw streams stay on my machine.
- `evidence/`: the probes behind the brief and `CLAUDE.md`, every mutation, and the cost runs, each folder with a README.
- `logs/`: the latest log of every test, from the game, the starter and the solution.
- `youtube/claude-liam-walker-rudy-scorpion/`: the film's records: its README (what it shows, where each requirement is, the source revision and the SHA-256), the beat sheet, script and prompts, `coverage.json`, the capture drivers and logs, `FACTCHECK.md`, `SOURCES.md`, and `_qc/` (the gates' report, the defect log and the review). The MP4 is not in git.
