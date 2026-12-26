#!/bin/sh
# Create a fresh, disposable post-settlement profile with the river test.
# Run this in a graphical session with --views for captures.
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d "${TMPDIR:-/tmp}/vesper-test-XXXXXXXX")"
echo "Disposable saves and captures in $XDG_DATA_HOME"
engine="${GODOT:-godot}"
"$engine" --headless --path game --fixed-fps 60 --script "$PWD/tests/campaign.gd" -- river
mode="--headless --fixed-fps 60"
case "${1:-}" in
 --walk) mode=--headless ;;
 --views) mode="--resolution 1280x720 --audio-driver Dummy --fixed-fps 24" ;;
esac
# Only the fixed flags from the three modes above undergo word splitting.
exec "$engine" --path game $mode --script "$PWD/tests/jackal.gd" -- "$@"
