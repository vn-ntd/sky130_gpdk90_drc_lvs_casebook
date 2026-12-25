#!/usr/bin/env bash
set -euo pipefail
export PDK_ROOT="${PDK_ROOT:-$HOME/.volare}"
RCFILE="$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Running Case 02: Broken (DRC Violations) ==="
(cd "$DIR/broken" && magic -dnull -noconsole -rcfile "$RCFILE" build_and_check.tcl | tee drc_broken.log)

echo "=== Running Case 02: Fixed (DRC Clean) ==="
(cd "$DIR/fixed" && magic -dnull -noconsole -rcfile "$RCFILE" build_and_check.tcl | tee drc_fixed.log)
