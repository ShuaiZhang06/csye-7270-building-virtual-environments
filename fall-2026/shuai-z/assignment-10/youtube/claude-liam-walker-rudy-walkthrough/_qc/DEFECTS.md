# DEFECTS — Walker Rudy, finished: six levels, a scorpion, and a save that survives

Claude Code's defect log for this film, 2026-12-20: each defect found, its cause, and the fix. Gate V (`final_frame_check.py`) writes its own report to `_qc/REPORT.md`; this log is kept apart from it, as Assignment 9's film learned to.

## The captures

| # | Where | Defect | Cause | Fix |
|---|---|---|---|---|
| 1 | `launch-1`, first `frozen.py` run | VOID: 10778 decoded frames against 11574 log frames | Godot's Ogg Theora writer stores a frame identical to the one before as an empty packet, which a decoder skips | `frozen.py` indexes an OGV's frames by packet time, requires each skipped time to be an empty packet, and counts it as a repeat (`CAPTURE.md`, item 1) |
| 2 | `launch-1`, second run | one repeat flagged where the drawn state changed, frame 3939 (F3 off) | the view's flag changed, but nothing was drawn by it: A was hidden, and B–D were 1608 px or more away | frames 3937–3943 decoded and looked at (identical); the check now counts the view only for a scorpion that is shown and within reach of the view (`CAPTURE.md`, item 2) |
| 3 | `launch-2`, first window | VOID, exit 2: the window lost the focus at frame 1294 while D was held; Godot released the key and the route parted from the dry run | unknown; Film 2 was not recording then | recorded again on an idle machine; the retake passed every check (`CAPTURE.md`, item 3) |
| 4 | `launch-2.mp4`, first encode | 897 frames, not 919 | the take ends with 44 empty packets, which `fps=60` cannot put back after the last full frame | `tpad` clones the last frame that many times, and the script checks the count; alignment checked frame by frame (`CAPTURE.md`, item 4) |

## Before the render

| # | Where | Defect | Cause | Fix |
|---|---|---|---|---|
| 5 | B00, B01, G01, G02, G04's label, G05, S01, G08, G09, G13, BVD1–BVD3, BHTF, the S02 and BVD1–BVD3 cards | an independent fact-check (a subagent given the sheet, the stills, the logs and the repository, not Claude's notes) found 21 claims that said more than the record. Among them: G08's wall "at 480 px a second" (it kept up with Rudy, 840 px behind, the code's other term); BVD2's "tests and shuai-z's play cover them" (F1 is only checked to start hidden; F9 only by play); the sounds all "ElevenLabs" (the jump is Firefly's); "focus from the first frame" (it is the second); "the levels' art is stand-ins" (Rudy and the props are Assignment 2's); "one line" of keys (two rows); "four cuts" (five swings, four land); "no death" and "no defect" said more broadly than the takes show; "against S7" (the card's line is Revision 2's decision F) | the first narration was written from memory of the rules, not each line against its source | 19 reworded to what the record supports, 2 kept with reasons (`FACTCHECK.md`, its "Corrected" column); the three claims the logs could not settle (beetle cuts, archers, the wall) checked in frames of the take (C1–C3); the sheet rebuilt and every beat voiced again |
| 6 | G05 | the shorter wording above was still over the 3.0 words a second budget (30 words for 10.2 s of footage) | the sheet's budget assumes a slower voice than Kokoro's | kept: Kokoro's reading is 8.21 s, which with the 0.3 s lead and 0.5 s tail fits the footage with 1.2 s to spare |
| 7 | S01 chart (`stills/scorpion-log.png`) | the 250 px and 450 px labels were crossed by the distance curve and the event lines | labels placed before the data | labels moved, drawn last, and asserted clear of the curve by 12 px on every frame |
| 8 | G04, G05 (enlarged replays) | at 2× the chips would cover the ground | a crop's lower edge too low | each crop keeps the ground above output y 1700; the jumps use 1.5×; G13's pause line could not be enlarged clear of the chips, so its replay is full-frame |
| 9 | S02 card | the file's lines ran past the panel (`assert y < 1620` failed at 1722) | the first layout re-printed the JSON | the file's own lines in a smaller mono font |
| 10 | S01, G15, BVD1, S02 | Kokoro reads past-tense "read" as "reed" | text-to-speech | reworded: "from the run log", "loaded from the file", "only hashed, never looked at" |
