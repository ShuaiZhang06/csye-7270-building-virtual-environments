# FILM-REVIEW — Walker Rudy, finished: six levels, a scorpion, and a save that survives

Claude Code (Claude Opus 5.5) reviewed the master on 2026-12-20 and drafted this file. Its review is of stills and measurements; shuai-z's viewing, below, is the review that counts.

**Master:** `exports/landscape/claude-liam-walker-rudy-walkthrough.mp4`. It is not in git, because MP4s and files over 25 MB stay out.
- 447.8 s (7 min 28 s), 13,434 frames.
- Video: 3840 × 2160, H.264 High, 30 fps, yuv420p.
- Audio: AAC-LC, 48 kHz, stereo.
- 354,628,543 bytes.
- SHA-256 `367d0cae5f50f68a637095a1e8c04a159ad2b3715d958c4355ea6c0524262d74`. The toolkit's receipt has the same hash (`exports/landscape/claude-liam-walker-rudy-walkthrough.verified.json`, status `ready`).

The film shows `fall-2026/shuai-z/assignment-10/` at `ea2b9a47`. `game/`, `teach/` and `scripts/` are unchanged since `5da58145` (`git diff --stat 5da58145 ea2b9a47` over them is empty).

**Segments** (`SHOTLIST.md`): open 40.2 s, play 296.0 s, close 111.4 s.

The master is 0.23 s longer than the sheet's durations added up. Each beat's media is cut to whole frames, and the compile joins them. The sampling below used the sheet's times, so its last frames land up to 0.23 s earlier than the times named.

## Gates

| Gate | When | Result |
| --- | --- | --- |
| `./art godot-waikthrough --check` | before the scene render, and again after the master | PASS both times (`_check.log`, `_check2.log`; the build logs are not in git). 23 implemented features, 23 evidence intervals. Two captures at 3840 × 2160: launch-1 192.9 s, launch-2 30.633 s. Their SHA-256 values match `coverage.json` |
| Preflight stills (`remotion_scenes.py --stills`) | before the render: the seven Remotion beats (B00, B01, BVD1–BVD3, BHTF, BOUT) | looked at; nothing clipped, no change needed |
| Gate T (`type_check.py`) | first step of `./art final` | PASS; 24 of 24 slots filled |
| Gate V (`final_frame_check.py`) | on the compiled candidate | passed on the first compile. 48 frames, 0 BLOCKER, 0 MAJOR. Every declared text region was measured, on G01–G15, S01 and S02 (`REPORT.md`, `contact_sheet.png`) |

## Corrections made before the master

[`DEFECTS.md`](DEFECTS.md), rows 1–10, gives each defect, its cause and its fix.

**Rows 1–4: the captures.** The checks first refused three things:
- the OGV's empty packets;
- one frame of the F3 view;
- launch-2's first window, which lost the focus.

The first encode of launch-2 also came out 22 frames short. Each was fixed before any beat was built (`CAPTURE.md`).

**Found by reading or looking.** No gate would have caught these:
- **Row 5, claims.** An independent fact-check by a subagent found 21 places where the narration or a card said more than the record. 19 were reworded and every beat was voiced again. 2 were kept, with reasons (`FACTCHECK.md`).
- **Row 6, G05.** The narration was too long for its footage, and was cut to 30 words.
- **Rows 7–9, the stills and crops:**
  - the chart's threshold labels;
  - the enlarged crops, which would have hidden the ground under the chips;
  - the save card's overflow.
- **Row 10, a word.** Kokoro reads "read" in the past tense as "reed", so it is no longer spoken.

## What I looked at in the master

`tools/sample_master.py` took three frames of every beat from the master itself, at 10, 50 and 90 % of its slot. That is 72 frames in six contact sheets (`_qc/frames/`, not in git), and I looked at every one. I also took extra frames at two places: B00 at 0.3–5 s, and G07 from 178 to 186.5 s.

**Gameplay beats (G01–G15).**
- Every frame carries `SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST`.
- From G02 on, frames of Levels 2–6 also carry `LEVELS 2–6: STAND-IN ART DRAWN IN CODE · NOT THE FINAL IMAGES`. Launch-2's frames, all in Level 1, carry no stand-in chip, and they should not.
- The provenance chip names the take and its frame range.
- The chips never touch.
- In G13 they move to the top, so the pause screen's two rows of keys stay clear at the bottom.

**Replays.** Each one is labelled with what it shows:
- G04: ¼× and ½×, enlarged 2×;
- G05: ¼× and ½×, enlarged 1.5×;
- G12: ½×, enlarged 1.5×;
- G13: ½×;
- G15: `REPLAY · ENLARGED 2×`. This one plays at normal speed, so its label names no speed (`tools/make_sheet.py:290`).

In the enlarged replays, F3's text is readable: "BURIED Rudy 331 px", "out 1.20 / 1.27 s".

**Dark frames.** G07's and G08's 90 % frames are nearly black. I looked at G07 from 178 to 186.5 s:
1. the goal line "3 archers left on this ship";
2. Archer D stomped on yard B1;
3. Rudy at the lit circle;
4. the game's own fade;
5. the card, "Time 20.10 s · Best 20.10 s · New best".

G08's dark frame shows Level 5's circle at the far gate under the same fade. That is engine footage, not a gap in the film. `frozen.py` and `compare.py` passed on both takes.

**Cards (S01, S02, BVD1–BVD3).**
- Nothing clipped.
- S01's two threshold labels are clear of the curve.
- S02 prints all six levels of the capture's save, with its size, its SHA-256 and the line about shuai-z's save.
- BVD1–BVD3 each fit their four points.

**Bookends.**
- **B00.** Liam's first sentences say the prompt is "an illustrative reconstruction, not something anyone typed". The on-screen line "reconstructed prompt — illustrative, not a transcript…" appears once the prompt is typed: it is not there at 2.0 s and is there at 3.0 s. Until then the prompt is being typed, with only the spoken label, as in Assignment 9's opening.
- **BHTF.** The prompt is complete by its middle frame, with "paste this into your own Claude session…".
- **BOUT.** The exact title and @NikBearBrown, with no subline and no jingle.

**Held frames:** none (`held_final_frames` is 0 in every beat).

**Not checked by me: the film in motion.** I looked at stills, not at playback. A flicker, a stutter or a cut that lands badly between two sampled frames would not show here.

## Sound

**Only narration.** The two take MP4s have no audio stream (`ffprobe`). `tools/build_reel.py` builds each beat's mix from Kokoro's narration alone, and the compile takes those mixes as the film's sound. No game sound, no music and no outro jingle are in the master.

**Loudness,** EBU R128 on the master:
- integrated −24.4 LUFS;
- loudness range 7.3 LU;
- true peak −2.6 dBFS.

Per beat it runs from −24.9 to −23.3 LUFS, with the spoken outro at −22.8 (`_sample.log`, not in git). No beat clips.

**Pauses.** The master has 20 stretches quieter than −50 dB for 1.5 s or more, about 98 s in all. Nine are joins between beats, or the outro's tail, from 1.5 to 2.6 s each. The others are gameplay running past the narration at its own speed. The film never retimes play to fit a line, and it is muted, so these stretches are silent:

| Beat | Silent at its end |
| --- | --- |
| G10, Voss | 13.4 s |
| G08, Level 5 | 10.7 s |
| G09, Level 6's approach | 10.7 s |
| G07, Level 4 | 9.7 s |
| G11 | 6.7 s |
| G14 | 6.7 s |
| G06 | 5.8 s |
| G01, G02, G03 | 4.3–5.0 s each |
| G15 | 3.1 s |

How these read is for the viewer to judge.

**Not checked by me:** how the film sounds to a listener. That covers pronunciation beyond row 10's fix and pacing. I measured the audio; I did not listen to it.

## shuai-z's viewing

**2026-12-20 (recorded by Claude Code, at shuai-z's request).** shuai-z watched the master (SHA-256 `367d0cae…24262d74`) and reported: "看完了，没问题" (Claude's translation: "I have watched it; no problem."). They did not say point by point what they checked, so this records the film as watched and accepted. That includes the silent stretches and the opening's first seconds, which Claude had asked them to watch for.
