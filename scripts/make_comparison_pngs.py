#!/usr/bin/env python3
"""Render all Sky130A broken vs fixed GDS layouts via KLayout and compose Before/After PNGs."""
import os
import subprocess
import tempfile
from PIL import Image, ImageDraw, ImageFont

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
PDK_ROOT = os.environ.get("PDK_ROOT", os.path.expanduser("~/.volare"))
RENDER_RB = os.path.join(REPO, "scripts", "render_layout.rb")
OUT_DIR = os.path.join(REPO, "docs", "images")
os.makedirs(OUT_DIR, exist_ok=True)


def render_gds(gds_path, cell_name, out_png, width=1000, height=700, box=None):
    env = os.environ.copy()
    env["QT_QPA_PLATFORM"] = "offscreen"
    env["PDK_ROOT"] = PDK_ROOT
    cmd = [
        "klayout", "-z", "-r", RENDER_RB,
        "-rd", f"gds={gds_path}",
        "-rd", f"cell={cell_name}",
        "-rd", f"out={out_png}",
        "-rd", f"width={width}",
        "-rd", f"height={height}",
    ]
    if box is not None:
        cmd.extend(["-rd", f"box={box}"])
    subprocess.run(cmd, env=env, check=True)


def load_font(size):
    for p in [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def load_font_reg(size):
    for p in [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    ]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def compose_side_by_side(title, subtitle, left_img_path, left_badge, left_notes,
                         right_img_path, right_badge, right_notes, out_path):
    left = Image.open(left_img_path).convert("RGB")
    right = Image.open(right_img_path).convert("RGB")
    pw, ph = left.size
    pad = 24
    header_h = 84
    panel_hdr_h = 44
    footer_h = 92
    total_w = pad * 3 + pw * 2
    total_h = header_h + panel_hdr_h + ph + footer_h + pad

    canvas = Image.new("RGB", (total_w, total_h), (18, 22, 28))
    draw = ImageDraw.Draw(canvas)

    f_title = load_font(26)
    f_sub = load_font_reg(16)
    f_badge = load_font(18)
    f_note = load_font_reg(15)

    draw.text((pad, 16), title, fill=(240, 244, 248), font=f_title)
    draw.text((pad, 50), subtitle, fill=(165, 178, 194), font=f_sub)

    # Left panel (Broken)
    lx = pad
    ly = header_h + panel_hdr_h
    draw.rectangle([lx, header_h, lx + pw, header_h + panel_hdr_h - 4], fill=(120, 32, 38))
    draw.text((lx + 14, header_h + 9), left_badge, fill=(255, 240, 240), font=f_badge)
    canvas.paste(left, (lx, ly))
    draw.rectangle([lx, ly, lx + pw, ly + ph], outline=(220, 76, 76), width=2)
    for idx, line in enumerate(left_notes):
        draw.text((lx + 6, ly + ph + 10 + idx * 22), line, fill=(245, 195, 195), font=f_note)

    # Right panel (Fixed)
    rx = pad * 2 + pw
    ry = ly
    draw.rectangle([rx, header_h, rx + pw, header_h + panel_hdr_h - 4], fill=(24, 102, 62))
    draw.text((rx + 14, header_h + 9), right_badge, fill=(235, 255, 245), font=f_badge)
    canvas.paste(right, (rx, ry))
    draw.rectangle([rx, ry, rx + pw, ry + ph], outline=(62, 196, 125), width=2)
    for idx, line in enumerate(right_notes):
        draw.text((rx + 6, ry + ph + 10 + idx * 22), line, fill=(195, 245, 215), font=f_note)

    canvas.save(out_path)
    print(f"Composed {out_path} ({total_w}x{total_h})")


def main():
    with tempfile.TemporaryDirectory() as tmp:
        # Case 01: Antenna (zoomed to receiver + diode + met4 bridge region: 247.5..252.2 um)
        c1_b = os.path.join(tmp, "c1_broken.png")
        c1_f = os.path.join(tmp, "c1_fixed.png")
        render_gds(
            os.path.join(REPO, "sky130_cases/case01_antenna/broken/ant_demo_broken.gds"),
            "ant_demo_broken", c1_b, 900, 620, box="247.8,-0.5,252.2,3.2"
        )
        render_gds(
            os.path.join(REPO, "sky130_cases/case01_antenna/fixed/ant_demo_fixed.gds"),
            "ant_demo_fixed", c1_f, 900, 620, box="247.8,-0.5,252.2,3.2"
        )
        compose_side_by_side(
            "Case 01: Sky130A Metal3 Antenna Violation vs Diode + Met4 Bridge Fix",
            "Zoomed view at receiver gate (x = 247.8 .. 252.2 um) of 250 um met3 input trunk",
            c1_b,
            "BROKEN: 9 Antenna Errors (met3 sidewall)",
            [
                "• 250 um met3 wire connects directly to sky130_fd_sc_hd__inv_1/A",
                "• No diffusion tiedown on met3 during etch -> Magic antennacheck: 9 errors",
                "• Magic full DRC: 0 errors (pure process antenna violation)",
            ],
            c1_f,
            "FIXED: 0 Antenna Errors (diode_2 + met4 jumper)",
            [
                "• Added sky130_fd_sc_hd__diode_2 clamped to met3 trunk before gate",
                "• Added met4 layer-jump bridge (via3 -> met4 -> via3) into inv_1/A",
                "• Magic antennacheck: 0 violations | Magic full DRC: 0 errors",
            ],
            os.path.join(OUT_DIR, "case01_antenna_comparison.png"),
        )

        # Case 02: DRC spacing / area / via enclosure
        c2_b = os.path.join(tmp, "c2_broken.png")
        c2_f = os.path.join(tmp, "c2_fixed.png")
        render_gds(
            os.path.join(REPO, "sky130_cases/case02_drc_spacing_area/broken/drc_demo_broken.gds"),
            "drc_demo_broken", c2_b, 900, 620, box="-0.2,-0.5,3.9,3.2"
        )
        render_gds(
            os.path.join(REPO, "sky130_cases/case02_drc_spacing_area/fixed/drc_demo_fixed.gds"),
            "drc_demo_fixed", c2_f, 900, 620, box="-0.2,-0.5,3.9,3.2"
        )
        compose_side_by_side(
            "Case 02: Sky130A DRC Spacing, Min-Area & Via Enclosure Violations",
            "inv_1 -> buf_1 standard-cell row with custom met1/via1/met2 interconnect",
            c2_b,
            "BROKEN: 19 Magic DRC Errors (drc(full))",
            [
                "• met1.2: parallel met1 stripes spaced 0.09 um (< 0.14 um min)",
                "• met2.6: isolated met2 landing pad 0.0432 um^2 (< 0.0676 um^2 min)",
                "• via.1a / met1.4 / met1.5: undersized via1 & met1 surround at inv_1/Y",
            ],
            c2_f,
            "FIXED: 0 Magic DRC Errors (drc(full))",
            [
                "• met1.2 fixed: met1 stripe spacing widened to 0.18 um (>= 0.14 um)",
                "• met2.6 fixed: met2 landing pad enlarged to 0.212 um^2 (via1 tied)",
                "• via1 expanded to 0.26 um with compliant met1/met2 enclosures",
            ],
            os.path.join(OUT_DIR, "case02_drc_comparison.png"),
        )

        # Case 03: LVS mismatch
        c3_b = os.path.join(tmp, "c3_broken.png")
        c3_f = os.path.join(tmp, "c3_fixed.png")
        render_gds(
            os.path.join(REPO, "sky130_cases/case03_lvs_mismatch/broken/asym_logic_broken.gds"),
            "asym_logic_broken", c3_b, 900, 620, box="-0.2,-0.5,3.9,3.2"
        )
        render_gds(
            os.path.join(REPO, "sky130_cases/case03_lvs_mismatch/fixed/asym_logic_fixed.gds"),
            "asym_logic_fixed", c3_f, 900, 620, box="-0.2,-0.5,3.9,3.2"
        )
        compose_side_by_side(
            "Case 03: Sky130A Netgen LVS Mismatch vs Clean Match",
            "Asymmetric CMOS stage Y = ~((~A) & B) using inv_1 + nand2_1",
            c3_b,
            "BROKEN: Netgen LVS Fail (8 vs 6 nets)",
            [
                "• Missing tapvpwrvgnd_1: VSUBS (VNB) & VPB float from VGND / VPWR",
                "• Swapped inputs: A and B pins interchanged on inv_1 / nand2_1",
                "• Netgen LVS: Netlists do not match",
            ],
            c3_f,
            "FIXED: Circuits Match Uniquely (6 == 6 nets)",
            [
                "• Added tapvpwrvgnd_1 cells strapping VPB->VPWR and VNB->VGND",
                "• Corrected pin routing: A -> inv_1/A -> nand2_1/A, B -> nand2_1/B",
                "• Netgen LVS: Circuits match uniquely | Magic DRC: 0 errors",
            ],
            os.path.join(OUT_DIR, "case03_lvs_comparison.png"),
        )


if __name__ == "__main__":
    main()
