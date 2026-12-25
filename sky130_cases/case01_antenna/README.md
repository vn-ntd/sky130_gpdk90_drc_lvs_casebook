# Case 01: Sky130A Metal3 Antenna Violation (`case01_antenna`)

## Failure Mechanism (`broken/`)
- An external input port `IN` routes across a **250 um `met3` trunk** (`0.30 um` wide) directly down into the gate of `sky130_fd_sc_hd__inv_1/A` via `via2 -> met2 -> via1 -> met1 -> mcon -> locali`.
- Because no diffusion tiedown (`alldiffnonfet`) is present on the net during `met3` plasma etching, the `met3` sidewall area exceeds the Sky130A `m1,m2,m3 sidewall 400` rule.
- **Verification result:**
  - `drc(full)`: **0 DRC errors** (clean geometry; pure antenna failure).
  - `antennacheck -v`: **9 antenna violations** on `metal3` (`Feedback #1..#9: Antenna error at plane metal3`).

## Root-Cause Fix (`fixed/`)
1. **Antenna Protection Diode (`sky130_fd_sc_hd__diode_2`)**: Placed abutted in the standard-cell row right before `inv_1` and clamped directly to the long `met3` trunk (`DIODE` pin), giving `met3` a reverse-biased diffusion discharge path (`tiedown alldiffnonfet`).
2. **Upper-Metal Layer Jump (`met4` Bridge)**: Split the interconnect before `inv_1/A` by jumping `via3 -> met4 -> via3` over to `inv_1/A`, isolating the receiver gate until `met4` fabrication.
- **Verification result:**
  - `drc(full)`: **0 DRC errors**
  - `antennacheck -v`: **0 antenna violations** (`ANTENNA_VIOLATIONS: 0`)

## Run
```bash
bash run_case01.sh
```
