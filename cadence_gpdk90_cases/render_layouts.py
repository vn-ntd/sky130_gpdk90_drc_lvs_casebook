import json
import os
import cairo

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
GEOM_PATH = os.path.join(BASE_DIR, "geom_dump.json")
OUT_DIR = os.path.abspath(os.path.join(BASE_DIR, "..", "docs", "images"))

# Layer draw order and RGBA styles (Cadence GPDK 90nm palette)
LAYER_STYLES = [
    ("Nwell",  "drawing", (0.18, 0.55, 0.25, 0.22), (0.18, 0.55, 0.25, 0.85), 1.5),
    ("Pimp",   "drawing", (0.85, 0.55, 0.15, 0.14), (0.85, 0.55, 0.15, 0.70), 1.2),
    ("Nimp",   "drawing", (0.20, 0.65, 0.65, 0.14), (0.20, 0.65, 0.65, 0.70), 1.2),
    ("Oxide",  "drawing", (0.15, 0.70, 0.30, 0.40), (0.10, 0.55, 0.20, 0.90), 1.5),
    ("Poly",   "drawing", (0.88, 0.22, 0.22, 0.68), (0.72, 0.10, 0.10, 0.95), 1.5),
    ("Metal1", "drawing", (0.18, 0.48, 0.92, 0.55), (0.10, 0.35, 0.80, 0.95), 1.8),
    ("Metal1", "pin",     (0.10, 0.30, 0.75, 0.20), (0.05, 0.20, 0.60, 0.90), 1.2),
    ("Cont",   "drawing", (0.95, 0.95, 0.95, 0.95), (0.15, 0.15, 0.15, 1.00), 1.8),
]

CASES = [
    {
        "cell": "inv_drc_broken",
        "out": "case04_assura_drc_broken.png",
        "title": "Case 04 (Broken): Assura DRC Failure (gpdk090)",
        "subtitle": "2 Violations: METAL1.SP.1.1 (0.07 um < 0.12 um) & METAL1.W.1 (0.08 um < 0.12 um)",
        "badge": ("DRC FAILED: 2 ERRORS", (0.82, 0.14, 0.14)),
        "highlights": [
            (0.180, 1.262, 0.250, 1.738, (0.95, 0.08, 0.08), "METAL1.SP.1.1 (0.07 um < 0.12 um)", (0.48, 2.02)),
            (0.430, 1.460, 0.650, 1.540, (0.95, 0.08, 0.08), "METAL1.W.1 (0.08 um < 0.12 um)", (0.48, 1.10)),
        ],
    },
    {
        "cell": "inv_drc_fixed",
        "out": "case04_assura_drc_fixed.png",
        "title": "Case 04 (Fixed): Assura DRC Clean (gpdk090)",
        "subtitle": "6,800 Rules Checked | IN-OUT Spacing = 0.13 um (>= 0.12 um) | OUT Width = 0.24 um",
        "badge": ("DRC CLEAN: 0 ERRORS", (0.10, 0.58, 0.24)),
        "highlights": [
            (0.120, 1.360, 0.250, 1.640, (0.08, 0.62, 0.22), "Spacing = 0.13 um (>= 0.12 um)", (0.48, 2.02)),
            (0.430, 1.380, 1.000, 1.620, (0.08, 0.62, 0.22), "Width = 0.24 um (>= 0.12 um)", (0.48, 1.10)),
        ],
    },
    {
        "cell": "inv_lvs_broken",
        "out": "case05_assura_lvs_broken.png",
        "title": "Case 05 (Broken): Assura LVS Bulk Mismatch (gpdk090)",
        "subtitle": "DRC-Clean Layout | N-well Tap Miswired to GND -> PM0.B = GND (Expected VDD)",
        "badge": ("LVS MISMATCH: 2 NET / 1 DEV", (0.82, 0.14, 0.14)),
        "highlights": [
            (-0.92, 0.20, -0.68, 2.84, (0.95, 0.08, 0.08), "LVS Bug: Nwell Tap tied to GND!", (-0.05, 2.95)),
        ],
    },
    {
        "cell": "inv_lvs_fixed",
        "out": "case05_assura_lvs_fixed.png",
        "title": "Case 05 (Fixed): Assura LVS Matched (gpdk090)",
        "subtitle": "N-well Tap Wired to VDD | P-sub Tap Wired to GND | Schematic and Layout Match",
        "badge": ("LVS MATCHED: 0 ERRORS", (0.10, 0.58, 0.24)),
        "highlights": [
            (-0.92, 3.08, -0.68, 3.60, (0.08, 0.62, 0.22), "Fixed: Nwell Tap tied to VDD", (-0.05, 2.95)),
        ],
    },
]

def draw_rect_box(ctx, to_px, x1, y1, x2, y2):
    px1, py1 = to_px(x1, y2)
    px2, py2 = to_px(x2, y1)
    ctx.rectangle(px1, py1, px2 - px1, py2 - py1)

def render_case(geom, cfg):
    W, H = 960, 820
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    ctx = cairo.Context(surf)

    # Background
    ctx.set_source_rgb(0.98, 0.985, 0.99)
    ctx.rectangle(0, 0, W, H)
    ctx.fill()

    # Header bar
    ctx.set_source_rgb(0.11, 0.14, 0.20)
    ctx.rectangle(0, 0, W, 86)
    ctx.fill()

    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(20)
    ctx.set_source_rgb(1.0, 1.0, 1.0)
    ctx.move_to(24, 34)
    ctx.show_text(cfg["title"])

    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    ctx.set_font_size(13)
    ctx.set_source_rgb(0.82, 0.87, 0.94)
    ctx.move_to(24, 62)
    ctx.show_text(cfg["subtitle"])

    # Status badge
    b_text, b_col = cfg["badge"]
    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(13)
    ext = ctx.text_extents(b_text)
    bw, bh = ext[2] + 24, 30
    bx, by = W - bw - 22, 26
    ctx.set_source_rgb(*b_col)
    ctx.rectangle(bx, by, bw, bh)
    ctx.fill()
    ctx.set_source_rgb(1.0, 1.0, 1.0)
    ctx.move_to(bx + 12, by + 20)
    ctx.show_text(b_text)

    # Canvas plot area (left side) and Legend panel (right side)
    plot_x, plot_y, plot_w, plot_h = 68, 114, 610, 666
    ctx.set_source_rgb(1.0, 1.0, 1.0)
    ctx.rectangle(plot_x, plot_y, plot_w, plot_h)
    ctx.fill()
    ctx.set_source_rgb(0.75, 0.78, 0.84)
    ctx.set_line_width(1.2)
    ctx.rectangle(plot_x, plot_y, plot_w, plot_h)
    ctx.stroke()

    # World bounds in microns
    wx1, wx2 = -1.55, 1.55
    wy1, wy2 = -0.65, 4.15
    scale = min(plot_w / (wx2 - wx1), plot_h / (wy2 - wy1))
    ox = plot_x + (plot_w - (wx2 - wx1) * scale) / 2.0
    oy = plot_y + (plot_h - (wy2 - wy1) * scale) / 2.0

    def to_px(x, y):
        return ox + (x - wx1) * scale, oy + (wy2 - y) * scale

    # Grid lines every 0.5 um
    ctx.set_line_width(0.6)
    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    ctx.set_font_size(11)
    gx = -1.5
    while gx <= 1.51:
        px, _ = to_px(gx, 0)
        ctx.set_source_rgba(0.85, 0.88, 0.92, 0.8)
        ctx.move_to(px, plot_y)
        ctx.line_to(px, plot_y + plot_h)
        ctx.stroke()
        ctx.set_source_rgb(0.35, 0.38, 0.45)
        ctx.move_to(px - 14, plot_y + plot_h + 16)
        ctx.show_text("%.1f" % gx)
        gx += 0.5

    gy = -0.5
    while gy <= 4.01:
        _, py = to_px(0, gy)
        ctx.set_source_rgba(0.85, 0.88, 0.92, 0.8)
        ctx.move_to(plot_x, py)
        ctx.line_to(plot_x + plot_w, py)
        ctx.stroke()
        ctx.set_source_rgb(0.35, 0.38, 0.45)
        ctx.move_to(plot_x - 36, py + 4)
        ctx.show_text("%.1f" % gy)
        gy += 0.5

    # Axis titles
    ctx.set_source_rgb(0.20, 0.24, 0.30)
    ctx.set_font_size(12)
    ctx.move_to(plot_x + plot_w / 2.0 - 25, plot_y + plot_h + 34)
    ctx.show_text("X (um)")
    ctx.move_to(14, plot_y + plot_h / 2.0)
    ctx.show_text("Y (um)")

    # Clip to plot area before drawing layout shapes
    ctx.save()
    ctx.rectangle(plot_x, plot_y, plot_w, plot_h)
    ctx.clip()

    shapes = geom["shapes"]
    for layer, purpose, fill_rgba, stroke_rgba, lw in LAYER_STYLES:
        for sh in shapes:
            if sh["layer"] == layer and sh["purpose"] == purpose:
                draw_rect_box(ctx, to_px, sh["x1"], sh["y1"], sh["x2"], sh["y2"])
                ctx.set_source_rgba(*fill_rgba)
                ctx.fill_preserve()
                ctx.set_source_rgba(*stroke_rgba)
                ctx.set_line_width(lw)
                ctx.stroke()

    # Labels (pins)
    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(13)
    for lb in geom["labels"]:
        lx, ly = to_px(lb["x"], lb["y"])
        txt = lb["text"]
        te = ctx.text_extents(txt)
        ctx.set_source_rgba(1.0, 1.0, 1.0, 0.85)
        ctx.rectangle(lx - te[2]/2 - 4, ly - te[3]/2 - 4, te[2] + 8, te[3] + 8)
        ctx.fill()
        ctx.set_source_rgb(0.05, 0.12, 0.35)
        ctx.move_to(lx - te[2]/2, ly + te[3]/2 - 1)
        ctx.show_text(txt)

    # Device annotations
    ctx.set_font_size(12)
    for name, tx, ty in [("PM0 (240n/100n)", 0.50, 2.52), ("NM0 (120n/100n)", 0.50, 0.52), ("N-well Tap", -0.80, 2.40), ("P-sub Tap", -0.80, 0.02)]:
        px, py = to_px(tx, ty)
        te = ctx.text_extents(name)
        ctx.set_source_rgba(1.0, 1.0, 0.94, 0.82)
        ctx.rectangle(px - 3, py - te[3] - 3, te[2] + 6, te[3] + 6)
        ctx.fill()
        ctx.set_source_rgb(0.18, 0.20, 0.25)
        ctx.move_to(px, py)
        ctx.show_text(name)

    # Highlights / Error markers / Fix callouts
    for hx1, hy1, hx2, hy2, col, note, (nx, ny) in cfg["highlights"]:
        draw_rect_box(ctx, to_px, hx1, hy1, hx2, hy2)
        ctx.set_source_rgba(col[0], col[1], col[2], 0.22)
        ctx.fill_preserve()
        ctx.set_source_rgb(*col)
        ctx.set_line_width(2.6)
        ctx.set_dash([6.0, 4.0])
        ctx.stroke()
        ctx.set_dash([])

        # Callout line & label
        cx = (hx1 + hx2) / 2.0
        cy = (hy1 + hy2) / 2.0
        cpx, cpy = to_px(cx, cy)
        npx, npy = to_px(nx, ny)
        ctx.set_source_rgb(*col)
        ctx.set_line_width(1.6)
        ctx.move_to(cpx, cpy)
        ctx.line_to(npx, npy)
        ctx.stroke()

        ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
        ctx.set_font_size(12)
        te = ctx.text_extents(note)
        # Keep callout box inside plot right edge
        bx2 = min(npx, plot_x + plot_w - te[2] - 14)
        ctx.set_source_rgba(1.0, 1.0, 1.0, 0.95)
        ctx.rectangle(bx2 - 4, npy - te[3] - 5, te[2] + 10, te[3] + 10)
        ctx.fill_preserve()
        ctx.set_source_rgb(*col)
        ctx.set_line_width(1.5)
        ctx.stroke()
        ctx.move_to(bx2 + 1, npy - 1)
        ctx.show_text(note)

    ctx.restore()

    # Legend panel on right
    leg_x, leg_y, leg_w, leg_h = 700, 114, 238, 666
    ctx.set_source_rgb(1.0, 1.0, 1.0)
    ctx.rectangle(leg_x, leg_y, leg_w, leg_h)
    ctx.fill()
    ctx.set_source_rgb(0.75, 0.78, 0.84)
    ctx.set_line_width(1.2)
    ctx.rectangle(leg_x, leg_y, leg_w, leg_h)
    ctx.stroke()

    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(15)
    ctx.set_source_rgb(0.12, 0.16, 0.24)
    ctx.move_to(leg_x + 16, leg_y + 30)
    ctx.show_text("GPDK 90nm Layers")

    ly = leg_y + 58
    legend_items = [
        ("Nwell",  "Nwell",  "drawing"),
        ("Pimp (P+ Implant)", "Pimp", "drawing"),
        ("Nimp (N+ Implant)", "Nimp", "drawing"),
        ("Oxide (Active)", "Oxide", "drawing"),
        ("Poly (Gate)", "Poly", "drawing"),
        ("Metal1", "Metal1", "drawing"),
        ("Metal1 Pin", "Metal1", "pin"),
        ("Cont (Via0)", "Cont", "drawing"),
    ]
    style_map = dict(((l, p), (f, s, lw)) for l, p, f, s, lw in LAYER_STYLES)
    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    ctx.set_font_size(13)
    for label, l, p in legend_items:
        f, s, lw = style_map[(l, p)]
        ctx.rectangle(leg_x + 16, ly - 14, 26, 18)
        ctx.set_source_rgba(*f)
        ctx.fill_preserve()
        ctx.set_source_rgba(*s)
        ctx.set_line_width(lw)
        ctx.stroke()
        ctx.set_source_rgb(0.18, 0.20, 0.25)
        ctx.move_to(leg_x + 52, ly)
        ctx.show_text(label)
        ly += 34

    # Verification info box inside legend
    ly += 18
    ctx.set_source_rgb(0.95, 0.96, 0.98)
    ctx.rectangle(leg_x + 12, ly, leg_w - 24, 175)
    ctx.fill_preserve()
    ctx.set_source_rgb(0.80, 0.83, 0.88)
    ctx.set_line_width(1.0)
    ctx.stroke()

    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(13)
    ctx.set_source_rgb(0.12, 0.16, 0.24)
    ctx.move_to(leg_x + 22, ly + 26)
    ctx.show_text("Toolchain & Cell")
    ctx.select_font_face("Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    ctx.set_font_size(12)
    for idx, info in enumerate([
        "PDK: Cadence gpdk090 v4.6",
        "Virtuoso: IC6.1.5.500.15",
        "Checker: Assura 4.1",
        "Cell: pv_lib/" + cfg["cell"],
        "PM0: W=240nm, L=100nm",
        "NM0: W=120nm, L=100nm",
    ]):
        ctx.move_to(leg_x + 22, ly + 50 + idx * 20)
        ctx.show_text(info)

    out_path = os.path.join(OUT_DIR, cfg["out"])
    surf.write_to_png(out_path)
    print("WROTE:", out_path)

def main():
    if not os.path.exists(OUT_DIR):
        os.makedirs(OUT_DIR)
    data = json.load(open(GEOM_PATH))
    for cfg in CASES:
        render_case(data[cfg["cell"]], cfg)

if __name__ == "__main__":
    main()
