# Case 03: Sky130A Netgen LVS Mismatch (`case03_lvs_mismatch`)

## Circuit Under Test
Asymmetric CMOS logic stage `Y = ~((~A) & B)` implemented with `sky130_fd_sc_hd__inv_1` followed by `sky130_fd_sc_hd__nand2_1`, compared against `golden/asym_logic.spice` (and `golden/asym_logic.v`) via `netgen` using `sky130A_setup.tcl`.

## Failure Mechanisms (`broken/`)
1. **Missing Substrate / Well Taps:** `sky130_fd_sc_hd__tapvpwrvgnd_1` cells are omitted, leaving p-substrate (`VSUBS`/`VNB`) and n-well (`VPB`) disconnected from `VGND` and `VPWR` (`8` layout nets vs `6` schematic nets).
2. **Swapped Input Pins:** Layout ports `A` and `B` are swapped (`B` drives `inv_1/A`, `A` drives `nand2_1/B`).
- **Verification result:** `Netlists do not match.`

## Fixes Applied (`fixed/`)
1. Added `sky130_fd_sc_hd__tapvpwrvgnd_1` endcap tap cells to strap `VPB -> VPWR` and `VNB -> VGND`.
2. Corrected pin wiring (`A -> inv_1/A -> nand2_1/A`, `B -> nand2_1/B`).
- **Verification result:**
  - Magic `drc(full)`: **0 DRC errors**
  - Netgen LVS: **`Circuits match uniquely.`** (`Cell pin lists are equivalent.`, `6 == 6` nets).

## Run
```bash
bash run_case03.sh
```
