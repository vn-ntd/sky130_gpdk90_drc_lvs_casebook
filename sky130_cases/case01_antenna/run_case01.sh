#!/usr/bin/env bash
set -euo pipefail
export PDK_ROOT="${PDK_ROOT:-$HOME/.volare}"
RCFILE="$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Running Case 01: Broken (Antenna Violation) ==="
(cd "$DIR/broken" && magic -dnull -noconsole -rcfile "$RCFILE" build_and_check.tcl | tee antenna_broken.log)
rm -f "$DIR/broken/"*.ext

echo "=== Running Case 01: Fixed (diode_2 + met4 bridge) ==="
(cd "$DIR/fixed" && magic -dnull -noconsole -rcfile "$RCFILE" build_and_check.tcl | tee antenna_fixed.log)
rm -f "$DIR/fixed/"*.ext
