# BUILD-PROMPT — rebuild this film end to end

Paste this into Claude Code with `brutalist.art` and this course repository both available. It rebuilds the film from the recorded captures. It never records again unless asked, never edits `assignment-9/game/` or `teach/`, never calls a paid service and never publishes.

```text
Rebuild the godot-waikthrough film in fall-2026/shuai-z/assignment-9/youtube/claude-liam-walker-rudy-scorpion with the walker
modifier, following brutalist.art/skills/make/godot-waikthrough/SKILL.md. Do not change assignment-9/game or assignment-9/teach.

1. Confirm `git diff 98906be9 -- fall-2026/shuai-z/assignment-9/game fall-2026/shuai-z/assignment-9/teach` is empty. If it is
   not, stop: the film describes 98906be9, and coverage.json's build_id is the hash of that tree.
2. Confirm capture/play-01.mp4, try-01.mp4 and try-02.mp4 match the SHA-256 values in coverage.json. They are not in git; ask
   shuai-z for them, or record them again (below).
3. From the reel folder:
     python3 tools/make_sheet.py          # the beat sheet; code excerpts cut from the committed files by line range; asserts every
                                          # frame fact against the run logs
     python3 tools/make_stills.py         # the eight evidence cards and the figure; asserts every quoted line is in its file
4. From brutalist.art:
     python3 runtime/scripts/generate_audio_kokoro.py <REEL>     # Liam, Kokoro am_onyx, free and local
5. From the reel folder:
     python3 tools/build_reel.py          # durations, cue times, the gameplay and still media, the per-beat mix (mix/*.wav)
     python3 tools/make_coverage.py       # coverage.json: build_id, capture hashes, 20 features with frame intervals
     python3 tools/make_docs.py           # SHOTLIST, RIFF, PROMPTS
6. From brutalist.art:
     ./art godot-waikthrough --check <REEL>                       # must PASS
     python3 runtime/scripts/remotion_scenes.py <REEL> --stills   # preflight: every cued code line on screen, nothing clipped
     python3 runtime/scripts/remotion_scenes.py <REEL> --force
     ./art final <REEL> --height 2160 --fps 30 --out <REEL>/exports/landscape
     ./art godot-waikthrough --check <REEL>
7. Visual QC: sample the master at every beat (code legibility, every label and chip inside the safe area, the enlarged replays,
   the outro card), listen across every transition, and log defects in _qc/DEFECTS.md (not _qc/REPORT.md, which Gate V writes). Fix causes, then render again.
8. Report the 4K MP4's absolute path, its SHA-256, its duration, the gate results and the limits. Do not upload, publish or push.

To record the captures again (only if game/ or teach/ changed, and only after asking shuai-z): follow CAPTURE.md exactly. Use
isolated copies, with only the changes in capture/*.diff and the two drivers. Run capture/takes.sh, which runs each take headless,
then always on top in a 3840x2160 window, and checks it with frozen.py and compare.py. Leave the screen alone while it runs. Then
check the logs' frame numbers against the pixels, and update the frame numbers asserted in tools/make_sheet.py and
tools/make_coverage.py before step 3.
```
