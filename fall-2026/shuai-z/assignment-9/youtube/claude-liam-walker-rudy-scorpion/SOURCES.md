# SOURCES — claude-liam-walker-rudy-scorpion

Claude Code (Claude Opus 5.5) built this film and drafted this file on 2026-12-11. The Assignment 9 session working for shuai-z asked for it. That request was for the film required by the assignment's "4. Ship It" section, made with the Brutalist `godot-waikthrough` skill and its `walker` modifier, on the model of the Assignment 7 film. When Claude asked whether to record the gameplay on the 5K screen now, shuai-z answered "现在开始" ("start now"; CAPTURE.md).

## What the film shows

| Evidence | Source | Identity |
| --- | --- | --- |
| Godot source, every code excerpt (C01–C06, T01) | `assignment-9/game/` and `teach/starter/` at `98906be9e65d94802219988fc7e99d38f490073b`. Excerpts are cut by line range from the committed files by `tools/make_sheet.py` | `coverage.json` `build_id`: the SHA-256 of `git ls-tree -r 98906be9 -- game teach` |
| The game in play (S01–S08) | `capture/play-01.mp4`: a Godot Movie Maker take of the real main scene on an isolated copy, with a film-only input driver (`capture/film_driver.gd`) | CAPTURE.md; SHA-256 in `coverage.json` |
| The teaching starter in play (T02, T06) | `capture/try-01.mp4` (untouched) and `try-02.mp4` (with the E1 fix), Movie Maker takes of `teach/starter`'s `scenes/e1_wake.tscn` with `capture/teach_driver.gd` | CAPTURE.md; SHA-256 in `coverage.json` |
| The E1 check failing and passing, and the fix (T03–T05) | `capture/try/`: the commands a learner runs, in a scratch learner clone made by `git archive 98906be9` | CAPTURE.md, "The Try run" |
| The learner, the objectives, the tryout, the challenge, the human checks | shuai-z's own words, in `CHANGE-BRIEF.md` sections 2 and 3, `teach/TUTORIAL.md`, `teach/REPORT.md` and `TEST-REPORT.md`, quoted with the Chinese originals beside Claude Code's translations | `tools/make_stills.py` asserts each quoted line is in its file |
| Headless results, the mutations, the cost | the committed logs in `logs/` and `TEST-REPORT.md` | FACTCHECK.md |

Every still is composed by `tools/make_stills.py` from these files. The script only places, scales and labels them. The enlarged replays are 16:9 regions of the same Movie Maker frames, scaled 2× with Lanczos and labelled `ENLARGED 2×` on screen.

## Claims about commercial games

The film names two commercial games, each with a cited talk. It states only what those talks say, closely paraphrased with the page or section (the exact words are in FACTCHECK.md, X1–X7), and makes no other claim about how those games work.

- **Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R."**, Game Developers Conference 2006. Claude read the paper's text from the copy at <https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf>, pages 1, 2, 3 and 10. The film uses these points:
  - nearly every game with AI uses some form of FSM;
  - F.E.A.R.'s machine had three states, Goto, Animate and UseSmartObject;
  - the logic of when to switch moved into a planner;
  - in an earlier game, one late behaviour meant revisiting the machine inside every goal.
- **Damian Isla, "Handling Complexity in the Halo 2 AI"**, GDC 2005 proceeding, Game Developer, 2005-03-11, <https://www.gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai>. A web-fetch subagent read the sections "Behavior" and "The Brute Force Approach to Common Sense" verbatim. The film uses these points:
  - a hierarchical FSM or behaviour tree;
  - on the order of fifty behaviours;
  - what an AI knows needs a container, ideally one that addresses scalability, modularity and transparency (a goal he states, not a property he claims for Halo 2).
- **The film's own reading.** E02's last line ("naming states is cheap; the rules between them are the work") is labelled on the card as the film's reading, not the sources' words.
- **Considered and dropped.** Pac-Man's ghosts. The Programmers at Work interview with Toru Iwatani (Lammers, 1986) could no longer be read at its live address, and its archived copy could not be fetched in this session. Its wording could not be checked, so the film does not use it (FACTCHECK.md, X9).

The same two sources are credited in the assignment folder's `SOURCES.md`.

## Art, voice and music

- **The game's look** is what the game shows: shuai-z's Rudy, made from their own Assignment 2 art (`../../SOURCES.md`, "Assets"), and the scorpion and the stretch, which are greybox shapes drawn in code. The teaching projects are greybox only. The film adds no art of its own beyond its cards.
- **Voice.** All narration is Kokoro-82M (kokoro-onnx 0.6.1), voice `am_onyx`, "Liam, in for Bear", generated locally. Liam is the narrator, not a character in the game. No human voice is used, and nobody is impersonated.
- **Sound.** Under 1.0× footage, the gameplay beats carry the game's own sound from the takes, 11 dB down, beneath the narration. The film adds no music. The outro is spoken, with no jingle (OUTRO-LOCK).

## Corrections made while building (DOUBLE-CHECK LAW)

- **`play-01` was first marked void.** `frozen.py` reported 165 repeated images where the drawn state had changed. The changing value was a DEFEATED scorpion's tick count, which its label stops at 24/24 (`scorpion_debug.gd:55`). With that rule added, none remained, and the frames were also checked by eye (CAPTURE.md).
- **A teaching crop cut the F3 label.** The teaching camera follows the stand-in, so the enlarged region moved to x 1500. Every crop's first, middle and last frame is in `_qc/crops.png`.
- **The sword pickup assertion** first found the Level 1 gear change at frame 183. It now asserts the stretch's pickup at frame 1018.
- **A wrong claim, corrected.** The first draft of BVD1 said nobody had judged the tell or the chase. `TEST-REPORT.md` records that shuai-z judged both in the 4a playtest: the ripple warns in time, and the chase is fair and escapable. The card and the narration now say so and add that no learner has judged them. BVD1's narration was generated again.
- **Pronunciation.** In the first narration, Kokoro spelled "F.E.A.R." letter by letter, misread "A I" and dropped the possessive in "Halo 2's". The narration now says "Fear", "AI" and "the AI of Halo 2". The cards keep the written forms.
- **Pac-Man dropped**, as above.
- **Terminal cards** broke words across lines. They now wrap at word boundaries.
- **S03's narration** was shortened after it was first generated, so that the footage carries it with a short hold; it was generated and built again.
- **An independent fact-check before the final render.** A subagent, given the sheet, the cards and the repository but not this log, found 13 claims that said more than the record. Each was checked against its file or log line and reworded; eleven narrations were voiced again and every beat rendered again. Among them: Isla's container is a goal ("hopefully"), not a claim that Halo 2's AI was built for scalability; the scorpion senses where Rudy was the tick before; at 30 fps the footage draws every other tick, so the labels no longer name counts it never shows; the territory's range was shuai-z's idea and its stop and 300 px were Claude's proposal; the rule tests place Rudy as printed fixtures in 12 of 15 logs; the tutorial's prose is shuai-z's and its 7 labelled notes are Claude's. The full list is `_qc/DEFECTS.md`, row 10.

## Tools used to make the film

| Tool | Version | Use |
| --- | --- | --- |
| Brutalist toolkit (`brutalist.art`), skill `godot-waikthrough` + `walker` | checkout `ecb63431`; Remotion 4.0.535 as installed (the toolkit reported 4.0.549 as latest; the toolkit was not upgraded, as for the Assignment 7 film) | the beat-sheet contract, the Remotion scenes, the Kokoro wrapper, the compiler, the gates, `./art godot-waikthrough --check` |
| Kokoro-82M via kokoro-onnx, voice `am_onyx` | 0.6.1 | all narration, free and local |
| Godot | 4.7.2.stable.official.ed1daf0bf | the Movie Maker takes on isolated copies |
| FFmpeg; Python 3 with Pillow, NumPy and pypdf | FFmpeg 9.0.2, Python 3.13.5, Pillow 10.4.0, NumPy 2.1.3, pypdf 6.14.2 | encoding, the stills, the per-beat mix, reading the Orkin PDF |
| Fonts | the toolkit's Inter and PT Mono; macOS Hiragino Sans GB for the Chinese quotations | the stills |
| Claude Code | 2.1.339, Claude Opus 5.5 | everything in this folder |

`tools/build_reel.py` started as a copy of the Assignment 7 film's (`../../../assignment-7/youtube/claude-liam-walker-rudy-animation/tools/`). The other scripts in `tools/` and `capture/` were written for this film. No paid service, image generator or stock media was used. Claude uploaded and published nothing.
