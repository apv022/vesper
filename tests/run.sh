#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d "${TMPDIR:-/tmp}/vesper-test-XXXXXXXX")"
echo "Disposable saves in $XDG_DATA_HOME"
suite=${1:-roads}
case "$suite" in
  shore|locks|hosts|kin|quay|tablet_goals|folk|cubit|pathfinder|hall|hall_slots|rites|notes|assay|law|campaign|burn|lamplight|weapons|water|salvage|roads|branches|sandbox|lamps|school|dusk) set -- ;;
  regalia|vey|capes) exec "${GODOT:-godot}" --headless --path game --fixed-fps 24 --script "$PWD/tests/$suite.gd" ;;
  east|west) set -- "$suite"; suite=convoy ;;
  south) suite=roads; set -- south ;;
  river|silver|realm|muster|wax|vigil|cups|tide|deliveries) set -- "$suite"; suite=campaign ;;
  feint|touch) set -- --touch ;;
  *) echo 'Choose shore, locks, feint, tablet_goals, hosts, kin, quay, regalia, folk, vey, river, cubit, pathfinder, hall, hall_slots, rites, campaign, east, west, salvage, capes, roads, south, branches, lamps, dusk, school, sandbox, notes, cups, water, vigil, lamplight, wax, burn, muster, law, silver, assay, weapons, realm, tide, deliveries or touch' >&2; exit 2 ;;
esac
exec "${GODOT:-godot}" --headless --path game --fixed-fps 60 --script "$PWD/tests/$suite.gd" -- "$@"
