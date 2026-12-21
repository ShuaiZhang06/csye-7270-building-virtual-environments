# Walker Rudy, finished: six levels, a scorpion, and a save that survives — Assignment 10, Film 1

Film 1 of Assignment 10: the *godot-walkthrough*, what the finished game does. It was built with the Brutalist **`godot-waikthrough`** skill and its **`walker`** modifier, and runs in three segments:
1. **Open.** A reconstructed Claude prompt, labelled as illustrative, then what was actually built and its one limit, said up front (B00, B01).
2. **Play.** Two scripted launches of the real game, in order: the title, Levels 1–6, the scorpion with its debug view, a touch, Voss, the last card, then a second launch on the same save with Continue, the pause screen, a fall and Level 1's card with the first launch's best. Two cards from the record: the scorpion's eleven seconds from the run log, and the save file between the launches (G01–G15, S01, S02).
3. **Close.** Verdict, Your Turn, and the regular spoken outro (BVD1–BVD3, BHTF, BOUT).

Liam narrates, in for Bear (local Kokoro `am_onyx`). The film is otherwise muted: no game sound, no music, no outro jingle (shuai-z's decision, "影片静音"). No captions.

Claude Code (Claude Opus 5.5) built the film on 2026-12-20, from the work and records committed at `ea2b9a47`, and drafted this file. Claude recorded the gameplay at shuai-z's request ("开始录制", "start recording"). No human playtest is shown, and every gameplay frame says so.

**Source shown:** `fall-2026/shuai-z/assignment-10/` at `ea2b9a47` (`ea2b9a472fc8415af07ef19235b596256b78c875`). `game/`, `teach/` and `scripts/` are unchanged since `5da58145`, so the film shows the submitted game. Adding this folder changes no game file.

**Master:** `exports/landscape/claude-liam-walker-rudy-walkthrough.mp4`, not in git (MP4s and files over 25 MB stay out). 447.8 s (7 min 28 s), 13,434 frames; 3840 × 2160, H.264 High, 30 fps, yuv420p; AAC-LC, 48 kHz, stereo, narration only; 354,628,543 bytes. SHA-256 `367d0cae5f50f68a637095a1e8c04a159ad2b3715d958c4355ea6c0524262d74`, the same in the toolkit's receipt (`exports/landscape/claude-liam-walker-rudy-walkthrough.verified.json`, status `ready`). Segments: open 40.2 s, play 296.0 s, close 111.4 s. shuai-z watched it on 2026-12-20 and found no problem ([`_qc/FILM-REVIEW.md`](_qc/FILM-REVIEW.md)). Course media storage: [Google Drive](https://drive.google.com/file/d/1I5oG1JXynxM2D78g7MxUd4f0u7AV8Iu5/view?usp=drive_link), uploaded by shuai-z.

## The assignment's film requirements, and where they are

| Requirement (Assignment 10, Film 1 and both films) | Beats |
| --- | --- |
| What the finished game does: real play from launch | G01 (a fresh launch, no save: the title, New journey) to G11, then G12 (launched again) |
| The core loop | G01–G11: run, jump, stomp, cut, reach the circle, the card, Enter on to the next level |
| The earlier layers in context | G01 (Assignment 2's art), G02 (Assignment 6's sparks), G03 (Assignment 5's outline shader, Assignment 6's run dust, Assignment 7's clips), G04–G05 and S01 (Assignment 9's scorpion) |
| The game-AI technique doing its job in real play | G04 (F3's debug view: wake inside 250 px, emerge, chase, stop at its territory's edge, give up), G05 (a touch, then a stomp), S01 (the same eleven seconds from the run log), G06 (three more scorpions) |
| A failure and recovery | G05 (the touch takes the sword; the hit flash; he recovers and stomps it), G14 (a fall into a gap: a heart lost, back at the lit waystone) |
| Completion | G11 (Voss defeated, the last card, Enter back to the title) |
| The persisted data surviving a restart | G11 → G12 (closed and launched again on the same save folder: Continue), G15 (Level 1's card shows the first launch's best, 12.23 s), S02 (the file between the two launches) |
| Scripted-input captures labelled; they are not playtests | `SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST` on every gameplay frame; the verdict (BVD1) says what that leaves unproved |
| Walker opening and summary; Verdict → Your Turn → regular outro | B00, B01 · BVD1–BVD3, BHTF, BOUT |
| Reconstructed views and held frames labelled | B00's prompt: "reconstructed prompt — illustrative, not a transcript"; S01 "DIAGRAM · RECORDED LOG"; S02 "RECORDED FILE"; `REPLAY ¼×` or `½×` on every slowed replay, and `REPLAY` alone on G15's, which plays at normal speed; `ENLARGED …×` on every enlarged one; no held frame in the master |
| Native 4K landscape rendering and the skill's checks | the takes are Movie Maker at 3840 × 2160 (`CAPTURE.md`); the master is 3840 × 2160; `./art godot-waikthrough --check`, Gate T and Gate V ([`_qc/FILM-REVIEW.md`](_qc/FILM-REVIEW.md)) |
| Watch each final export | shuai-z watched the master on 2026-12-20: "看完了，没问题" ("I have watched it; no problem"), recorded in [`_qc/FILM-REVIEW.md`](_qc/FILM-REVIEW.md) |
| MP3, MP4, export packages and files over 25 MB out of GitHub | `.gitignore` in this folder; the master is on shuai-z's Google Drive (above); the takes stay on this machine. Neither is in git |

**Partial by approval.** What is in the game but in no beat (the shield block, the health pack's heal, M/N, F1, F9, and the pause menu's Restart level, Title and Quit) is listed in `coverage.json` (`not_shown_in_play`) with its reason, and said in BVD2. shuai-z approved this plan on 2026-12-20 before anything was recorded.

## The evidence chain

| File | What it is |
| --- | --- |
| [`capture/`](capture) | the film-only driver, the `project.godot` diff, the take script and its two checks, the dry-run and window logs, the capture's save and its facts. The MP4s and the OGV takes are not in git |
| [`CAPTURE.md`](CAPTURE.md) | how the takes were recorded; the four checks that failed first and their fixes; shuai-z's real save, hashed before and after and never opened |
| [`coverage.json`](coverage.json) | the walkthrough contract: the build ID, the two captures with their SHA-256, 23 features each with a frame interval and its beat, and 7 features not shown in play, each with its reason |
| [`SHOTLIST.md`](SHOTLIST.md) · [`RIFF.md`](RIFF.md) · [`PROMPTS.md`](PROMPTS.md) | readable views of the same, generated from the sheet and the coverage |
| [`FACTCHECK.md`](FACTCHECK.md) | every spoken or shown claim with its source, and what the independent fact-check corrected |
| [`beat_sheet.json`](beat_sheet.json) · [`tools/`](tools) | the beat sheet, and the scripts that build the sheet, the stills, the media and mix, the coverage and the docs |
| [`stills/`](stills) | the scorpion's log chart and the save-file card |
| [`BUILD-PROMPT.md`](BUILD-PROMPT.md) | the paste-ready rebuild |
| [`_qc/`](_qc) | Gate V's report and contact sheet (written by the gate), Claude's defect log (`DEFECTS.md`) and review of the master (`FILM-REVIEW.md`), and the replay contact sheet (`crops.png`) |

## Honesty boundary

- **Gameplay.** The real main scene, rendered natively at 3840 × 2160 by Movie Maker on an isolated copy of `game/` outside the repository, with **scripted input** from a film-only driver that presses the game's own keys. Every gameplay frame says so. Levels 2–6 are the walk test's routes; Level 6's fight is a bot's recorded tick counts, replayed, and G10 says so. Slowed replays carry their speed, a replay at normal speed says REPLAY, and enlarged regions say so.
- **Stand-in art.** From Level 2 on, each level's own art is stand-ins drawn in code by Claude; every such frame carries the chip `LEVELS 2–6: STAND-IN ART DRAWN IN CODE · NOT THE FINAL IMAGES`.
- **Cards.** S01 is a diagram drawn by the film's script from the run log, and S02 prints the capture's own save file; both are labelled. Neither is shuai-z's real save, which was hashed before and after and never opened.
- **Human checks.** The checks in the verdict are shuai-z's, reported from `TEST-REPORT.md` and `evidence/human-checks/`. The film adds no human judgement of its own.
- **Sound.** Muted apart from Liam: six of the game's seven sounds are ElevenLabs free-plan takes and its music a Suno free-plan track (`README.md`, generated assets).
