# FACTCHECK — The Sand Scorpion's State Machine.

Every factual claim the narration makes, with its source and how it was checked. "Asserted" means a line of `tools/make_sheet.py`, `tools/make_stills.py` or `tools/make_coverage.py` fails the build if the claim stops being true. Checked by Claude Code on 2026-12-11, at `98906be9`.

## Sources outside the repository

| ID | Claim (as narrated or shown) | Source | Verdict |
|---|---|---|---|
| X1 | Orkin writes that nearly every game with any AI uses some form of FSM | J. Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", GDC 2006, p. 1: "Nearly every game that exhibits any A.I. at all uses some form of an FSM to control character behavior" | Verified: Claude read the PDF's text (mirror at pages.cs.wisc.edu) |
| X2 | F.E.A.R.'s FSM had only three states: Goto, Animate, UseSmartObject | Orkin, p. 1 ("only three states") and p. 2 ("The three states in our state machine are Goto, Animate, and UseSmartObject") | Verified, same read |
| X3 | The logic of when to switch moved out of the machine, into a planner | Orkin, p. 3: "We decided to move that logic into a planning system, rather than embedding it in the FSM" | Verified, same read |
| X4 | In an earlier game, adding one late behaviour meant revisiting the state machine inside every goal | Orkin, p. 10: late in NOLF2, turning on lights in dark rooms "required us to revisit the state machine inside every goal" | Verified, same read. The narration says "an earlier game", not which |
| X5 | Isla describes Halo 2's AI as a hierarchical state machine or behaviour tree | D. Isla, "Handling Complexity in the Halo 2 AI", GDC 2005 (Game Developer, 2005-03-11), section "Behavior": "a hierarchical finite state machine (HFSM) or a behavior tree, or even more specifically, a behavior DAG" | Verified: read by a web-fetch subagent, verbatim |
| X6 | Of the order of fifty behaviours | Isla, "Behavior": "on the order of 50 different behaviors" | Verified, same read |
| X7 | An AI's knowledge needs a container, ideally one that addresses scalability, modularity and transparency (a goal Isla states for the architecture, not a property claimed for Halo 2) | Isla, "The Brute Force Approach to Common Sense": "we need an appropriate container to put it all in, hopefully a container that addresses the perennial large-system-design concerns of scalability, modularity, transparency" | Verified, same read. Reworded after the independent check (`_qc/DEFECTS.md`, row 10): the first wording, "built for", claimed more than "hopefully" |
| X8 | "Naming states is cheap; the rules between them are the work" | — | The film's own reading, labelled so on the card ("The film's reading, not the sources' words") |
| X9 | Pac-Man was considered and **dropped**: the Programmers at Work interview (Lammers, 1986) is no longer readable at its live URL (only an excerpt and a book link), and the archived copy could not be fetched in this session, so its wording could not be checked again | — | Not used in the film |

## The game and the teaching projects

| ID | Claim | Source | Check |
|---|---|---|---|
| G1 | Five states: buried, emerging, chasing, burrowing, defeated | `scorpion.gd:46` | Read |
| G2 | Wakes when Rudy is in play and within 250 px | `scorpion.gd:49`, `:206` | Read; C01 shows the lines |
| G3 | Emerging and burrowing last 24 ticks (0.4 s) | `scorpion.gd:50-51`, `:209`, `:218` | Read |
| G4 | The out count: +1 a tick beyond 450 px, back to 0 within it | `scorpion.gd:55`, `:212` | Read |
| G5 | Chase speed 260 px/s; Rudy runs at 560 | `scorpion.gd:53` and its comment; `CHANGE-BRIEF.md` R4 | Read |
| G6 | Territory: start x ± 300 | `scorpion.gd:54`, `:277`; brief Revision 3 | Read |
| G7 | Give-up time: 1.0 s plus up to 0.5 s from its own generator, rounded up to ticks | `scorpion.gd:56-57`, `:239` | Read |
| G8 | Each seed is its start x | `game/content/dunes/dunes.tscn`; the run log's `seed` field (1300, 2900, 3200, 3850) | Asserted from the log |
| G9 | The probe spans 10 px above to 10 px below the ground line, at the front after the step | `scorpion.gd:67`, `:281`, `:289-290` | Read |
| G10 | The sword's new branch is the only code change to Rudy's script (its doc comment changed too), and the cut also needed a taller cut box on the scorpion | `git diff d0b12ee0 HEAD -- game/content/rudy/rudy.gd` (the `elif` and the comment above `_swing()`; step 5, `ed00bb74`); `TEST-REPORT.md`, "What went wrong first (5)" (`CutShape`, `scorpion.tscn:22`) | Read |
| G11 | A stomp needs Rudy falling, his soles no more than 4 px below its top before his last move | `scorpion.gd:60-66` (`STOMP_MARGIN := 4.0`), `:190-191` | Read |
| G14 | Every transition is decided in `_decide()`, which moves nothing; only `reset()`, after a death, also enters a state (its start state) | `scorpion.gd:199-201` (its comment), `:203-222`, `:170` | Read |
| G15 | Each tick it senses Rudy's distance, whether he is in play and whether he touches it; the ground ray belongs to the chase, in `_act()` | `scorpion.gd:175-179` (`_sense()`), `:281`, `:288-295` | Read |
| G12 | reset() puts it back, reseeds its RNG, enters its start state | `scorpion.gd:162-170` | Read |
| G13 | The teaching scorpion has the first four states | `CLAUDE.md`, "The teaching projects"; `teach/starter/scorpion/scorpion.gd` | Read |

## What the footage shows (all asserted from `capture/play-01-run.log`, `try-01-run.log`, `try-02-run.log`)

| ID | Claim | Frame(s) |
|---|---|---|
| P1 | A wakes on the first tick it senses Rudy within 250 px: 248.7 px, where he was at the end of the tick before (`scorpion.gd:22-24`); the frame draws "Rudy 249 px" | 693 |
| P1b | EMERGING counts to 24; at 30 fps each frame is two ticks, so the label draws every other value: 1/24 … 23/24, then CHASING | 693–704; 705 |
| P2 | A stops at its edge, x 1000, Rudy 504 px away | from 740 |
| P3 | The pause holds the count at 0.55 s (33 of 76 ticks) | 762–808 |
| P4 | A burrows when its out count reaches 1.27 s (76 ticks); the last value drawn is 1.25 s, and BURROWING is first drawn as 2/24 | 828; 829; BURIED 841 |
| P5 | A stomped, no sword | 941 |
| P6 | B cut at 81 px (80.7) | 1083 |
| P7 | D's front 1 px short of the gap (x 4063, front 4099; the gap starts at 4100), ray red | from 1212 / 1213 |
| P8 | C gives up after 70 ticks at its territory edge | 1221 |
| P9 | The fall: hearts 3 → 2; every scorpion back at its start, BURIED | 1289; 1307 |
| P10 | B at 639 px burrows after 90 ticks; C at 339 px keeps chasing | 1569; 1600 |
| P11 | The touch: hearts 2 → 1; B buried at 358 px | 1647 |
| P12 | C, at its edge (x 3500) from 1612 on, gives up after 70 ticks again | 1612–1755 |
| P13 | → on the stretch's end card changes nothing; Enter replays | 1876; 1922–1924 |
| P14 | Untouched starter: 237 px, then 213 px, still BURIED | try-01 87, 98–207 |
| P15 | Fixed starter: it wakes on the tick the stand-in is within 250 px (tick 172, 246.0 px by the event log; the frame after draws 237 px and 2/24), CHASING 24 ticks later (24/24 drawn on 98) | try-02 87, 98, 99 |

## The checks and the human record

| ID | Claim | Source | Check |
|---|---|---|---|
| T1 | 15 rule tests, 57 assertions, all pass | `logs/game_test_scorpion_r01…r15_60fps.log`, RESULT lines | Asserted (`make_stills.py`) |
| T2 | Mutations make them fail | `CLAUDE.md`; `evidence/step-*/`, `evidence/r15-territory/` | Read |
| T3 | Every earlier test keeps its count | `TEST-REPORT.md`, Baseline and Price ("all 31 test runs were rerun: every one exits 0 at its count") | Read |
| T4 | About 0.0043 ms per scorpion per frame, budget 0.05, 8 chasing, three processes | `TEST-REPORT.md`, Price | Asserted (three PASS rows) |
| T5 | E1 on the untouched starter: E1.1 PASS, E1.2 FAIL (tick 96, 246.0 px), hint, exit 1 | `capture/try/01-starter-fail.txt`; its log equals `logs/starter_test_e1_emerge_60fps.log` byte for byte | `diff`, empty |
| T6 | After the fix: EMERGING ticks 96–119, CHASING 120, exit 0 | `capture/try/03-starter-fixed-pass.txt`; past line 6 its log equals `logs/solution_test_e1_emerge_60fps.log` | `diff`, empty |
| T7 | The fix is the solution's lines | `capture/try/02-e1-fix.diff` vs `teach/solution/scorpion/scorpion.gd` | Asserted |
| T8 | E1–E3 pass on the solution and fail on the starter on an assertion; 12 one-fault copies fail as they should | `TEST-REPORT.md`, Exercise checks | Read |
| H1 | shuai-z judged in the 4a playtest: the ripple shows something is buried, the emerge warns in time, the chase is fair and escapable | `TEST-REPORT.md`, "Human check for 4a", their words | Quoted on S09's card |
| H2 | The debug view looked at; several runs of the game; no problem reported | `TEST-REPORT.md`, step 6 and "In play" | Quoted |
| H3 | Tryout: one classmate, E1, not stuck, PASS 3/3; their words as relayed | `TEST-REPORT.md`, Tryout | Quoted (Claude's translation) |
| H4 | The prediction question was added after the tryout; nobody has answered it | `TEST-REPORT.md`, Tryout; `CLAUDE.md`, Unconfirmed | Read |
| H5 | The next step (E2, the 350 px prediction) is the one shuai-z planned | `CHANGE-BRIEF.md` section 9, answer 4 | Read |
| H6 | Who made what | `SOURCES.md`, "What AI contributed" and "What I did" | Read |
| H7 | BVD3: shuai-z played every playable step in a window: 2b, 4a, the territory, 4b, 5 and 6 (2a could not be reached in play; 3 and 7 changed only tests) | `../../SOURCES.md:93`; `TEST-REPORT.md:78`, `:105` | Read |
| H8 | C02: limiting the range was shuai-z's idea after the 4a playtest; stopping at the edge and the 300 px were Claude's proposal, which shuai-z accepted | `CHANGE-BRIEF.md`, Revision 3, "What I decided" and R15's values | Read |
| T9 | BVD1: the rule tests name the exact tick of the timed transitions; Rudy is moved by key presses and placed only as printed fixtures | `CLAUDE.md`, "Tests"; `FIXTURE:` lines in 12 of the 15 rule logs | `grep -c` |

## The opening and the close

| ID | Claim | Source | Check |
|---|---|---|---|
| O1 | B00: assignment-9 at 98906be, Godot 4.7.2, GL Compatibility, one 2D game | `git log -1` (`98906be9`); the first line of every log (`v4.7.2.stable.official.ed1daf0bf`); `game/project.godot:16` | Read |
| O2 | B00: built the scorpion's state machine, a desert stretch after Level 1 and an F3 debug view; `teach/` holds a starter, a solution and three checks | `CHANGE-BRIEF.md` sections 1, 4.2 (R12) and 5; `CLAUDE.md`, "The teaching projects" | Read |
| O3 | B00, BVD3: code and tests by Claude Code, with the tutorial's 7 labelled notes; the learner, objectives, exercise plan, predicted challenges, the tutorial's prose and every human check and approval by shuai-z; the film by Claude, at shuai-z's request | `SOURCES.md`, "What AI contributed" and "What I did"; this film's `SOURCES.md` | Read |
| O4 | B00's illustrative prompt: "Harvest Fields" is Level 1's name | `../../../assignment-8/pitch/GDD.md:191` | Read; the prompt is labelled "reconstructed prompt — illustrative, not a transcript" |
| O5 | B01: at about 350 px a buried scorpion stays buried and a chasing one keeps chasing | R2 (wake within 250 px), R6 (chase on within 450 px); in play, S07: C at 338.7 px stays CHASING | Asserted (S07's frame facts) |
| O6 | BVD3: the game's code unchanged since 5754d32, `game/tests/` since cb462dd; no art generated for this assignment | `git log -1 -- game ':!game/tests'` gives `5754d322` (`cb462ddb` added only `game/tests/cost_scorpions*`); `SOURCES.md`, "Assets" | Read |
