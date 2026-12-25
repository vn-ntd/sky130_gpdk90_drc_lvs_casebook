# Headless KLayout GDS -> PNG renderer using Sky130A layer properties.
# Usage:
#   QT_QPA_PLATFORM=offscreen klayout -z -r render_layout.rb \
#     -rd gds=input.gds -rd cell=top -rd out=out.png [-rd lyp=sky130A.lyp] \
#     [-rd width=1200] [-rd height=800] [-rd box="xmin,ymin,xmax,ymax"]

pdk_root = ENV["PDK_ROOT"] || File.join(Dir.home, ".volare")
lyp_path = $lyp || File.join(pdk_root, "sky130A/libs.tech/klayout/tech/sky130A.lyp")
w = ($width || "1200").to_i
h = ($height || "800").to_i

lv = RBA::LayoutView::new
lv.load_layout($gds, false)
cv = lv.active_cellview
if $cell && !$cell.empty?
  cv.cell_name = $cell
end
lv.load_layer_props(lyp_path)
lv.set_config("background-color", "#111418")
lv.set_config("grid-visible", "true")
lv.set_config("text-visible", "true")
lv.max_hier

if $box && !$box.empty?
  coords = $box.split(",").map(&:to_f)
  lv.zoom_box(RBA::DBox::new(coords[0], coords[1], coords[2], coords[3]))
else
  lv.zoom_fit
end

lv.save_image($out, w, h)
puts "Rendered #{$out} (#{w}x#{h})"
