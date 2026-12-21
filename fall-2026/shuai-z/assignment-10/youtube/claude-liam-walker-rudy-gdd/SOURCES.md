# SOURCES — claude-liam-walker-rudy-gdd

Claude Code (Claude Opus 5.5) built this film and drafted this file on 2026-12-20. The Assignment 10 session working for shuai-z asked for it: Film 2 of the assignment, *godot-gdd*, made with the Brutalist `godot-gdd` skill and its `walker` modifier. That request set the rules the film follows: captures only on an isolated copy with its own `HOME`, the real save hashed and never read, input only as key events, every gameplay frame labelled, shuai-z's judgments quoted only from the committed record, and no edit to any file outside this folder. Claude proposed the title, the beats, the five Verdict moments and the takes in Chinese; shuai-z approved them with "开始做" ("start building").

## What the film shows

| Evidence | Source | Identity |
| --- | --- | --- |
| The document, every excerpt (G01–G07, G09, G11, G13–G19) | `../../GDD.md` v3, cut by line number from the committed file by `tools/make_sheet.py`; `./art godot-gdd --check` compares each excerpt with those lines | SHA-256 `9d658dcc5f179597277cccde9d85a87f02ce7cc48018664be5cda4ea53731469`; it describes the game at `293869eb` |
| The game the film shows | `assignment-10/` at `ea2b9a4` (`ea2b9a472fc8415af07ef19235b596256b78c875`); `game/`, `teach/` and `scripts/` are unchanged since `5da58145`, so it is the game GDD v3 describes | `git diff --stat 5da58145 ea2b9a4 -- game teach scripts` is empty |
| The game in play (G08, G10, G12) | `capture/gdd-01.mp4`, `gdd-02.mp4`, `gdd-03.mp4` and the 60 fps encodes for the replays: Godot Movie Maker takes of the real main scene on an isolated copy, with scripted input from `capture/film_driver.gd` | CAPTURE.md, with each MP4's SHA-256; the run logs are in `gdd-evidence.json` |
| The GDD's figures (G13, G14, G15) | `../../figures/`, copied byte for byte (`stills/level-2.jpg`, `rudy.jpg`) or tiled unaltered (`stills/world-sheet.jpg`) by `tools/make_stills.py` | hashes in `gdd-evidence.json` |
| The audit chart (G11) | drawn by `tools/make_stills.py` from the audit's record, `evidence/audit-run1-what-it-measured.md`, itself extracted from `HANDOFF.md` at `19eab4c1`, `TEST-REPORT.md` and `GDD.md` | each phrase asserted by the script |
| The export card (G18) | a reconstructed view, labelled so, drawn by `tools/make_stills.py` from `evidence/export_presets.cfg`, `export_pack.log`, `pack_listing.txt`, `pack_sha.txt` and `export_release.log`, copied from `../../evidence/clean-clone-aedfd87d/logs-export-rerun/` and `../../game/export_presets.cfg` | hashes in `gdd-evidence.json` |
| The pitch ledger (L01, L02) | `../../README.md`, "The pitch ledger" (copied to `evidence/readme-pitch-ledger.md`), and `../../CHANGE-BRIEF.md` section 5 for the predictions (`799317c2`) | `stills/ledger-1.png`, `ledger-2.png` |
| shuai-z's words (G11, G19, BVD2, BVD3) | `../../FRICTIONAL.md` and `../../GDD.md`, quoted with Claude Code's translation as the record gives it | FACTCHECK.md |
| The Verdict's five moments (BVD2, BVD3) | `../../FRICTIONAL.md`, each with the commit it names | FACTCHECK.md |

Every still is composed by `tools/make_stills.py` from these files; the script places, scales and labels them. No frame of the GDD's figures is retouched.

## Art, voice and sound

- **The game's look** is what the game shows. Rudy, Level 1, the goblin, the hearts and the props are Assignment 2's generated art (Gemini app; `../../SOURCES.md`, "Assets"). Levels 2–6 are 81 **stand-ins drawn by Claude's code** (`tools/draw_stand_ins.py`), labelled on every frame that shows them: `LEVELS 2–6: STAND-IN ART DRAWN BY CLAUDE'S CODE`. The scorpion is Assignment 9's, drawn in its scene as polygons (`game/content/scorpion/scorpion.tscn`; `../../../assignment-9/SOURCES.md`: "greybox shapes drawn by the engine"). The film adds no art of its own beyond its cards and the mascot of the toolkit's outro.
- **Voice.** All narration is Kokoro-82M (kokoro-onnx 0.6.1), voice `am_onyx`, "Liam, in for Bear", generated locally. Liam is the narrator, not a character in the game. No human voice is used, and nobody is impersonated. "Kumusta" is given its pronunciation in the sheet's `metadata.pronounce`.
- **Sound.** The film is **muted**: no game audio and no music, only the narration. This is shuai-z's decision, "影片静音" ("the film muted"), typed in the main Assignment 10 session on 2026-12-20, after `ef6fbf88`, in answer to how the films should handle sound; the session that asked for this film relayed it. No committed file records it before this one. It follows from the ElevenLabs free plan's terms (`../../SOURCES.md`, "Generative models and their terms"): a film that plays the game's sound must carry "elevenlabs.io" or "11.ai" in its title, or mute the game. Muted, the title needs neither. The outro is spoken, with no jingle (OUTRO-LOCK).

## Corrections made while building (DOUBLE-CHECK LAW)

The full list, with causes and fixes, is `_qc/DEFECTS.md`. In short:
- **Labels lagged a frame at each cut.** The overlays' enable times are now shifted by half a frame.
- **Footage and narration drifted.** G08, G10 and G12 were retimed to the footage and their narration rewritten to it, so no long hold is needed; the holds left are labelled.
- **A distance was misstated.** G10's first observation said A "stops 473.7 px away"; Rudy releases A at 473.7 px and slides on to 506.3 px. The text was corrected and the build asserts both numbers.
- **Text overflowed its cards** in G06, G09, G13, G14, G15, G18 and L01 at the preflight. Each was shortened and checked again.
- **B01's correction never fired**, because its trigger held punctuation. It now corrects "is tested." to "has one of four labels."
- **A translation drifted** from FRICTIONAL.md's: BVD2 now has "there is", as the record does.
- **The scorpion was called real art** on G15's first card. It is Assignment 9's polygons; the card now says so.
- **Gate T read game art as text.** In G02 (figure 1) and G06 (figure 8), the typography gate measured the teleport circle, the spikes and the arena floor inside the figures as low-contrast, undersized or overlapping text. G02 and G06 became card boards with no figure; Level 1 is in play in G08, and figure 8 is in G13's grid.
- **An independent fact-check** (a separate Claude Code subagent, given the narration and the record but not Claude's reasoning) found 33 places where the film said more than, or something other than, the record. Claude checked each against the files, and every one held. The film was corrected before its final render: among them Rudy stood 22.4 px from the gap in gdd-03, not 46; Voss was beaten in at least two recorded runs; rudy.gd, not take_hit(), is the one writer of hearts and gear; Runs 7 and 8 came after Level 6; the clean-clone rehearsal passed after one fix. FACTCHECK.md lists every claim with its source.

## Tools used to make the film

| Tool | Version | Use |
| --- | --- | --- |
| Brutalist toolkit (`brutalist.art`), skill `godot-gdd` + `walker` | checkout `ecb63431`; Remotion 4.0.535 as installed (the toolkit reported 4.0.550 as latest; it was not upgraded, as for the Assignment 9 film) | the beat-sheet contract, the Remotion scenes, the Kokoro wrapper, the compiler, the gates, `./art godot-gdd --check`. One local change, on shuai-z's word: Gate T's §8.6b overlap check now exempts `GodotDesignFigure`, as its other image checks already did (`_qc/DEFECTS.md`, row 23); not committed in the toolkit |
| Kokoro-82M via kokoro-onnx, voice `am_onyx` | 0.6.1 | all narration, free and local |
| Godot | 4.7.2.stable.official.ed1daf0bf | the Movie Maker takes on the isolated copy |
| FFmpeg; Python 3 with Pillow | FFmpeg 9.0.2, Python 3.13.5, Pillow 10.4.0 | encoding, the stills, the per-beat media and mix |
| Claude Code | 2.1.353, Claude Opus 5.5 | everything in this folder |

`tools/build_reel.py`, `tools/common.py` and `tools/make_docs.py` started as copies of the Assignment 9 film's (`../../../assignment-9/youtube/claude-liam-walker-rudy-scorpion/tools/`); `capture/frozen.py`, `compare.py` and the driver's design follow that film's. The other scripts were written for this film. No paid service, image generator or stock media was used. Claude uploaded and published nothing.
