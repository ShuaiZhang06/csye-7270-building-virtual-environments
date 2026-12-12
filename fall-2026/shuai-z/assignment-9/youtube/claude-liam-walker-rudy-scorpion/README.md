# The Sand Scorpion's State Machine. — Assignment 9 film

The film Assignment 9 requires ("4. Ship It"). It was built with the Brutalist **`godot-waikthrough`** skill and its **`walker`** modifier, and runs in three segments after a Walker opening:
1. **Open.** A reconstructed Claude prompt, labelled as illustrative, then what was actually built (B00, B01).
2. **Explain.** What a finite state machine is, and why games use one, with two cited talks (Orkin on F.E.A.R., Isla on Halo 2). Then the learner and the three learning objectives in shuai-z's own words, with the Chinese originals (E01–E03).
3. **Show.** The longest segment: the game in play with F3 on, in every scenario, each code excerpt followed by the behaviour it produces (S01–S09, C01–C06).
4. **Try.** Exercise 1 from `teach/starter`: the TODOs, the starter in a window, its check failing with its teaching hint, the fix, the check passing, the fixed starter in a window, and the tutorial's challenge (T01–T07).
5. **Close.** Verdict, Your Turn, and the regular spoken outro (BVD1–BVD3, BHTF, BOUT).

Liam narrates, in for Bear (local Kokoro `am_onyx`). No captions.

Claude Code (Claude Opus 5.5) built the film on 2026-12-11 and 12 from the work and records committed at `98906be9`, and drafted this file. Claude recorded the gameplay at shuai-z's request ("现在开始", "start now"). No human playtest is shown, and every gameplay frame says so.

**Source shown:** `fall-2026/shuai-z/assignment-9/` at `98906be` (`98906be9e65d94802219988fc7e99d38f490073b`). Nothing the game runs has changed since `5754d322` (only the cost script and its arena were added to `game/tests/` after it, at `cb462ddb`), so the film shows the submitted game. Adding this folder changes no game or teaching file.

**Master:** `exports/landscape/claude-liam-walker-rudy-scorpion.mp4`, not in git (MP4s and files over 25 MB stay out). shuai-z uploaded it to Google Drive, the course media storage: <https://drive.google.com/file/d/1JPDO0TV3PDrcAlI9N3JmzO0v8r8PqreS/view?usp=drive_link>. 716.3 s (11 min 56 s); 3840 × 2160, H.264, 30 fps; AAC 48 kHz stereo; 132 MB. SHA-256 `a88de2a11efd054c06948b518adb9aef13b6302f7f170d033dba733fbef2d298`. Gates and Claude's review of it: [`_qc/FILM-REVIEW.md`](_qc/FILM-REVIEW.md). shuai-z watched it on 2026-12-12 and reported: "看完了，没有问题。" (Claude's translation: "I have watched it; no problem.")

## The assignment's film requirements, and where they are

| Requirement (Assignment 9, §4) | Beats |
| --- | --- |
| One landscape film, at most 15 minutes, in three segments | 3840 × 2160, 11 min 56 s; open 39 s, explain 110 s, show 313 s, try 120 s, close 134 s (`SHOTLIST.md`) |
| Explain: the concept, why games use it, real examples with sources | E01 (the five states, one current), E02 (Orkin, GDC 2006; Isla, GDC 2005; close paraphrases with page or section; the film's own reading labelled) |
| Explain: the learner and the objectives in the student's own words | E03 (`CHANGE-BRIEF.md` sections 2 and 3, shuai-z's Chinese with Claude Code's translation) |
| Show: the technique in play in more than one scenario, with the debug view on, in real captured play | S01–S08: S1 (A: wake, tell, chase, territory, pause, give-up), S4 (a stomp, then a cut), S2 (D at the gap), S3 (B and C, two seeds; hysteresis), a fall and the reset, a touch, the stretch's end card and Enter again. F3 is on from S01 |
| Show: the key lines of code, each followed by the behaviour it produces | C01 + C01B (`_decide()`) → S02, S03; C02 (`_chase()`) → S03; C03 (`rudy.gd` `_swing()`) → S04; C04 (`_ground_ahead()`) → S05; C05 (`reset()`) → S06; C06 (`_enter()`) → S07, S08 |
| Try: an exercise from the starter, its check failing with its teaching message, the fix, the check passing | T01 (the TODOs), T02 (the untouched starter in a window), T03 (E1 fails: E1.2, E1.3 and their HINTs), T04 (the fix), T05 (PASS 3/3), T06 (the fixed starter in a window) |
| Try: a challenge from the repository | T07 (`teach/TUTORIAL.md`: the prediction question at line 108, and the challenge) |
| Close: what the checks prove and do not prove | S09, BVD1 |
| Close: the tryout, one next step | BVD2 (one classmate, E1, not stuck, their words as shuai-z relayed them; shuai-z's fresh-clone walkthrough, its two breaks and their fixes; the next step: E2 with a learner) |
| Close: human and AI contributions, the revision shown | BVD3; the revision is also on every code beat's source line and in B00. The changes made after the tryout and the walkthrough (the prediction question; the log note and F3's new lines) are in BVD2 |
| Walker opening; Verdict → Your Turn → regular outro | B00, B01 · BVD1–BVD3, BHTF, BOUT |
| Labels: reconstructed views, scripted input, held frames | "Godot editor reconstruction" on every code beat; `SCRIPTED INPUT …` and `CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST` on every gameplay frame; `REPLAY …×`, `ENLARGED 2×` and `HELD FINAL FRAME` where they apply; `RECORDED RUN` on the terminal cards; "reconstructed prompt — illustrative, not a transcript" in B00 |

## The evidence chain

| File | What it is |
| --- | --- |
| [`capture/`](capture) | the two film-only drivers, the two `project.godot` diffs, the take script and its two checks, the dry-run and window logs, and the Try run (`capture/try/`). The MP4s and WAVs are not in git |
| [`CAPTURE.md`](CAPTURE.md) | how the takes were recorded, the first `play-01` check that failed and why, the frame, log and pixel checks |
| [`coverage.json`](coverage.json) | the walkthrough contract: the build ID, the three captures with their SHA-256, 20 features each with a frame interval and its beat, and 3 rules not shown in play, each with its reason |
| [`SHOTLIST.md`](SHOTLIST.md) · [`RIFF.md`](RIFF.md) · [`PROMPTS.md`](PROMPTS.md) | readable views of the same, generated from the sheet and the coverage |
| [`FACTCHECK.md`](FACTCHECK.md) · [`SOURCES.md`](SOURCES.md) | every spoken or shown claim with its source; the film's sources, tools and corrections |
| [`beat_sheet.json`](beat_sheet.json) · [`tools/`](tools) | the beat sheet, and the scripts that build the sheet, the stills, the media and mix, the coverage and the docs |
| [`stills/`](stills) | every evidence card and the figure the film shows |
| [`BUILD-PROMPT.md`](BUILD-PROMPT.md) | the paste-ready rebuild |
| [`_qc/`](_qc) | Gate V's report and contact sheet (`REPORT.md`, `contact_sheet.png`, both written by the gate), Claude's defect log (`DEFECTS.md`) and review of the master (`FILM-REVIEW.md`), and the crop contact sheet |

## Honesty boundary

- **Code views.** The Godot editor views are **reconstructions**, labelled so. They show verbatim source and line numbers. No live editing session was recorded.
- **Gameplay.** The real main scene and the real teaching scene, rendered natively at 3840 × 2160 by Movie Maker on isolated copies, with **scripted input** from film-only drivers that press the game's own keys. Every frame says so. Claude ran the takes at shuai-z's request. Replays carry their speed, enlarged regions say so, and held frames are labelled.
- **Terminal cards.** These re-set the recorded output of the commands in `capture/try/`, labelled RECORDED RUN.
- **Human checks.** The checks in the verdict are shuai-z's, reported from `TEST-REPORT.md`, `teach/REPORT.md` and `teach/TUTORIAL.md`. The tryout's words are a classmate's, as shuai-z relayed them. The film adds no human judgement of its own.
- **Not shown in play.** Three rules (R1, part of R9, part of R12) cannot be reached by normal input or cannot be seen. The film shows none of them as played, and `coverage.json` gives the reasons.
- **Sources.** The film makes no claim about how a commercial game's AI works beyond what the cited talks say. Its one reading of them is labelled as the film's.
