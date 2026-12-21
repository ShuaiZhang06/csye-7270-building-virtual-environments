#!/usr/bin/env bash
# Film 1's Movie Maker takes, on an isolated copy of game/ in the scratchpad (never the repository), with its own HOME:
# launch-1 (a fresh HOME: the title, New journey, the six levels, back to the title) and launch-2 (the same HOME: the title
# with Continue, Level 1 with a pause and a fall). Each was first run headless at --fixed-fps 60 (the dry run, into
# HOME=$S/home-dry); here each runs in a 3840x2160 window on the 5K screen (screen 0, scale 2: a native 3840x2160 drawable),
# always on top, into HOME=$S/home-win. Another session records Film 2 in this checkout, so a take starts only once no
# Godot process with Movie Maker on is running (pgrep on the Godot binary's command line: a waiting shell whose own
# command line holds that flag's text is not a take, and matching it would make two waiting sessions wait on each
# other). TAKES=probe records a short probe (the title and Level 1's first steps) to measure frame sizes. The driver ends a take (exit 3) if its window cannot draw. Then each take is checked
# (frozen.py, compare.py); once every take is recorded, each is encoded: every second frame, so the 60-frame take plays at 30 fps at its own speed, video
# only (the film is muted: the capture's audio is dropped).
#   S=<scratch dir holding game/, home-win/, logs/> TAKES="launch-1 launch-2" [ENCODE="..."] [EXT=ogv] capture/takes.sh
# Written by Claude Code (Claude Opus 5.5), 2026-12-20.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
: "${S:?set S to the scratch directory}"
EXT="${EXT:-avi}"   # avi: MJPEG; ogv: Theora, if a take would pass the AVI writer's 4 GB
for t in ${TAKES:-launch-1 launch-2}; do
  [ "$t" = none ] && continue   # TAKES=none: only encode the takes ENCODE names
  out="$S/$t"; rm -rf "$out"; mkdir -p "$out"
  [ "$t" = launch-1 ] && { rm -rf "$S/home-win"; mkdir -p "$S/home-win"; }
  while pgrep -f "Godot.app/Contents/MacOS/Godot.*-movie" > /dev/null; do sleep 5; done
  echo "== $t window $(date +%T)"
  (cd "$S/game" && HOME="$S/home-win" timeout 3600 godot --path . --screen 0 --resolution 3840x2160 --always-on-top \
      --write-movie "$out/take.$EXT" --fixed-fps 60 -- --take="${t/-/}" > "$here/$t-run.log" 2>&1)
  code=$?; echo "godot exit $code $(date +%T)"
  grep -E '^step: THE WINDOW|^draw |FAILED' "$here/$t-run.log"
  [ $code -eq 0 ] || { echo "$t VOID (exit $code)"; break; }
  python3 "$here/frozen.py" "$out/take.$EXT" "$here/$t-run.log" || { echo "$t VOID (frames)"; break; }
  if [ -f "$here/$t-dry.log" ]; then
    python3 "$here/compare.py" "$here/$t-dry.log" "$here/$t-run.log" || { echo "$t: the window's log differs from its dry run"; break; }
  fi
  [ "$t" = probe ] && { ls -la "$out"; ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames -of compact "$out/take.$EXT"; continue; }
  echo "$t CHECKED $(date +%T)"; done_takes="${done_takes:-} $t"
done
# Encoded only after every window take, so the screen is held for the takes alone. ENCODE names takes checked by an earlier
# run (launch-1 was re-checked after frozen.py learned the OGV's empty packets). fps=60 first puts back each frame Godot's
# OGV writer stored as an empty packet (a repeat of the frame before, which a decoder skips), so frame n is the take's frame n
# before every second one is kept; fps=60 cannot put back empty packets after the last full one (launch-2 ends on its card,
# 44 of them), so tpad clones the last frame that many times. The MP4 must then hold exactly half the take's packets,
# rounded up.
for t in ${ENCODE:-} ${done_takes:-}; do
  last=$(ffprobe -v error -select_streams v:0 -show_entries packet=pts,size -of csv=p=0 "$S/$t/take.$EXT" | awk -F, '$2>0{l=$1} END{print l}')
  n=$(ffprobe -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "$S/$t/take.$EXT")
  trail=$(( n - 1 - last ))
  ffmpeg -v error -y -i "$S/$t/take.$EXT" -map 0:v -vf "fps=60,tpad=stop_mode=clone:stop=$trail,select='not(mod(n\,2))',setpts=N/30/TB" -r 30 \
      -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "$here/$t.mp4"
  m=$(ffprobe -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "$here/$t.mp4")
  ls -la "$S/$t/take.$EXT" "$here/$t.mp4"
  [ "$m" -eq $(( (n + 1) / 2 )) ] || { echo "$t: the MP4 holds $m frames, not half of $n"; continue; }
  echo "$t OK $(date +%T): $n take frames, $m in the MP4"
done
