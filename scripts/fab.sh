#!/usr/bin/env bash
# Checks all five boards, then builds the JLCPCB order files and 3D models into fab/.
# Override the CLI with KICAD_CLI=/path/to/kicad-cli.
set -euo pipefail

cd "$(dirname "$0")/.."
export KICAD_CLI="${KICAD_CLI:-kicad-cli}"
BOARDS=(power-board 230v-distribution fuse-board led-switch-external airtag-adapter)

build() {
  local n=$1 src="hardware/$1/$1" out="fab/$1"
  mkdir -p "$out/gerbers"
  "$KICAD_CLI" sch erc --format json --severity-error -o "$out/erc.json" "$src.kicad_sch"
  "$KICAD_CLI" pcb drc --format json --schematic-parity --severity-error -o "$out/drc.json" "$src.kicad_pcb"
  "$KICAD_CLI" pcb export gerbers --subtract-soldermask -o "$out/gerbers/" \
    --layers "F.Cu,B.Cu,F.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts" "$src.kicad_pcb"
  "$KICAD_CLI" pcb export drill -o "$out/gerbers/" "$src.kicad_pcb"
  (cd "$out/gerbers" && python3 -m zipfile -c "../../$n-gerbers.zip" ./*)
  "$KICAD_CLI" pcb export step --force --subst-models -o "fab/$n.step" "$src.kicad_pcb"
}

mkdir -p fab
pids=()
for b in "${BOARDS[@]}"; do build "$b" >"fab/$b.log" 2>&1 & pids+=($!); done
failed=0
for i in "${!pids[@]}"; do
  wait "${pids[$i]}" || { echo "FAILED ${BOARDS[$i]}, see fab/${BOARDS[$i]}.log"; failed=1; }
done
[ "$failed" = 0 ] || exit 1

python3 - "${BOARDS[@]}" <<'PY'
import json, sys
# Overlapping part outlines: KiCad's generic outlines are bigger than the real parts (e.g. 5.7 mm
# terminals vs. the real 4.1 mm KF127). All were checked against the real part sizes and fit.
ACCEPTED = {"courtyards_overlap", "npth_inside_courtyard"}
bad = 0
for n in sys.argv[1:]:
    erc = [v for s in json.load(open(f"fab/{n}/erc.json"))["sheets"] for v in s["violations"]]
    d = json.load(open(f"fab/{n}/drc.json"))
    drc = d["violations"] + d["unconnected_items"] + d["schematic_parity"]
    real = erc + [v for v in drc if v["type"] not in ACCEPTED]
    print(f"{n}: {len(real)} errors, {len(drc) + len(erc) - len(real)} accepted courtyard overlaps")
    for v in real:
        print("   ", v["type"], v["description"])
    bad += len(real)
sys.exit(1 if bad else 0)
PY
echo "Order files: fab/<board>-gerbers.zip"
