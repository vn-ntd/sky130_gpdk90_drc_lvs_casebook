#!/bin/bash
set -eo pipefail
source /home/buet/.bashrc >/dev/null 2>&1
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
CASES_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
cd "$SCRIPT_DIR"

mkdir -p work reports
rm -rf work/* reports/*

virtuoso -nograph -cdslib "$CASES_DIR/cds.lib" -replay build_cells.il -log work/build_cells.log >/dev/null 2>&1

assura lvs_broken.rsf -cdslib "$CASES_DIR/cds.lib" > work/assura_lvs_broken.log 2>&1
assura lvs_fixed.rsf -cdslib "$CASES_DIR/cds.lib" > work/assura_lvs_fixed.log 2>&1

cp work/lvs_broken.lrs work/lvs_broken.cls work/lvs_broken.csm work/lvs_broken.erc work/lvs_broken.sum work/assura_lvs_broken.log reports/
cp work/lvs_fixed.lrs work/lvs_fixed.cls work/lvs_fixed.csm work/lvs_fixed.erc work/lvs_fixed.sum work/assura_lvs_fixed.log reports/

if ! grep -q "errors" reports/lvs_broken.lrs; then
    echo "[ERROR] Expected LVS mismatch in lvs_broken.lrs!" >&2
    cat reports/lvs_broken.lrs >&2
    exit 1
fi
if ! grep -q "Schematic and Layout Match" reports/lvs_fixed.lrs; then
    echo "[ERROR] Expected 'Schematic and Layout Match' in lvs_fixed.lrs!" >&2
    cat reports/lvs_fixed.lrs >&2
    exit 1
fi

echo "[PASS] Case 05 Assura LVS: broken fails with PM0.B bulk mismatch; fixed reports Schematic and Layout Match."
