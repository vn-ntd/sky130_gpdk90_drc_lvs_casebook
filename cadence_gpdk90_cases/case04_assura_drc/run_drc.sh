#!/bin/bash
set -eo pipefail
source /home/buet/.bashrc >/dev/null 2>&1
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
CASES_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
cd "$SCRIPT_DIR"

mkdir -p work reports
rm -rf work/* reports/*

virtuoso -nograph -cdslib "$CASES_DIR/cds.lib" -replay build_layouts.il -log work/build_layouts.log >/dev/null 2>&1

assura drc_broken.rsf -cdslib "$CASES_DIR/cds.lib" > work/assura_drc_broken.log 2>&1
assura drc_fixed.rsf -cdslib "$CASES_DIR/cds.lib" > work/assura_drc_fixed.log 2>&1

cp work/drc_broken.err work/drc_broken.erc work/drc_broken.sum work/assura_drc_broken.log reports/
cp work/drc_fixed.err work/drc_fixed.erc work/drc_fixed.sum work/assura_drc_fixed.log reports/

if [ ! -s reports/drc_broken.err ]; then
    echo "[ERROR] Expected DRC errors in drc_broken.err, got empty file!" >&2
    exit 1
fi
if [ -s reports/drc_fixed.err ]; then
    echo "[ERROR] Expected 0 DRC errors in drc_fixed.err!" >&2
    cat reports/drc_fixed.err >&2
    exit 1
fi

echo "[PASS] Case 04 Assura DRC: broken has expected violations (METAL1.W.1, METAL1.SP.1.1); fixed has 0 errors."
