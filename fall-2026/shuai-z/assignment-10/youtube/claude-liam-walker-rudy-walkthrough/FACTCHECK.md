# FACTCHECK — Walker Rudy, finished: six levels, a scorpion, and a save that survives

Every factual claim the narration or a card makes, with its source and how it was checked. "Asserted" means a line of `tools/make_sheet.py`, `tools/make_stills.py`, `tools/make_coverage.py` or `capture/save_facts.py` fails the build if the claim stops being true of the run logs or the capture's save. "Read in the log" means Claude read the line in `capture/*-run.log`, with no assertion. Paths are from `fall-2026/shuai-z/assignment-10/`, at `ea2b9a47`. Claude Code checked these on 2026-12-20.

**Independent check.** Before the narration was voiced again, a subagent was given the beat sheet, the stills, the run logs and the repository, but not Claude's own notes. It was asked to find every claim that says more than the record. It found 21. Each was checked against the file it cited. Nineteen are corrected in the film, as the "Corrected" column says (`_qc/DEFECTS.md`, row 5). Two are kept, with reasons: G09's "twenty-four health … two health each" is the code's (`voss.gd:53-54`), and the narration does not say the bar shows it (the bar has 12 pips, one a cut); and that `launch-2` is a retake is said in `CAPTURE.md`, not on screen, because the void first attempt wrote nothing and is not shown. It could not confirm three claims from the logs alone, because enemy states are not logged: the beetle cuts, the archers' draws, and the guards. Claude checked those in frames of the take (C1–C3).

## The game, in play

| ID | Beat | Claim (as narrated or shown) | Source | Check | Corrected |
|---|---|---|---|---|---|
| P1 | G01 | Launched fresh, with no save; the title has New journey and Quit | `capture/takes.sh` empties `home-win/` before `launch-1`; `launch-1-run.log`: ↓ on frame 75 lands on Quit (76) | Asserted | — |
| P2 | G01 | The focus is already on New journey | `launch-1-run.log`: `tick 1 frame 1: focus (none) -> New journey` | Read | was "from the first frame": it is the second (frame 1) |
| P3 | G01 | Level 1 in Assignment 2's art; 12.23 s, a new best | `SOURCES.md`, "Assets"; the card's line in the log (734 ticks, the walk test's count) | Asserted | — |
| P4 | B01, G02 | From Level 2 on, each level's own art is stand-ins drawn in code; Rudy and the props keep Assignment 2's | `SOURCES.md`, "Assets"; `README.md`, generated assets; `tools/stand_ins/` | Read | was "the levels' art is stand-ins": Rudy, the waystones, the circles and the sword stands are Assignment 2's in every level |
| P5 | G02 | Beetles can't be stomped; one cut each, with Assignment 6's sparks | brief R6.2, BT1, BT2; J on frames 1935 and 2006 | C1 | was "two cuts of the sword" |
| P6 | G03 | The outline shader, run dust and animation clips run throughout | `CLAUDE.md`, "Clips"; `game/app/main.tscn`; the outline material on Rudy and the enemies | Read | — |
| P7 | G04 | F3 shows the debug view; inside 250 px it wakes, emerges and chases | `scorpion.gd:46`, `:49`, `:50`; the log: F3 on 3337, A wakes on 3453 at 246.8 px, CHASING on 3477 | Asserted | — |
| P8 | G04 | It stops at its territory's edge, and gives up | `scorpion.gd:54` (300 px), `:55`, `:212`, `:239`; the log: A at x 8660, BURROWING on 3628, BURIED on 3652 | Asserted | — |
| P9 | G04 label | "out of range 1.27 s (76 ticks)" | the log's `give_up` 76; the view prints seconds (`scorpion_debug.gd:60`), and only while CHASING | Asserted | was "out 76 ticks", a count the view never prints |
| P10 | G05 | The touch takes the sword first; he flashes while he can't be hurt | the log: HURT on 3776, gear 1 → 0, hearts still 3; `rudy.gd` `take_hit()` | Asserted | — |
| P11 | G05 | He jumps over it, then straight up, and lands on top | the log: jumps on 3798 and 3846, A DEFEATED on 3888 | Asserted (DEFEATED on 3888); the jumps read in the log | was "He jumps it, and lands on top": there are two jumps |
| P12 | S01 | Five states; in play one function decides every change, sixty times a second | `scorpion.gd:46`, `_decide()` `:203`; `reset()` and `_ready()` also set a state, outside play | Read | added "in play" |
| P13 | S01 | Wakes inside 250 px, gives up only beyond 450, after a seeded time: 76 ticks here | `scorpion.gd:49`, `:55-57`, `:239`; the log | Asserted | — |
| P14 | S01 | Between the lines it keeps chasing, but never past its territory, 300 px either side of its start | `scorpion.gd:54`; brief R15; the log: A held at x 8660 with Rudy 422–441 px away (frames 3550–3552) | Asserted (x 8660); the distances read in the log | was "a chase goes on" |
| P15 | S01 | Its code is unchanged since Assignment 9 | `scorpion.gd`, `scorpion.tscn` and `scorpion_debug.gd` are the same bytes as in `../assignment-9/` and at tag `a9` | `cmp` | — |
| P16 | G06 | Three more wake and he jumps each, then the gap; 32 s for Level 3 | the log: B, C and D wake on 4118, 4160 and 4220; card "Time 32.00 s" (the scorpion scene included; the walk test alone takes 22.15 s) | Asserted | — |
| P17 | G07 | The goal line names the three archers; an archer draws for 0.6 s, then shoots where Rudy is | `level_4.tscn:275`; `archer.gd:10` (36 ticks), the arrow aimed at release (`CLAUDE.md`, Level 4) | Read; C2 | — |
| P18 | G07 | Two rope swings, the pirates' deck; the circle lights once the third archer falls | `level_4.tscn`; `gated_portal.gd`; card "Time 20.10 s" | Read; C2 | — |
| P19 | G08 | A snow wall follows, never more than 840 px behind him; no ground where it has passed; it settles at the bottom | `avalanche.gd:42-43`, `:120` (the larger of front + 8 px a tick and Rudy's x − 840, at most 6000); the subagent applied that rule to every logged x from 6206 to 6843: the 840 px term won on every tick | Read; C3 | was "follows at 480 px a second": 480 is its least speed, and here it kept up with Rudy |
| P20 | G08 | In the fortress, shield guards turn to face him once he gets behind them | `shield_guard.gd:10-12` (TURNING for 48 ticks) | Read | was "Then the shield guards, who turn to face him"; now said as the rule, since guard states are not logged |
| P21 | G09 | The arena shuts; Voss has 24 health; every attack glows first; three volleys, then he kneels; only then does a cut land, 2 each; four cuts land | `voss.gd:53-54`, `:190`; `arena_gate.gd`; the log: volleys on 8360, 8510 and 8660, LAND on 8845, hp 22/20/18/16 on 8900–8954, from five swings | Asserted (the health steps, 15 swings in the fight); the frames read in the log | was "Four cuts": five swings, four land |
| P22 | G10 | Shards where the ground glowed, crystal spikes from the crater; the keys are a bot's recorded tick counts, the walk test's route, replayed at 60 ticks a second | the log (SHARDS on 9126, SPIKES on 9426); `game/tests/level_routes/level_6.json`; brief Y10; 58.52 s = the walk test's 3511 ticks | Read in the log; the 58.52 s asserted | — |
| P23 | G11 | The beam at head height; he kneels once more and four cuts finish him; the last card says return to the title, and Enter does | `voss.gd:79`, `:360`; the log: LAND on 10989, DEFEATED on 11046, card on 11294, the title on 11448 | Asserted | — |
| P24 | G12 | Launched again with the same save folder; the title now has Continue | `takes.sh` (one `home-win/` for both); `launch-2-run.log` | Read in the log | — |
| P25 | G13 | Escape pauses; Resume has the focus; two rows across the bottom name every key the game reads | `launch-2-run.log` (Esc on 231, Resume focused on 233); `test_pause_controls.gd:26`, PC4 | Asserted | was "one line": it is two rows |
| P26 | G14 | He runs into the second gap; a heart lost, the fade, back at the waystone he lit, without the sword | `launch-2-run.log`: DYING on 1038, hearts 3 → 2, play again on 1115 at x 4120 (the waystone's 4000 + 120) | Asserted | — |
| P27 | G15 | 19.48 s this time; the best is still 12.23, loaded from the file the first launch wrote; slower, so nothing is saved | the card's line in the log; brief S7; `capture/progress-after-takes.facts.json` (written 17:09:08, before launch 2 began at 17:27:01) | Asserted | — |
| P28 | S02 | Version 1, six levels, each with its best; written as each circle was reached in the first launch | `capture/progress-after-takes.json`; brief S2, S7 | Asserted (`capture/save_facts.py`) | — |
| P29 | S02 | shuai-z's real save was only hashed, never looked at; its hash is the same before and after | `CAPTURE.md`; SHA-256 `99dac845…389402` before the first take and after both | `shasum` | the card said "never read": now "only hashed, never opened" |

**Checked in the frames** (contact sheets of `launch-1.mp4`, 2026-12-20):
- **C1:** on frames 1936 and 2008–2012 Rudy cuts a beetle, the sparks show, and the beetle is flat.
- **C2:** Level 4's archers draw their bows, and arrows are in flight; "3 archers left on this ship" shows on boarding; the circle lights before the card.
- **C3:** the snow wall stays at the view's left edge behind Rudy down the pass.

## The opening and the close

| ID | Beat | Claim | Source | Check | Corrected |
|---|---|---|---|---|---|
| O1 | B00 | The prompt is an illustrative reconstruction | the panel's line "reconstructed prompt — illustrative, not a transcript" | Read | — |
| O2 | B00 | Every gameplay shot after this is the engine, driven by scripted keys; the diagrams and cards are labelled | `CAPTURE.md`; every gameplay frame's chips; S01 "DIAGRAM · RECORDED LOG", S02 "RECORDED FILE" | Read | was "Everything after this", which also covered the cards |
| O3 | B00 output | walker-rudy · assignment-10 in shuai-z's course fork, at `ea2b9a47` | `README.md`; the brief, "The repository" | Read | was "Repo walker-rudy": the repository is the course fork |
| O4 | B01 | The Web export is source-ready, not built | brief D2; `README.md` | Read | — |
| O5 | BVD1 | In the first launch, all six levels in order without losing a heart | `launch-1-run.log`: hearts 3 from frame 0 to the end | Asserted | was "with no death", which `launch-2`'s fall contradicts unless read as the first launch |
| O6 | BVD1 | Claude saw no defect in the logs, or in the frames it checked; the recording checks test the capture, not the game | `CAPTURE.md`, "Results" and "Checked by eye" | Read | was "No defect showed in them" |
| O7 | BVD1 | One full session on 2026-12-20, in which no level had an obvious bug | `TEST-REPORT.md:168`; `evidence/human-checks/final/README.md:87` | Read | was "no bug found" |
| O8 | BVD2 | Tests cover the block, the heal, the mute keys and the pause menu; shuai-z's play covers the block, the heal, F9, Restart level and Title; Quit only by hand; F1 only checked to start hidden | BL1–BL12, HP1–HP6, `checks.gd:1274-1282`, TP5–TP7 (`TEST-REPORT.md:192`); `TEST-REPORT.md:160`, `:246`; `evidence/human-checks/final/play.log` (F9); `evidence/human-checks/run3b/README.md:20` (Quit); `GDD.md:99` (F1) | Read | was "Tests and shuai-z's play cover them" |
| O9 | BVD2 | Assignment 3's Blender props were for a world map the pitch cut, and the game is 2D | brief D5; `README.md` | Read | — |
| O10 | BVD2 card | Six of the seven sounds are ElevenLabs free-plan takes, the jump Adobe Firefly's, the music Suno's free plan | `README.md:229-232` | Read | was "the game's sounds are ElevenLabs free-plan takes" |
| O11 | BVD3 | shuai-z's decisions: the brief's six, which levels were built first, the block, one new sound; played every level as it was built; judged the scorpion fair; approved every commit | `SOURCES.md`, "What I did"; brief D1–D6, Revision 10 (L1), Revision 15, Revision 22; `TEST-REPORT.md:246`; the scorpion check (`TEST-REPORT.md:120-124`) | Read | was "the levels' order": the play order is the GDD's; shuai-z chose the build order |
| O12 | BVD3 | Claude Code wrote this assignment's code, tests and stand-in art (81 images), and made the film | `SOURCES.md`, "What AI contributed"; `--check` counts 11 + 15 + 20 + 16 + 19 | Read | — |
| O13 | BVD3 | The revision shown is `ea2b9a47`; the game's code unchanged since `5da58145` | `git diff --stat 5da58145 ea2b9a47 -- game teach scripts` is empty | Read | — |
| O14 | BHTF | On a Mac, `HOME` moves the save; check against S7 and Revision 2's decision F | brief S7 (whether the file is written), R2.2 decision F (the time line), S9 (`HOME` moves `user://` on macOS only) | Read | was "against rule S7": S7 does not say what the card shows; "on a Mac" added |
