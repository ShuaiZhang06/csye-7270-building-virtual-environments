#!/usr/bin/env bash
# capture_gdd.sh — the in-game stills for GDD.md v3. Written by Claude Code on 2026-12-20.
# Run from assignment-10/:   CAP=<scratch folder outside the repository> tools/capture/capture_gdd.sh
# It copies game/ as committed (git archive HEAD) into $CAP/game, adds capture_gdd.gd and .tscn to the
# copy's tests/, imports it under HOME=$CAP/home, and runs the stills in a window on top of every
# other window (macOS does not draw a covered window). Nothing under game/ here, and nothing under the
# real HOME, is written. The stills go to $CAP/out; the log to logs/capture-gdd.log.
set -uo pipefail
CAP="${CAP:?set CAP to a scratch folder outside the repository}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
case "$CAP" in "$ROOT"*) echo "CAP must be outside $ROOT"; exit 2;; esac
rm -rf "$CAP/game" "$CAP/out"; mkdir -p "$CAP/home" "$CAP/out" "$ROOT/logs"
(cd "$ROOT" && git archive HEAD game) | tar -x -C "$CAP"
cp "$HERE/capture_gdd.gd" "$HERE/capture_gdd.tscn" "$CAP/game/tests/"
HOME="$CAP/home" godot --headless --path "$CAP/game" --import > "$ROOT/logs/capture-gdd-import.log" 2>&1
HOME="$CAP/home" godot --path "$CAP/game" --resolution 1920x1080 --always-on-top --fixed-fps 60 \
  res://tests/capture_gdd.tscn -- "out=$CAP/out" > "$ROOT/logs/capture-gdd.log" 2>&1
code=$?
sed -i '' "s#$CAP#\$CAP#g" "$ROOT/logs/capture-gdd.log"
echo "capture exit $code"; grep -E 'SHOT:|FIXTURE:|SCRIPT ERROR|ERROR:' "$ROOT/logs/capture-gdd.log"
