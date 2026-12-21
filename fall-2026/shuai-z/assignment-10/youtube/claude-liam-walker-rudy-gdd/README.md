# Walker Rudy's GDD, Checked Against the Game. — Assignment 10, Film 2

The second defense film Assignment 10 requires: *godot-gdd*, "why it is specified that way". It was built with the Brutalist **`godot-gdd`** skill and its **`walker`** modifier. It reads GDD v3 section by section against the game, keeping tested, implemented, proposed and human decision pending apart:
1. **Open.** A reconstructed Claude prompt, labelled as illustrative, then the short version: every feature carries one of four labels, and not every feature is tested (B00, B01).
2. **The GDD, section by section.** All twenty `##` sections, each with an excerpt cut verbatim from `GDD.md`, its status, and the game's evidence beside it. Three beats show the game in play: the title, the levels, the save and Continue (G08); the scorpion's state machine with F3 on (G10); the audit's knock into the gap (G12). Module 14's choice is G09–G12, the save rules G07–G08, the export G18 (G01–G19).
3. **The pitch ledger.** The twelve "will exist" items of the Assignment 8 pitch, word for word, each with its prediction and outcome (L01, L02).
4. **Close.** Verdict, with the five Supervisory Capacities, each with one moment cited by commit; Your Turn; the regular spoken outro (BVD1–BVD3, BHTF, BOUT).

Liam narrates, in for Bear (local Kokoro `am_onyx`). The film is muted otherwise, by shuai-z's decision (SOURCES.md, "Sound"). No captions.

Claude Code (Claude Opus 5.5) built the film on 2026-12-20, from the work and records committed at `ea2b9a4`, and drafted this file. Claude recorded the gameplay at shuai-z's request ("开始做", "start building"). No human playtest is shown, and every gameplay frame says so.

**Source shown:** `fall-2026/shuai-z/assignment-10/` at `ea2b9a4` (`ea2b9a472fc8415af07ef19235b596256b78c875`). `git diff --stat 5da58145 ea2b9a4 -- game teach scripts` is empty, so the game is the one GDD v3 describes (it names `293869eb`, which changed only documents). Adding this folder changes no game or teaching file.

**Master:** `exports/landscape/claude-liam-walker-rudy-gdd.mp4`, not in git (MP4s and files over 25 MB stay out). 668.1 s (11 min 08 s); 3840 × 2160, H.264, 30 fps; AAC 48 kHz stereo, narration only; 134,695,485 bytes. SHA-256 `21a17d678788512bb418b4bfc282f8aab860f6b39024b185a64bd62da30e1207`. Gates and Claude's review of it: [`_qc/FILM-REVIEW.md`](_qc/FILM-REVIEW.md). Course media storage: [Google Drive](https://drive.google.com/file/d/1c24K24DlGpUWAadmuQCemujbD1ZABnND/view?usp=drive_link), uploaded by shuai-z. shuai-z watched the final export on 2026-12-20 and wrote, in this film's session: "看完了，没问题" ("watched it, no problem").

## The assignment's film requirements, and where they are

| Requirement (Assignment 10, "The two defense films") | Beats |
| --- | --- |
| Walk the GDD with game evidence, keeping proposed, implemented, tested and human-decision-pending apart | G01 defines the four labels from the GDD's own text; every body beat carries one status, and the comparison beats split a row into what is tested and what is pending (G02–G06, G11, G13–G17, G19). `GDD-COVERAGE.md` maps all 20 sections, with none left out |
| Walk the pitch ledger: what the Assignment 8 pitch said would exist, and what happened to each | L01 (items 1–6), L02 (items 7–12 and "Changes from v2"): predicted 2/5/5 before the first run (`799317c2`), outcome 3/8/1 |
| Explain the technique as it now works in the finished game | G09 (why a state machine; S-09), G10 (in play, F3 on: wake, chase, territory, give up, burrow), G11 (the audit, which measures and asserts nothing), G12 (the knock into the gap in Level 3) |
| Explain the save rules | G07 (S1–S10, committed before the save code), G08 (in play: a fresh home, the card's "New best", the relaunch and Continue) |
| Explain the export state claimed, with its evidence | G18 (source-ready: the preset, the pack listing, the release export's error), G19 (R-03 open) |
| The Verdict names the five Supervisory Capacities, each with one concrete moment cited by tag or commit | BVD2: PA (`87f8af90`, Revision 8), PF (`799317c2` before `d8074a21`), TO (`19eab4c1` to `5da58145`; `495c6916`). BVD3: IJ (`aedfd87d`), EI (`c9dee6b3`, `a7994213`, `5da58145`). All five are as `../../FRICTIONAL.md` records them |
| Walker opening/summary; Verdict → Your Turn → regular outro | B00, B01 · BVD1–BVD3, BHTF, BOUT |
| Reconstructed views and held frames labelled | "reconstructed prompt — illustrative, not a transcript" in B00; "Reconstructed reading view" on every GDD excerpt; "RECONSTRUCTED VIEW" on the export card; `SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST` on every gameplay frame; `LEVELS 2–6: STAND-IN ART DRAWN BY CLAUDE'S CODE` wherever they show; `REPLAY …×` and `HELD FINAL FRAME` where they apply |
| Native 4K landscape rendering and the skill's checks; the final export watched | 3840 × 2160, 30 fps; `./art godot-gdd --check` and Gate V; shuai-z's watch is recorded below |
| Showing the submitted revision | `ea2b9a4`, on every excerpt's source line, in B00 and BVD3 |

## How the film grew from the plan

shuai-z approved a plan of 25 beats and two takes. The film has 28 beats and three takes:
- **28 beats.** G07, G09 and G11 each gained a gameplay beat after it (G08, G10, G12), so each rule is followed by the game doing it. Every later beat's number moved up.
- **A third take, `gdd-03`.** `gdd-01` stops after Level 2's card, and `gdd-02` relaunches into Level 3 for the scorpion. `gdd-03` relaunches again to show Scorpion D's knock into the gap with the sword, for G12.

CAPTURE.md gives the takes, their logs and their checks.

## One change to the toolkit

The first `./art final` stopped at Gate T, its type check. In G02, G06 and G13 it read game art inside the GDD's figures as text: portal rings, spikes and arena floors as small or low-contrast letters, and in figure 5 the ship's hull around its crates and archer as two labels stacked on each other (`_qc/DEFECTS.md`, rows 22 and 23).
- **G02 and G06** became cards, with the narration unchanged, and pass. Level 1 is still seen in G08's take, and Level 6 in G13's figure grid.
- **G13** keeps figures 2–8. shuai-z chose "Add the toolkit exemption". Claude added `GodotDesignFigure` to the pattern names that §8.6b, the overlap check, skips, in `brutalist.art/runtime/scripts/type_check.py`, with a comment giving the reason. That pattern was already exempt from §8.1, §8.3 and §8.3b, because it holds engine captures, not designed type. Its title, status tag, cards and source line are still checked by every rule. The change is local to the toolkit's checkout and not committed there.

The line lives only in shuai-z's local checkout of `brutalist.art`, which stays at `ecb63431` with this one change uncommitted. It is saved here as [`tools/brutalist-type_check-exemption.patch`](tools/brutalist-type_check-exemption.patch) (`git -C brutalist.art apply` it to rebuild); an unpatched toolkit stops this film's `./art final` at Gate T on G13.

Gate T then passed all 28 beats.

## The evidence chain

| File | What it is |
| --- | --- |
| [`gdd-evidence.json`](gdd-evidence.json) | the skill's contract: the GDD's SHA-256, all 20 sections mapped to beats, the 16 excerpts with their line ranges, and the 25 evidence files with their SHA-256, method and what each supports |
| [`GDD-COVERAGE.md`](GDD-COVERAGE.md) | the same, readable: every section, its beat, its status, its evidence |
| [`capture/`](capture) | the film-only driver, the copy's one `project.godot` change, the take script and its checks, the dry-run and window logs, and the void attempts (`capture/void/`). The MP4s are not in git |
| [`CAPTURE.md`](CAPTURE.md) | how the takes were recorded, on an isolated copy with its own `HOME`; the void attempts and why; the real save's hash before and after |
| [`evidence/`](evidence) | the files the cards are drawn from: the audit's record, the export logs and listing, the README's pitch ledger |
| [`SHOTLIST.md`](SHOTLIST.md) · [`RIFF.md`](RIFF.md) · [`PROMPTS.md`](PROMPTS.md) | readable views of the sheet: the beats and their timing, each beat's status and how to test it, the prompts |
| [`FACTCHECK.md`](FACTCHECK.md) · [`SOURCES.md`](SOURCES.md) | every claim with its source, and what an independent fact-check changed; the film's sources, tools and corrections |
| [`beat_sheet.json`](beat_sheet.json) · [`tools/`](tools) | the beat sheet, and the scripts that build the stills, the sheet, the media and mix, the evidence contract and the docs |
| [`stills/`](stills) | every card and figure the film shows |
| [`BUILD-PROMPT.md`](BUILD-PROMPT.md) | the paste-ready rebuild |
| [`_qc/`](_qc) | Gate V's report and contact sheet (written by the gate), Claude's defect log (`DEFECTS.md`) and review of the master (`FILM-REVIEW.md`). The sampled frames (`_qc/frames/`) are not in git |

## Honesty boundary

- **The GDD.** Every excerpt is cut from `GDD.md` by line and checked against it. The film does not edit the GDD. Where the GDD has gone out of date, or says more than the game, the film says so; FACTCHECK.md lists those places for shuai-z.
- **Gameplay.** The real main scene, rendered natively at 3840 × 2160 by Movie Maker on an isolated copy outside the repository, with its own `HOME`, and **scripted input**: key events only, from a film-only driver that never calls a game method or sets state. Every frame says so. Claude ran the takes at shuai-z's request. shuai-z's real save was hashed before and after, never read, and is unchanged (CAPTURE.md).
- **Art.** Levels 2–6 are stand-ins drawn by Claude's code, labelled on every frame that shows them.
- **Human judgments.** shuai-z's words are quoted from the committed records, in Chinese with Claude Code's translation as the record gives it. The film adds no human judgment of its own, and shows no pending item as settled.
- **The Verdict's moments** are FRICTIONAL.md's, each with its commit.
