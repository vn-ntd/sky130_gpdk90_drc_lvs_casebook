# Sky130A & GPDK90 Physical Verification Casebook (DRC / LVS / Antenna)

A reproducible, tool-verified physical verification debugging casebook covering **SkyWater Sky130A** (Magic 8.3 + Netgen 1.5 + KLayout) and **Cadence GPDK090** (Virtuoso IC6.1.5 + Assura 4.1).

Each case pairs a **broken** layout/netlist (triggering real foundry-rule or netlist mismatches) with a **fixed** layout/netlist that passes signoff cleanly, along with reproducible build/check scripts, real tool logs, and Before/After layout renders.

---

## Repository Structure

```text
sky130-gpdk90-drc-lvs-casebook/
├── README.md
├── .gitignore
├── scripts/
│   ├── render_layout.rb               # KLayout headless GDS -> PNG renderer (sky130A.lyp)
│   └── make_comparison_pngs.py        # Before/After comparison PNG generator
├── docs/
│   └── images/
│       ├── case01_antenna_comparison.png
│       ├── case02_drc_comparison.png
│       ├── case03_lvs_comparison.png
│       ├── case04_assura_drc_broken.png
│       ├── case04_assura_drc_fixed.png
│       ├── case05_assura_lvs_broken.png
│       └── case05_assura_lvs_fixed.png
├── sky130_cases/
│   ├── run_all_sky130.sh              # End-to-end runner for Cases 01–03
│   ├── case01_antenna/                # Metal3 antenna violation vs diode_2 + met4 bridge
│   ├── case02_drc_spacing_area/       # met1.2 spacing, met2.6 min-area, via1 enclosure
│   └── case03_lvs_mismatch/           # Missing tapvpwrvgnd_1 well/sub taps + pin swap
└── cadence_gpdk90_cases/
    ├── README.md                      # Cadence GPDK090 case notes & reproduction commands
    ├── run_all.sh                     # End-to-end Virtuoso + Assura + render runner
    ├── cds.lib
    ├── assura_tech.lib
    ├── init_lib.il
    ├── export_geom.il
    ├── render_layouts.py              # Cairo GPDK090 layout PNG renderer
    ├── pv_lib/                        # OA library bound to gpdk090
    ├── case04_assura_drc/             # METAL1.SP.1.1 & METAL1.W.1 DRC violation vs clean
    └── case05_assura_lvs/             # N-well tap shorted to GND vs VDD LVS match
```

---

## Cases Summary (Cases 01–05)

| Case | PDK & Toolchain | Category | Tool & Rule | Broken Result | Fixed Result |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [case01_antenna](sky130_cases/case01_antenna/README.md) | Sky130A (`magic 8.3`) | Process Antenna | Magic `antennacheck` (`m1,m2,m3 sidewall 400`) + `drc(full)` | **9 antenna errors** on `met3` (`0` DRC errors) | **0 antenna errors**, `0` DRC errors (`diode_2` + `met4` bridge) |
| [case02_drc_spacing_area](sky130_cases/case02_drc_spacing_area/README.md) | Sky130A (`magic 8.3`) | DRC Geometry | Magic `drc(full)` (`met1.2`, `met2.6`, `via.1a`, `met1.4`/`met1.5`/`met1.6`) | **19 DRC errors** | **0 DRC errors** |
| [case03_lvs_mismatch](sky130_cases/case03_lvs_mismatch/README.md) | Sky130A (`magic` + `netgen 1.5`) | Layout vs Schematic | Magic `ext2spice lvs` + Netgen `sky130A_setup.tcl` | **Netlists do not match** (`8 vs 6 nets`, floating `VSUBS`/`VPB`, `A`/`B` swap) | **Circuits match uniquely** (`6 == 6 nets`, `0` DRC errors) |
| [case04_assura_drc](cadence_gpdk90_cases/README.md#case-04-assura-drc--metal1-spacing--minimum-width-case04_assura_drc) | GPDK090 (`Virtuoso IC6.1.5` + `Assura 4.1`) | DRC Geometry | Assura DRC (`6,800` rules in `gpdk090_v4.6/assura/drc.rul`) | **2 DRC errors:** `METAL1.W.1` (`0.08 um < 0.12 um`) & `METAL1.SP.1.1` (`0.07 um < 0.12 um`) | **0 DRC errors** (`0.13 um` spacing, `0.24 um` trace) |
| [case05_assura_lvs](cadence_gpdk90_cases/README.md#case-05-assura-lvs--bulk--well-tap-misconnection-case05_assura_lvs) | GPDK090 (`Virtuoso IC6.1.5` + `Assura 4.1`) | Layout vs Schematic | Assura LVS (`inv_lvs/schematic` vs layout) | **LVS Mismatch:** `2 Net mismatches`, `1 Device mismatch` (`PM0.B`: Sch `VDD` vs Lay `GND`) | **Schematic and Layout Match** (`0` mismatches) |

---

## Sky130A Visual Comparisons (`sky130_cases/`)

### Case 01 — Metal3 Process Antenna (`case01_antenna`)
![Case 01 Antenna Comparison](docs/images/case01_antenna_comparison.png)

### Case 02 — DRC Spacing, Min-Area & Via Enclosure (`case02_drc_spacing_area`)
![Case 02 DRC Comparison](docs/images/case02_drc_comparison.png)

### Case 03 — Netgen LVS Tap & Pin Mismatch (`case03_lvs_mismatch`)
![Case 03 LVS Comparison](docs/images/case03_lvs_comparison.png)

---

## Cadence GPDK090 Visual Comparisons (`cadence_gpdk90_cases/`)

### Case 04 — Assura DRC: `METAL1.SP.1.1` & `METAL1.W.1` (`case04_assura_drc`)
- **Broken (`inv_drc_broken`):** `Rule No. 546` (`METAL1.W.1: >= 0.12 um`) on `0.080 um` `OUT` trace and `Rule No. 564` (`METAL1.SP.1.1: >= 0.12 um`) on `0.070 um` `IN`-to-`OUT` gap (`drc_broken.err`).
- **Fixed (`inv_drc_fixed`):** Retracted `IN` Metal1 pad edge (`0.130 um` spacing) and widened `OUT` trace (`0.240 um`); verified **0 errors** across `6,800` rules (`drc_fixed.err`).

| Broken (`inv_drc_broken`) | Fixed (`inv_drc_fixed`) |
| :---: | :---: |
| ![Case 04 Broken](docs/images/case04_assura_drc_broken.png) | ![Case 04 Fixed](docs/images/case04_assura_drc_fixed.png) |

### Case 05 — Assura LVS: Bulk / Well-Tap Misconnection (`case05_assura_lvs`)
- **Broken (`inv_lvs_broken`):** DRC-clean layout (`0` label shorts/opens), but `N-well` tap contact is strapped to `GND` instead of `VDD` (`lvs_broken.lrs`: `2 Net mismatches`, `1 Device mismatch`, `PM0 Pin B: SchNet VDD : LayNet GND`).
- **Fixed (`inv_lvs_fixed`):** `N-well` tap strapped to `VDD` rail while `P-sub` tap stays on `GND`; Assura LVS reports **`Schematic and Layout Match`** (`0` mismatches).

| Broken (`inv_lvs_broken`) | Fixed (`inv_lvs_fixed`) |
| :---: | :---: |
| ![Case 05 Broken](docs/images/case05_assura_lvs_broken.png) | ![Case 05 Fixed](docs/images/case05_assura_lvs_fixed.png) |

---

## Reproducing Cases

### Sky130A Cases (`case01`–`case03`)
Prerequisites: `magic` (`>= 8.3`), `netgen` (`>= 1.5`), `klayout`, `python3` (`Pillow`), and `PDK_ROOT` pointing to Sky130A (defaults to `~/.volare`).

```bash
export PDK_ROOT=~/.volare
bash sky130_cases/run_all_sky130.sh
python3 scripts/make_comparison_pngs.py
```

### Cadence GPDK090 Cases (`case04`–`case05`)
Prerequisites: Cadence Virtuoso IC6.1.5 + Assura 4.1 (`av4.1`) + `gpdk090_v4.6` + Python `pycairo`.

```bash
source ~/.bashrc
cd cadence_gpdk90_cases
./run_all.sh
```

Individual Cadence case runners:
- `./case04_assura_drc/run_drc.sh`
- `./case05_assura_lvs/run_lvs.sh`
