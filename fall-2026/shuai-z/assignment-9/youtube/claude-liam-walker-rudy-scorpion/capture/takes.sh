#!/usr/bin/env bash
# The film's Movie Maker takes, on isolated copies (not the repo): the game (play-01) and the teaching starter's E1 scene
# before and after the E1 fix (try-01, try-02). Each runs first headless at --fixed-fps 30 (the dry run), then in a
# 3840x2160 window on the 5K screen (screen 0, scale 2: a native 3840x2160 drawable), always on top. The driver ends a
# take (exit 3) if its window cannot draw. Then each take is checked and encoded.
#   S=<scratch dir holding game/, teach-before/, teach-after/, home/> TAKES="try-01 try-02 play-01" capture/takes.sh
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
: "${S:?set S to the scratch directory}"
proj() { case "$1" in play-01) echo game;; try-01) echo teach-before;; try-02) echo teach-after;; esac; }
for t in ${TAKES:-try-01 try-02 play-01}; do
  p="$S/$(proj "$t")"; out="$S/$t"; rm -rf "$out"; mkdir -p "$out"
  echo "== $t ($p) dry run $(date +%T)"
  (cd "$p" && HOME="$S/home" timeout 900 godot --headless --path . --fixed-fps 30 > "$here/$t-dry.log" 2>&1); echo "dry exit $?"
  echo "== $t window $(date +%T)"
  (cd "$p" && HOME="$S/home" timeout 3600 godot --path . --screen 0 --resolution 3840x2160 --always-on-top \
      --write-movie "$out/take.avi" --fixed-fps 30 > "$here/$t-run.log" 2>&1)
  code=$?; echo "godot exit $code $(date +%T)"
  grep -E '^step: THE WINDOW|^draw |FAILED' "$here/$t-run.log"
  [ $code -eq 0 ] || { echo "$t VOID (exit $code)"; continue; }
  python3 "$here/frozen.py" "$out/take.avi" "$here/$t-run.log" || { echo "$t VOID (frames)"; continue; }
  python3 "$here/compare.py" "$here/$t-dry.log" "$here/$t-run.log" || { echo "$t: the window's log differs from its dry run"; continue; }
  ffmpeg -v error -y -i "$out/take.avi" -map 0:v -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p -r 30 "$here/$t.mp4"
  ffmpeg -v error -y -i "$out/take.avi" -map 0:a -c:a pcm_s16le "$here/$t.wav" || echo "$t: no audio stream"
  ls -la "$out/take.avi" "$here/$t.mp4"
  echo "$t OK $(date +%T)"
done
