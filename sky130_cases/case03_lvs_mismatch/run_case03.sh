#!/usr/bin/env bash
set -euo pipefail
export PDK_ROOT="${PDK_ROOT:-$HOME/.volare}"
RCFILE="$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc"
SETUP="$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl"
SC_SPICE="$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Running Case 03: Broken Layout Extraction & Netgen LVS ==="
(
    cd "$DIR/broken"
    magic -dnull -noconsole -rcfile "$RCFILE" build_and_extract.tcl | tee magic_broken.log
    rm -f *.ext
    cat > lvs_broken.tcl << 'TCL'
set c1 [readnet spice asym_logic_broken.spice]
set c2 [readnet spice $::env(SC_SPICE)]
readnet spice ../golden/asym_logic.spice $c2
lvs "$c1 asym_logic_broken" "$c2 asym_logic" $::env(SETUP) lvs_broken.rpt
quit
TCL
    SC_SPICE="$SC_SPICE" SETUP="$SETUP" netgen -batch source lvs_broken.tcl | tee -a magic_broken.log
    rm -f lvs_broken.tcl
)

echo "=== Running Case 03: Fixed Layout Extraction & Netgen LVS ==="
(
    cd "$DIR/fixed"
    magic -dnull -noconsole -rcfile "$RCFILE" build_and_extract.tcl | tee magic_fixed.log
    rm -f *.ext
    cat > lvs_fixed.tcl << 'TCL'
set c1 [readnet spice asym_logic_fixed.spice]
set c2 [readnet spice $::env(SC_SPICE)]
readnet spice ../golden/asym_logic.spice $c2
lvs "$c1 asym_logic_fixed" "$c2 asym_logic" $::env(SETUP) lvs_fixed.rpt
quit
TCL
    SC_SPICE="$SC_SPICE" SETUP="$SETUP" netgen -batch source lvs_fixed.tcl | tee -a magic_fixed.log
    rm -f lvs_fixed.tcl
)
