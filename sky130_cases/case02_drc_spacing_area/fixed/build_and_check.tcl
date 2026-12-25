crashbackups stop
drc on
drc style drc(full)
units internal

cellname rename (UNNAMED) drc_demo_fixed
box 0 0 0 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0
box 92 0 92 0
getcell sky130_fd_sc_hd__inv_1 child 0 0
box 368 0 368 0
getcell sky130_fd_sc_hd__buf_1 child 0 0
box 644 0 644 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0

# Power rails
box 0 -48 736 48
paint metal1
box 0 496 736 592
paint metal1
box 20 -20 80 20
label VGND s metal1
port make 1
box 20 520 80 560
label VPWR s metal1
port make 2

# Input A on inv_1/A: FIXED met1 spacing = 36 units (0.18um >= 0.14um)
box 164 221 198 255
paint locali
paint mcon
box 140 202 212 264
paint metal1
box 140 300 212 362
paint metal1
box 150 210 210 256
label A s metal1
port make 3

# inv_1/Y -> buf_1/A: FIXED via1 size (52x52) and met1/met2 enclosure
box 256 221 290 255
paint locali
paint mcon
box 244 202 316 274
paint metal1
box 247 212 299 264
paint via1
box 230 192 458 284
paint metal2

# Connect met2 down to buf_1/A
box 397 221 431 255
paint locali
paint mcon
box 375 202 453 274
paint metal1
box 388 212 440 264
paint via1

# Output X on buf_1/X: FIXED met2 landing pad = 92x92 (0.46um x 0.46um = 0.212um^2 >= 0.0676um^2)
box 579 357 613 391
paint locali
paint mcon
box 557 338 635 410
paint metal1
box 570 348 622 400
paint via1
box 550 328 642 420
paint metal2
box 557 338 635 410
label X s metal1
port make 4

save drc_demo_fixed
gds write drc_demo_fixed.gds

select top cell
expand
drc check
drc catchup
puts "=== CASE02 FIXED DRC CHECK ==="
set cnt [drc list count]
if {[llength $cnt] == 0} {
    puts "DRC_ERRORS: 0"
} else {
    puts "DRC_ERRORS: $cnt"
    puts "DRC_DETAILS: [drc listall why]"
}
quit -noprompt
