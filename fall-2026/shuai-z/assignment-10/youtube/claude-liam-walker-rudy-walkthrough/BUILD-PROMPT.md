# BUILD-PROMPT — rebuild this film end to end

Paste this into Claude Code with `brutalist.art` and this course repository both available. It rebuilds the film from the recorded captures. It never records again unless asked, never edits `assignment-10/game/`, `teach/`, `scripts/` or `tools/`, never opens shuai-z's real save, never calls a paid service and never publishes.

```text
Rebuild the godot-waikthrough film in fall-2026/shuai-z/assignment-10/youtube/claude-liam-walker-rudy-walkthrough with the
walker modifier, following brutalist.art/skills/make/godot-waikthrough/SKILL.md. Do not change anything in assignment-10 outside
that folder.

1. Confirm `git diff ea2b9a47 -- fall-2026/shuai-z/assignment-10/game` is empty. If it is not, stop: the film describes
   ea2b9a47 (game/ unchanged since 5da58145), and coverage.json's build_id is the hash of that tree.
2. Confirm capture/launch-1.mp4 and capture/launch-2.mp4 match the SHA-256 values in coverage.json. They are not in git; ask
   shuai-z for them, or record them again (below).
3. From the reel folder:
     python3 tools/make_sheet.py          # the beat sheet; asserts every frame fact against capture/*-run.log
     python3 tools/make_stills.py         # the scorpion's log chart and the save-file card, from the logs and the capture's save
4. From brutalist.art:
     python3 runtime/scripts/generate_audio_kokoro.py <REEL>     # Liam, Kokoro am_onyx, free and local
5. From the reel folder:
     python3 tools/build_reel.py          # durations, cue times, the gameplay and still media, the narration-only mix
     python3 tools/make_coverage.py       # coverage.json: build_id, capture hashes, features with frame intervals
     python3 tools/make_docs.py           # SHOTLIST, RIFF, PROMPTS
6. From brutalist.art:
     ./art godot-waikthrough --check <REEL>                       # must PASS
     python3 runtime/scripts/remotion_scenes.py <REEL> --stills   # preflight: nothing clipped
     python3 runtime/scripts/remotion_scenes.py <REEL> --force
     ./art final <REEL> --height 2160 --fps 30 --out <REEL>/exports/landscape
     ./art godot-waikthrough --check <REEL>
7. Visual QC: sample the master at every beat (every label and chip inside the safe area, the enlarged replays, the cards, the
   outro card), listen across every transition, and log defects in _qc/DEFECTS.md (not _qc/REPORT.md, which Gate V writes).
   Fix causes, then render again. The film is muted apart from Liam: no game sound, no music, no outro jingle.
8. Report the 4K MP4's absolute path, its SHA-256, its duration, the gate results and the limits. Do not upload, publish or push.

To record the captures again (only if game/ changed, and only after asking shuai-z): follow CAPTURE.md exactly. Use an isolated
copy of game/ outside the repository, with its own HOME, never ../play-home, ../play-home-final or ../scratch-home, and only the
changes in capture/game-project.godot.diff and the driver. Hash shuai-z's real save before and after and never read it. Run each
take's dry run, then capture/takes.sh (EXT=ogv), which waits while any other Movie Maker take runs, records each take always on
top in a 3840x2160 window at 60 fps, and checks it with frozen.py and compare.py. Leave the screen alone while it runs. Then
check the logs' frame numbers against the pixels, and update the frames asserted in tools/make_sheet.py, tools/make_stills.py
and tools/make_coverage.py before step 3.
```
