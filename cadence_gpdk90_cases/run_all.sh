#!/bin/bash
set -eo pipefail
source /home/buet/.bashrc >/dev/null 2>&1
CASES_DIR=$(cd "$(dirname "$0")" && pwd)
cd "$CASES_DIR"

virtuoso -nograph -cdslib "$CASES_DIR/cds.lib" -replay "$CASES_DIR/init_lib.il" -log /tmp/pv_init_lib.log >/dev/null 2>&1
rm -f /tmp/pv_init_lib.log

"$CASES_DIR/case04_assura_drc/run_drc.sh"
"$CASES_DIR/case05_assura_lvs/run_lvs.sh"

virtuoso -nograph -cdslib "$CASES_DIR/cds.lib" -replay "$CASES_DIR/export_geom.il" -log /tmp/pv_export_geom.log >/dev/null 2>&1
rm -f /tmp/pv_export_geom.log
python -B "$CASES_DIR/render_layouts.py"
