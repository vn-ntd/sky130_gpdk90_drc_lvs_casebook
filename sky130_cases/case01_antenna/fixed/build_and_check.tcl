crashbackups stop
drc on
drc style drc(full)
units internal

cellname rename (UNNAMED) ant_demo_fixed
box 0 0 0 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0
box 49724 0 49724 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0
box 49816 0 49816 0
getcell sky130_fd_sc_hd__diode_2 child 0 0
box 50000 0 50000 0
getcell sky130_fd_sc_hd__inv_1 child 0 0
box 50276 0 50276 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0

# Power rails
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

# Long 249.3um met3 trunk terminates at diode_2 left DIODE pin (49845..49879, 221..255)
box 0 208 49912 268
paint metal3
box 0 208 60 268
label IN s metal3
port make 3

# DRC-clean stack at diode_2/DIODE (center x=49862, y=238) up to met4
box 49845 221 49879 255
paint locali
paint mcon
box 49823 202 49901 274
paint metal1
box 49836 212 49888 264
paint via1
box 49816 192 49908 284
paint metal2
box 49834 210 49890 266
paint via2
box 49812 188 49912 288
paint metal3
box 49830 206 49894 270
paint via3
box 49812 188 49912 288
paint metal4

# DRC-clean stack at inv_1/A (center x=50089, y=238) up to met4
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
box 50039 188 50139 288
paint metal3
box 50057 206 50121 270
paint via3
box 50039 188 50139 288
paint metal4

# met4 layer-jump bridge from diode_2 stack to inv_1/A stack
box 49812 208 50139 268
paint metal4

# Output port Y on inv_1/Y (x=50164..50198 -> metal1 50158..50236 clears met1.2 >= 28)
box 50164 221 50198 255
paint locali
paint mcon
box 50158 202 50236 274
paint metal1
label Y s metal1
port make 4

save ant_demo_fixed
gds write ant_demo_fixed.gds

select top cell
expand
drc check
drc catchup
puts "=== CASE01 FIXED DRC CHECK ==="
set _drc [drc list count]
if {[llength $_drc] == 0} { puts "DRC_ERRORS: 0" } else { puts "DRC_ERRORS: $_drc" }
if {[llength [drc list count]] > 0} {
    puts "DRC_DETAILS: [drc listall why]"
}

extract do local
extract all
feedback clear
puts "=== CASE01 FIXED ANTENNA CHECK ==="
antennacheck -v
set ant_errs [feedback count]
puts "ANTENNA_VIOLATIONS: $ant_errs"
quit -noprompt
