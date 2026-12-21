#!/bin/bash
# Encode every tick of a passed take at 60 fps, for the film's slowed replays (tools/build_reel.py): with one frame a tick,
# a ½× replay at 30 fps shows each physics tick once, and nothing is invented between them. The 30 fps encode that
# takes.sh makes (every second tick) stays the source of all 1.0x footage.
#
#     S=<scratchpad>/film2 bash capture/encode_60.sh gdd-02 gdd-03
#
# Run only after takes.sh has passed the take (frozen.py and compare.py); it reads $S/<take>/take.avi.
# Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
: "${S:?set S to the scratchpad folder takes.sh used}"
for t in "$@"; do
  avi="$S/$t/take.avi"; out="$here/$t-60.mp4"
  [ -f "$here/$t.mp4" ] || { echo "$t: no 30 fps encode, so takes.sh has not passed it"; exit 1; }
  ffmpeg -v error -y -i "$avi" -map 0:v -r 60 -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "$out"
  n_avi=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$avi")
  n_out=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$out")
  echo "$t: take.avi $n_avi frames, $t-60.mp4 $n_out frames"
  [ "$n_avi" = "$n_out" ] || { echo "$t: frame counts differ"; exit 1; }
done
