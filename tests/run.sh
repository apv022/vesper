#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d "${TMPDIR:-/tmp}/vesper-test-XXXXXXXX")"
echo "Disposable saves in $XDG_DATA_HOME"
case "${1:-}" in
 touch) set -- touch --touch ;;
 esac
exec "${GODOT:-godot}" --headless --path game --fixed-fps 60 --script "$PWD/tests/${1:-roads}.gd" -- "${2:-}"
