# BUILD-PROMPT — rebuild this film end to end

Paste this into Claude Code with `brutalist.art` and this course repository both available. It rebuilds the film from the recorded captures. It never records again unless asked, never edits anything in `assignment-10/` outside this folder, never reads the player's real save, never calls a paid service and never publishes.

```text
Rebuild the godot-gdd film in fall-2026/shuai-z/assignment-10/youtube/claude-liam-walker-rudy-gdd with the walker modifier,
following brutalist.art/skills/make/godot-gdd/SKILL.md. Edit nothing in assignment-10/ outside that folder. The film is muted:
narration only, no game audio, no music, no jingle.

1. Confirm `git diff --stat 5da58145 HEAD -- fall-2026/shuai-z/assignment-10/game fall-2026/shuai-z/assignment-10/teach
   fall-2026/shuai-z/assignment-10/scripts` is empty, and that the SHA-256 of assignment-10/GDD.md is
   9d658dcc5f179597277cccde9d85a87f02ce7cc48018664be5cda4ea53731469. If either differs, stop: the film shows ea2b9a4 and GDD v3.
2. Confirm capture/gdd-01.mp4, gdd-02.mp4, gdd-03.mp4, gdd-02-60.mp4 and gdd-03-60.mp4 match the SHA-256 values in CAPTURE.md.
   They are not in git; ask shuai-z for them, or record them again (below).
3. From the reel's tools/ folder:
     python3 make_stills.py      # the stills and evidence/ copies; asserts every quoted phrase is in its file
     python3 make_sheet.py       # beat_sheet.json; excerpts cut from GDD.md by line; asserts every tick, distance and
                                 # state it names against capture/*-run.log
4. From brutalist.art:
     python3 runtime/scripts/generate_audio_kokoro.py <REEL>     # Liam, Kokoro am_onyx, free and local
5. From the reel's tools/ folder:
     python3 build_reel.py       # durations, cue times, the gameplay media (muted), the per-beat narration mix
     python3 make_evidence.py    # gdd-evidence.json: the GDD's hash, all 20 sections, the excerpts, the evidence files
     python3 make_docs.py        # SHOTLIST, RIFF, PROMPTS, GDD-COVERAGE
6. From brutalist.art:
     ./art godot-gdd --check <REEL> --gdd <assignment-10>/GDD.md          # must PASS
     python3 runtime/scripts/remotion_scenes.py <REEL> --stills           # preflight: nothing clipped, every card inside its box
     python3 runtime/scripts/remotion_scenes.py <REEL> --force
     ./art final <REEL> --height 2160 --fps 30 --out <REEL>/exports/landscape
     ./art godot-gdd --check <REEL> --gdd <assignment-10>/GDD.md
7. From the reel's tools/ folder:
     python3 images.py --strip   # the data URIs the renderer needed leave beat_sheet.json; their hashes stay
     python3 sample_master.py ../exports/landscape/claude-liam-walker-rudy-gdd.mp4
8. Visual QC: every beat's frames in _qc/frames/ (every label and chip inside the safe area, the status chips, the replays'
   speed labels, the stand-in chip on Levels 2-6, the outro card), and listen across every transition: narration only.
   Log defects in _qc/DEFECTS.md. Fix causes, then render again. If any narration or card changed, first have a separate
   agent check every claim against the committed record, without your reasoning, and update FACTCHECK.md with what it finds.
9. Report the 4K MP4's absolute path, its SHA-256, its duration, the gate results and the limits. Do not upload, publish or push.

To record the captures again (only if game/ changed, and only after asking shuai-z): follow CAPTURE.md exactly, on an isolated
copy outside the repository with its own HOME, never ../play-home or ../scratch-home. Hash the player's real save before and
after without reading it. Before any Godot window, check `pgrep -f write-movie`. Then check the logs' ticks against the frames
and update the ticks asserted in tools/make_sheet.py before step 3.
```
