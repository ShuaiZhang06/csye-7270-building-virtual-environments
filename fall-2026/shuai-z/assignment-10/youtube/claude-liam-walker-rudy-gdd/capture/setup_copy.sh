#!/usr/bin/env bash
# Builds Film 2's isolated game copy outside the repository: game/ at the revision shown, with no .godot/, plus the film
# autoload and a 3840x2160 window (capture/game-project.godot.diff), imported once under its own HOME.
#   S=<scratch dir> capture/setup_copy.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
game="$(cd "$here/../../../game" && pwd)"
: "${S:?set S to the scratch directory}"
case "$S" in "$(cd "$here/../../.." && pwd)"*) echo "refusing a scratch dir inside assignment-10/"; exit 1;; esac
rm -rf "$S/game" "$S/import-home"; mkdir -p "$S/import-home"
rsync -a --exclude .godot "$game/" "$S/game/"
cp "$S/game/project.godot" "$S/project.godot.orig"
python3 - "$S/game/project.godot" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
t = t.replace('Progress="*res://systems/save/progress.gd"\n',
              'Progress="*res://systems/save/progress.gd"\nFilmDriver="*res://film_driver.gd"\n', 1)
t = t.replace('window/size/window_width_override=1280\nwindow/size/window_height_override=720\n',
              'window/size/window_width_override=3840\nwindow/size/window_height_override=2160\nwindow/size/no_focus=true\n', 1)
t = t.rstrip("\n") + "\n\n[editor]\n\nmovie_writer/mjpeg_quality=1.0\n"
open(p, "w").write(t)
PY
cp "$here/film_driver.gd" "$S/game/film_driver.gd"
(cd "$S" && diff -u --label game/project.godot --label copy/game/project.godot project.godot.orig game/project.godot > "$here/game-project.godot.diff") || true
(cd "$S/game" && HOME="$S/import-home" timeout 600 godot --headless --path . --import > "$S/import.log" 2>&1)
echo "import exit $?; $(grep -c -E 'SCRIPT ERROR|Failed loading' "$S/import.log") error lines"
git -C "$game" rev-parse HEAD
