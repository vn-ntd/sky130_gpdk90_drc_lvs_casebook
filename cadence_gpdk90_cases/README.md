# Cadence GPDK 90nm Physical Verification Casebook (`Assura 4.1` + `Virtuoso IC6.1.5`)

Reproducible **broken-vs-fixed** physical verification debugging cases built programmatically in SKILL (`virtuoso -nograph`) on **Cadence GPDK 90nm (`gpdk090_v4.6`)** and verified end-to-end with **Cadence Assura 4.1 (`av4.1`)**.

---

## Case Summary

| Case | Cell (`pv_lib`) | Root Cause (Broken) | Assura Result (Broken) | Fix Applied | Assura Result (Fixed) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Case 04 (`case04_assura_drc`)** | `inv_drc_broken` vs `inv_drc_fixed` | `IN` Metal1 pad extended to `x=0.18 um` (`0.07 um` from `OUT` strap at `x=0.25 um`) and `OUT` trace narrowed to `0.08 um` | **FAILED (2 Errors):** `METAL1.SP.1.1` (`< 0.12 um`) & `METAL1.W.1` (`< 0.12 um`) | Retracted `IN` Metal1 pad edge to `x=0.12 um` (`0.13 um` spacing) and widened `OUT` trace to `0.24 um` | **DRC CLEAN (0 Errors, 6,800 rules checked)** |
| **Case 05 (`case05_assura_lvs`)** | `inv_lvs_broken` vs `inv_lvs_fixed` vs `inv_lvs` schematic | `N-well` tap (`N+` diffusion contact) wired down to `GND` rail instead of `VDD`, shorting `PM0` bulk (`B`) to `GND` | **LVS MISMATCH:** `2 Net mismatches`, `1 Device mismatch` (`PM0.B`: Sch `VDD` vs Lay `GND`) | Connected `N-well` tap contact cleanly to `VDD` rail while keeping `P-sub` tap tied to `GND` | **LVS MATCHED (`Schematic and Layout Match`)** |

---

## Case 04: Assura DRC — Metal1 Spacing & Minimum Width (`case04_assura_drc`)

- **Broken (`inv_drc_broken`):**
  - `Rule No. 546` (`METAL1.W.1: Metal1 width must be >= 0.12 um`): `OUT` Metal1 horizontal trace at `(0.430, 1.460) .. (0.650, 1.540)` has width `0.080 um`.
  - `Rule No. 564` (`METAL1.SP.1.1: Metal1 to Metal1 spacing must be >= 0.12 um`): `IN` Metal1 pad (`x2 = 0.180`) is only `0.070 um` away from `OUT` drain strap (`x1 = 0.250`) across `(0.180, 1.262) .. (0.250, 1.738)`.
- **Fixed (`inv_drc_fixed`):**
  - `IN` Metal1 pad terminates at `x2 = 0.120 um` (maintaining `0.080 um` vertical `METAL1.E.2` enclosure around the `0.12 x 0.12 um` poly contact while increasing spacing to `0.130 um >= 0.120 um`).
  - `OUT` Metal1 trace widened to `0.240 um` (`y = 1.380 .. 1.620`).
  - Verified clean across all `6,800` rules in `gpdk090_v4.6/assura/drc.rul` (`drc_fixed.err` is empty).

| Broken (`inv_drc_broken`) | Fixed (`inv_drc_fixed`) |
| :---: | :---: |
| ![Case 04 Broken](../docs/images/case04_assura_drc_broken.png) | ![Case 04 Fixed](../docs/images/case04_assura_drc_fixed.png) |

---

## Case 05: Assura LVS — Bulk / Well-Tap Misconnection (`case05_assura_lvs`)

- **Reference Schematic (`pv_lib/inv_lvs/schematic`):**
  - `PM0` (`gpdk090/pmos1v`, `W=240nm, L=100nm`, bulk `B -> VDD`) + `NM0` (`gpdk090/nmos1v`, `W=120nm, L=100nm`, bulk `B -> GND`), checked & saved cleanly (`schCheck`, `0` markers).
- **Broken (`inv_lvs_broken`):**
  - Geometrically clean (passes spacing/width rules, `0` label shorts, `0` label opens), but the `N-well` tap contact (`y = 2.64 .. 2.76`) is mistakenly strapped down to the `GND` rail (`y = 0.20 .. 2.84`) instead of `VDD`.
  - Assura LVS (`lvs_broken.lrs` / `lvs_broken.cls`) reports:
    - `2 Net mismatches`, `1 Device mismatch`
    - `Suggested Terminal Rewire: In the layout, terminal 'B' of instance avD7_1 probably should connect to net VDD instead of net GND.`
    - `Matched Instances with Bad Net Connections: PM0 (pmos1v) Pin B: SchNet VDD : LayNet GND`
- **Fixed (`inv_lvs_fixed`):**
  - `N-well` tap contact (`y = 3.14 .. 3.26`) strapped up to `VDD` rail (`y = 3.08 .. 3.60`), while `P-sub` tap stays on `GND`.
  - Assura LVS (`lvs_fixed.lrs` / `lvs_fixed.cls`) reports **`Schematic and Layout Match`** (`0` Net, `0` Device, `0` Pin, `0` Parameter mismatches).

| Broken (`inv_lvs_broken`) | Fixed (`inv_lvs_fixed`) |
| :---: | :---: |
| ![Case 05 Broken](../docs/images/case05_assura_lvs_broken.png) | ![Case 05 Fixed](../docs/images/case05_assura_lvs_fixed.png) |

---

## Reproducing End-to-End (on Cadence VM)

```bash
source ~/.bashrc
cd cadence_gpdk90_cases
./run_all.sh
```

Individual case runners:
- `./case04_assura_drc/run_drc.sh`
- `./case05_assura_lvs/run_lvs.sh`
