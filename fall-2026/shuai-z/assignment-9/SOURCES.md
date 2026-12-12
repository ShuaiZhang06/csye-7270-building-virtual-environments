# SOURCES — Assignment 9, the sand scorpion's state machine and how to teach it

Credits, tools, versions, and who did what. The dated record is [FRICTIONAL.md](FRICTIONAL.md).

**How this file was made.** Claude Code (Claude Opus 5.5) drafted it on 2026-12-11 at my request, from the commits, [CHANGE-BRIEF.md](CHANGE-BRIEF.md), [TEST-REPORT.md](TEST-REPORT.md), the sessions' records and our conversation. I review it before it is committed.

## Starting point

- **My Assignment 2 game**, `game/`. It is `../assignment-7/game/` as committed at tag `a8`, copied unchanged with `git archive` (commit `d0b12ee0`, 197 files). I have not changed games since Assignment 2.
- **Credits for what it already had:**
  - its art, sound and music, with their models and terms: [../assignment-2/SOURCES.md](../assignment-2/SOURCES.md) and [../assignment-2/ASSET-LOG.md](../assignment-2/ASSET-LOG.md);
  - Assignment 5's tint shader, Assignment 6's particle effects and Assignment 7's animation, all left alone here: [../assignment-5/SOURCES.md](../assignment-5/SOURCES.md), [../assignment-6/SOURCES.md](../assignment-6/SOURCES.md), [../assignment-7/SOURCES.md](../assignment-7/SOURCES.md).
- **The scorpion as a design** comes from my Assignment 8 GDD (`../assignment-8/pitch/GDD.md`, S-04: buried, bursts out within 250 px, then chases; a ripple in the sand as its tell). The desert stretch is the first piece of the GDD's Level 3.
- **The test wrapper,** `scripts/run-test.sh`. It is the course's wrapper as Assignments 6 and 7 adapted it, with the project path this assignment's text gives (commit `3eaded29`).
- **The assignment text.** I pasted it from Canvas on 2026-12-07. Two prompts are the text's own: Step 1's `CLAUDE.md` prompt (`sessions/prompt-1.txt`, adapted from Assignment 7's with this assignment's commands) and Step 2's plan prompt (`sessions/prompt-2.txt`, word for word, with labelled additions). Step 3's prompt was followed in the conversation, not in a `claude -p` session.
- **The course module,** read for the brief, not copied: `modules/14-game-ai-and-systems/lesson.md` on the course repository's `main` (`bdb08238`), for sense → decide → act, hysteresis, and the navigation first-path trap. No code from it or from any Walker example is used.

## The technique, and claims about commercial games

The state machine is written from scratch in GDScript (`game/content/scorpion/scorpion.gd`, and its teaching copies in `teach/`). No addon, no `AnimationTree`, no navigation server. Godot has no built-in state machine for game logic, so there is nothing underneath to show (`CHANGE-BRIEF.md`, section 9, answer 1).

Neither the tutorial nor the report says how a commercial game uses a state machine. The film (`youtube/claude-liam-walker-rudy-scorpion/`, beat E02) does, and cites two talks. It states only what they say, closely paraphrased with the page or section:
- Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Game Developers Conference 2006, read at <https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf> (pages 1, 2, 3 and 10).
- Damian Isla, "Handling Complexity in the Halo 2 AI", GDC 2005 proceeding, Game Developer, 2005-03-11, <https://www.gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai>.

The card's last line, "naming states is cheap; the rules between them are the work", is labelled as the film's reading, not the sources' words. Claude Code read both sources; the quotes and how each was checked are in the film's `FACTCHECK.md` (X1–X9) and `SOURCES.md`.

## Assets

- **The game:** no new art, sound or music. The scorpion, its ripple and the desert stretch are greybox shapes drawn by the engine (rectangles and lines). Nothing was generated in this assignment.
- **`teach/`:** greybox only. The stand-in for Rudy, the scorpion and the ground are shapes; no file from Assignment 2's generated art is in either teaching project. Every file in `teach/` is code, a scene, a project file or text.

## Licence for `teach/`

[teach/LICENSE](teach/LICENSE): the MIT licence, "Copyright (c) 2026 Shuai Zhang", for everything in `teach/`: both projects, the checks, the tutorial, the debugging guide and the report. A learner may use, change and share them with the notice kept. Claude Code proposed it and added the file at my request ("许可证和 CLAUDE.md"); I committed it on 2026-12-11.

## Links and references in the tutorial

Claude Code chose the targets of the tutorial's five links at my request, and opened each to check its title (2026-12-11):

| Link text | Target |
|---|---|
| Git installation guide | https://git-scm.com/book/en/v2/Getting-Started-Installing-Git |
| Godot 4.7.2 downloads | https://godotengine.org/download/archive/4.7.2-stable/ |
| Homebrew Coreutils | https://formulae.brew.sh/formula/coreutils |
| Godot command-line guide | https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html |
| Godot 4.7 ray-casting guide | https://docs.godotengine.org/en/4.7/tutorials/physics/ray-casting.html |

The Mac shortcuts in Claude's note (⌘B, ⌘R, ⌘.) are from Godot 4.7.2's source, `editor/run/editor_run_bar.cpp`.

## Generative models

| Model | Where it ran | Terms | What it made |
|---|---|---|---|
| Claude Opus 5.5 (`claude-opus-5-5`) | Claude Code 2.1.339 in the desktop app, and two `claude -p` sessions it prepared and I approved | Anthropic's terms for Claude Code on my account | The code, tests, probes, mutations, translations and documents listed under "What AI contributed" |
| Kokoro-82M (kokoro-onnx 0.6.1), voice `am_onyx` | locally on my Mac, through the Brutalist toolkit | Apache-2.0 | The film's narration ("Liam, in for Bear") |
| Gemini app image generation | Gemini app, in Assignment 2 | see [../assignment-2/SOURCES.md](../assignment-2/SOURCES.md) | Rudy's frames, already in the game. Nothing new was generated in this assignment, and none of it is in `teach/` |

The film's tools, voice and sources are credited in `youtube/claude-liam-walker-rudy-scorpion/SOURCES.md`.

## Tools

| Tool | Version | Used for |
|---|---|---|
| Godot | 4.7.2.stable.official.ed1daf0bf, GL Compatibility | The game, both teaching projects, every test and probe, the cost runs |
| Claude Code | 2.1.339 | The conversation and the two `claude -p` sessions |
| Bash, GNU `timeout` | as installed on my Mac | The wrapper |
| Python | 3.13 | `tools/redact_transcripts.py`, and Claude's one-off checks: the tutorial's word-for-word comparison, reference checks, hash snapshots around the sessions |
| Git | 2.51 | The record, and the fresh clones for the walkthrough |
| Brutalist toolkit (`brutalist.art`), skill `godot-waikthrough` + `walker` | checkout `ecb63431`; Remotion 4.0.535 | The film: its scenes, compiler and checks |
| FFmpeg; Python with Pillow, NumPy and pypdf | FFmpeg 9.0.2; Python 3.13.5, Pillow 10.4.0, NumPy 2.1.3, pypdf 6.14.2 | The film: encoding, the cards, the mix, reading the Orkin PDF |

## What AI contributed

Claude Code, either in our conversation or in a `claude -p` session it prepared and I approved, made:
- **The brief, except my sections.** It drafted `CHANGE-BRIEF.md`: the technique, the stretch and its entry, the machine, rules R1–R15, the boundaries, the evidence split, the budget, the failure cases and answers 1–3, and Revisions 2 and 3. It proposed every value marked *proposed*, and I accepted them. It translated my Chinese sections 2, 3, 6, 7 and answer 4 into English.
- **`CLAUDE.md`.** Session 1 (`claude -p`) drafted it, committed unedited; Claude reviewed it in the conversation and refreshed it three times at my request.
- **The plan.** Session 2 (`claude -p`, read-only) proposed it; Claude checked its claims against the code.
- **The technique in the game:** the scorpion, its state machine and debug view, the desert stretch, Main's `level_path` and `go_on`, the end card's line, the two input actions, the sword's `elif` and the scorpion's cut box.
- **The tests:** the two pins and their re-pin, the fifteen rule tests and their base, the cost script and its arena, the probes, and every mutation (m1–m32 in the game, m40–m52 in `teach/`). It ran every check, and read each session's result event, its permission denials, `git status` and `git diff` before anything was committed.
- **The teaching projects:** `teach/solution/`, the starter's stubs made from it, the stand-in for Rudy, the four scenes and the three checks with their hints. The hints of E1.2, E2.2 and E3.2 are built from my exercise plan's failure messages.
- **In my tutorial:** the Markdown formatting and the five link targets, with no word of mine changed (checked word for word against my draft), and seven labelled notes: macOS only; the Mac shortcuts and F3; where the solution is; copying the starter's logs; opening the E2 scene; the challenge's seed-dependent numbers; one way to enable the territory. It also put my prediction question into E1 word for word. Its review of my draft pointed out that E2 and E3 give away the fixes for my challenges 3 and 4; I have not changed that.
- **The documents:** `teach/DEBUGGING.md`, `teach/REPORT.md`, `TEST-REPORT.md` around my words, this file, `README.md` and `FRICTIONAL.md`. Where my words are quoted in Chinese, the English beside them is Claude's translation.
- **After my walkthrough:** the F3 view's `x …` and `ray x …` lines in both projects, and the note about copying logs.
- **The film,** `youtube/claude-liam-walker-rudy-scorpion/`, on 2026-12-11 and 12: the gameplay captures, which it recorded at my request ("现在开始", "start now"), the script, the cards, the code views, the sources and the fact check; its `README.md` and `SOURCES.md` say what it shows and how it was checked.
- **The transcripts' copies:** `tools/redact_transcripts.py`, Assignment 7's script adapted to this folder, which writes the redacted copies in `sessions/transcripts/`.

## What I did

- **I chose:** the technique, the sand scorpion's state machine ("用沙蝎状态机"); a new desert stretch after Level 1 rather than Level 1 ("新做沙漠段"); after my 4a playtest, a territory for each scorpion; how to run Step 1 and Step 2, with `claude -p`.
- **I wrote,** in Chinese, the parts the assignment reserves for me: the learner (brief section 2), the learning objectives (section 3), the exercise plan (section 6), the predicted learner challenges (section 7) and answer 4 in section 9. On 2026-12-10 I added what the learner can already do, and two lines saying which E2 assertion fails on the starter and which when the timer is not reset.
- **I wrote the tutorial,** `teach/TUTORIAL.md`, in English: every word outside Claude's labelled notes, and E1's prediction question, which I added after the tryout.
- **I played and looked:** step 2b, step 4a, the territory, step 4b, step 5 and step 6, each in a window (my words are in `TEST-REPORT.md`); both teaching projects in a window; my fresh-clone walkthrough of the tutorial, which found two places where it broke.
- **I found:** in play, that scorpions B, C and D stacked into one at the gap's edge, which led to the territory (rule R15); in the walkthrough, that a rerun replaces the starter's failing log and that the F3 view showed no position. I also noted that Enter on the end card should go on to the next level, which I left for the final project.
- **I approved:** the brief, the plan with two corrections ("接受并按两处改"), the review of `CLAUDE.md` ("按三点改并提交"), Claude's proposals that I accepted, and every commit, on my word. I logged in again myself when Step 1's first session failed authentication.
- **I watched the film** in full on 2026-12-12 and reported no problem ("看完了，没有问题。"), and uploaded it to Google Drive myself.
- **I rejected or changed:** in the plan, I split step 2 into 2a and 2b and kept step 0's probes out of `game/`. I asked that Claude's changes to my tutorial go only in labelled notes, not into my prose ("别放到正文里面").

## People

- **Shuai Zhang (me):** as above.
- **A classmate** worked exercise E1 from the starter on 2026-12-11, using the tutorial, for the tryout (`TEST-REPORT.md`, "Tryout"). Their name is not recorded here.
- **No other collaborators.**
