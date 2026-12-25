crashbackups stop
drc on
drc style drc(full)
units internal

cellname rename (UNNAMED) ant_demo_broken
box 0 0 0 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0
box 50000 0 50000 0
getcell sky130_fd_sc_hd__inv_1 child 0 0
box 50276 0 50276 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0

# Power rails across standard-cell row
box 0 -48 50368 48
paint metal1
box 0 496 50368 592
paint metal1
box 20 -20 80 20
label VGND s metal1
port make 1
box 20 520 80 560
label VPWR s metal1
port make 2

# Long 250um met3 input net directly into inv_1/A (50072..50106, 221..255)
# met3 width = 60 (0.30um)
box 0 208 50135 268
paint metal3
box 0 208 60 268
label IN s metal3
port make 3

# DRC-clean via stack at inv_1/A (center x=50089, y=238)
box 50072 221 50106 255
paint locali
paint mcon
box 50050 202 50128 274
paint metal1
box 50063 212 50115 264
paint via1
box 50043 192 50135 284
paint metal2
box 50061 210 50117 266
paint via2
box 50043 192 50135 284
paint metal3

# Output port Y on inv_1/Y (50164..50198, 221..255)
box 50164 221 50198 255
paint locali
paint mcon
box 50158 202 50236 274
paint metal1
label Y s metal1
port make 4

save ant_demo_broken
gds write ant_demo_broken.gds

select top cell
expand
drc check
drc catchup
puts "=== CASE01 BROKEN DRC CHECK ==="
set _drc [drc list count]
if {[llength $_drc] == 0} { puts "DRC_ERRORS: 0" } else { puts "DRC_ERRORS: $_drc" }
if {[llength [drc list count]] > 0} {
    puts "DRC_DETAILS: [drc listall why]"
}

extract do local
extract all
feedback clear
puts "=== CASE01 BROKEN ANTENNA CHECK ==="
antennacheck -v
set ant_errs [feedback count]
puts "ANTENNA_VIOLATIONS: $ant_errs"
for {set i 1} {$i <= $ant_errs} {incr i} {
    feedback find $i
    puts "VIOLATION_${i}_WHY: [feedback why]"
}
quit -noprompt
