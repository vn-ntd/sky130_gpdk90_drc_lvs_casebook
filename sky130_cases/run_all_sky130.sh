#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

bash "$DIR/case01_antenna/run_case01.sh"
bash "$DIR/case02_drc_spacing_area/run_case02.sh"
bash "$DIR/case03_lvs_mismatch/run_case03.sh"

echo "=========================================="
echo "ALL SKY130A CASES COMPLETED SUCCESSFULLY"
echo "=========================================="
