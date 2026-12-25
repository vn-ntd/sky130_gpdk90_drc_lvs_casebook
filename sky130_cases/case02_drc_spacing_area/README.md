# Case 02: Sky130A DRC Spacing, Min-Area & Via Enclosure (`case02_drc_spacing_area`)

## Failure Mechanisms (`broken/`)
Built on an abutted `tapvpwrvgnd_1` + `inv_1` + `buf_1` + `tapvpwrvgnd_1` row with custom `met1`/`via1`/`met2` interconnects, intentionally introducing 3 classic DRC errors (`19` total Magic `drc(full)` error shapes):
1. **`met1.2` (Metal1 spacing < 0.14 um):** Two parallel `met1` stripes above `inv_1/A` spaced `0.09 um` (`18` internal units) apart.
2. **`met2.6` (Metal2 min area < 0.0676 um^2):** Isolated `met2` landing pad over `buf_1/X` sized `0.18 um x 0.24 um = 0.0432 um^2`.
3. **`via.1a` / `via.5a` / `met1.4` / `met1.5` / `met1.6`:** Undersized `via1` (`0.15 um`) and insufficient `met1` enclosure/area at `inv_1/Y`.

## Fixes Applied (`fixed/`)
1. Widened `met1` stripe spacing to `0.18 um` (`36` internal units `>= 0.14 um`).
2. Expanded `met2` pad to `0.46 um x 0.46 um = 0.212 um^2` (`>= 0.0676 um^2`) and tied it down via compliant `via1`.
3. Sized `via1` to `0.26 um x 0.26 um` (`52x52`) with `>= 0.065 um` `met1`/`met2` surround.
- **Verification result:** `0` Magic `drc(full)` errors (`DRC_ERRORS: 0`).

## Run
```bash
bash run_case02.sh
```
