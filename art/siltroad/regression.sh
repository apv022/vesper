#!/bin/sh
# Exercise upstream tests through the inherited scene. No source or save changes.
set -eu
cd "$(dirname "$0")/../.."
test_name="${1:-campaign}"
case "$test_name" in
  evidence|touch_evidence) script="$PWD/art/siltroad/evidence_test.gd" ;;
  campaign|water|lamplight|weapons|touch|roads) script="$PWD/tests/$test_name.gd" ;;
  *) echo "Unknown suite" >&2; exit 2 ;;
esac
if ! test -f "$script"; then
  echo "Requires the full campaign checkout containing $script" >&2
  exit 2
fi
export XDG_DATA_HOME="$(mktemp -d "${TMPDIR:-/tmp}/vesper-test-silt-XXXXXXXX")"
echo "Isolated test data in $XDG_DATA_HOME"
sed 's@ProjectSettings.get_setting("application/run/main_scene")@"res://siltroad/World.tscn"@g' "$script" > "$XDG_DATA_HOME/check.gd"
case "$test_name" in
  touch|touch_evidence) set -- --touch ;;
  *) set -- ;;
esac
exec "${GODOT:-godot}" --headless --path game --fixed-fps 60 --script "$XDG_DATA_HOME/check.gd" -- "$@"
