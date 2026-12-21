#!/usr/bin/env bash
# Film 2's Movie Maker takes, on the isolated copy that capture/setup_copy.sh builds (never the repo). Each take runs first
# headless (the dry run, under its own HOME, home-dry), then in a 3840x2160 window on screen 0 (the 5K screen, scale 2: a
# native 3840x2160 drawable), always on top, under the takes' HOME (home). Both at --fixed-fps 60, so one frame is one
# physics tick, as in the walk test whose routes the driver steps. gdd-01 starts both HOMEs empty; gdd-02 and gdd-03 relaunch
# on what gdd-01 saved. Before each window run it waits while another Movie Maker take (Film 1's) is running. Then each take
# is checked (frozen.py, compare.py; a void take is retried, up to 3 attempts, from the save as it was before it), and encoded at 30 fps from every second frame. The audio Movie Maker records is not
# kept: the film is muted. The save each HOME holds after the take is hashed.
#   S=<scratch dir> TAKES="gdd-01 gdd-02 gdd-03" [DRY_ONLY=1] capture/takes.sh
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
: "${S:?set S to the scratch directory}"
save() { echo "$1/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json"; }
for t in ${TAKES:-gdd-01 gdd-02 gdd-03}; do
  out="$S/$t"; rm -rf "$out"; mkdir -p "$out"
  if [ "$t" = gdd-01 ]; then rm -rf "$S/home" "$S/home-dry"; mkdir -p "$S/home" "$S/home-dry"; fi
  echo "== $t dry run $(date +%T)"
  (cd "$S/game" && FILM_TAKE=$t HOME="$S/home-dry" timeout 900 godot --headless --path . --fixed-fps 60 > "$here/$t-dry.log" 2>&1)
  echo "dry exit $?; $(grep -E '^step: FAILED|SCRIPT ERROR' "$here/$t-dry.log" | head -5)"
  shasum -a 256 "$(save "$S/home-dry")" 2>/dev/null | sed 's/ .*//; s/^/dry save /'
  [ -n "${DRY_ONLY:-}" ] && continue
  sv="$(save "$S/home")"; keep="$S/save-before-$t"; rm -rf "$keep"; mkdir -p "$keep"; [ -f "$sv" ] && cp "$sv" "$keep/"
  ok=0
  for attempt in 1 2 3; do
    while pgrep -f write-movie > /dev/null; do echo "another take is running; waiting $(date +%T)"; sleep 20; done
    rm -f "$sv"; [ -f "$keep/progress.json" ] && cp "$keep/progress.json" "$sv"   # the save as it was before this take
    echo "== $t window, attempt $attempt $(date +%T)"
    (cd "$S/game" && FILM_TAKE=$t HOME="$S/home" timeout 3600 godot --path . --screen 0 --resolution 3840x2160 --always-on-top \
        --write-movie "$out/take.avi" --fixed-fps 60 > "$here/$t-run.log" 2>&1)
    code=$?; echo "godot exit $code $(date +%T)"
    shasum -a 256 "$sv" 2>/dev/null | sed 's/ .*//; s/^/window save /'
    grep -E '^step: THE WINDOW|^step: KEY|^draw |^focus |FAILED' "$here/$t-run.log"
    if [ $code -eq 0 ] && python3 "$here/frozen.py" "$out/take.avi" "$here/$t-run.log" \
        && python3 "$here/compare.py" "$here/$t-dry.log" "$here/$t-run.log"; then ok=1; break; fi
    echo "$t attempt $attempt VOID (exit $code)"; mkdir -p "$here/void"; mv "$here/$t-run.log" "$here/void/$t-run-attempt$attempt.log"
  done
  [ $ok -eq 1 ] || { echo "$t: no valid take in 3 attempts"; continue; }
  ffmpeg -v error -y -i "$out/take.avi" -map 0:v -vf "select='not(mod(n\,2))',setpts=N/(30*TB)" -r 30 \
      -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "$here/$t.mp4"
  ls -la "$out/take.avi" "$here/$t.mp4"
  echo "$t OK $(date +%T)"
done
