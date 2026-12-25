#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d "${TMPDIR:-/tmp}/vesper-test-XXXXXXXX")"
echo "Disposable saves in $XDG_DATA_HOME"
suite=${1:-roads}
case "$suite" in
  campaign|roads|branches|sandbox|lamps|school|dusk) set -- ;;
  capes) exec "${GODOT:-godot}" --headless --path game --fixed-fps 24 --script "$PWD/tests/capes.gd" ;;
  south) suite=roads; set -- south ;;
  deliveries) suite=campaign; set -- deliveries ;;
  touch) set -- --touch ;;
  *) echo 'Choose campaign, capes, roads, south, branches, lamps, dusk, school, sandbox, deliveries or touch' >&2; exit 2 ;;
esac
exec "${GODOT:-godot}" --headless --path game --fixed-fps 60 --script "$PWD/tests/$suite.gd" -- "$@"
