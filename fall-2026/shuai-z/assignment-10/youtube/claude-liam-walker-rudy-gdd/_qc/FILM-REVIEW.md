# FILM-REVIEW — Walker Rudy's GDD, Checked Against the Game.

Claude Code's review of the master, 2026-12-20. shuai-z then watched the final export the same day: "看完了，没问题" ("watched it, no problem"), as `../README.md` records.

**The master:** `../exports/landscape/claude-liam-walker-rudy-gdd.mp4`, SHA-256 `21a17d678788512bb418b4bfc282f8aab860f6b39024b185a64bd62da30e1207`, 668.133 s (the sheet: 667.900 s; +0.233 s from frame rounding at 28 cuts), 3840 × 2160 H.264 at 30 fps, AAC 48 kHz stereo.

## Gates and checks

| Check | When | Result |
| --- | --- | --- |
| `./art godot-gdd --check` | before the render and on the master's sheet | PASS: 20 sections, 16 excerpts, 25 evidence files |
| Preflight stills (`remotion_scenes.py --stills`) | before the 4K render | every changed beat looked at, at 95 %: no text clipped or outside its card |
| Gate T (`type_check.py`) | first step of `./art final` | first FAIL on G02, G06 and G13 (game art read as text; `DEFECTS.md` rows 22–23); then PASS, 28 beats, 0 FAIL |
| Gate V | inside `./art final` (`REPORT.md`, `contact_sheet.png`) | 56 frames, BLOCKER 0, MAJOR 0 |
| The master's verification (`claude-liam-walker-rudy-gdd.verified.json`) | end of `./art final` | status ready; the SHA-256 above |
| `tools/images.py --strip`, `--check` | after the cut | 7 images stripped from `beat_sheet.json`, each hash checked |

## What Claude looked at

- **Frames.** `tools/sample_master.py` took frames at 10, 50 and 90 % of every beat (`frames/`, not in git). Claude looked at all 84 frames. Every chip, label and source line sits inside the title-safe area. Every gameplay frame carries `SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST`, and every frame of Levels 2–6 carries `LEVELS 2–6: STAND-IN ART DRAWN BY CLAUDE'S CODE`. The replays carry their speed. The status chips read as the sheet gives them. B01's correction to "has one of four labels." shows at 50 and 90 %. The outro card is the toolkit's.
- **Sound.** EBU R128 per beat: −25.4 to −24.2 LUFS for the narration, and −22.0 for the spoken outro; the true peak is at most −2.8 dBFS, so no beat clips. The gameplay beats are built muted, and their loudness matches the narration's: narration only. Claude did not listen to the master; shuai-z's watch covers that.
- **Known nit.** BHTF's card and narration word one phrase differently (`DEFECTS.md` row 24).

## Not checked by Claude

Whether the film reads well at speed, whether Liam's delivery is clear, and the audio across every transition: that was shuai-z's watch of the final export, which the assignment asks for (above).
