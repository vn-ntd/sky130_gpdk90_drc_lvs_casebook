crashbackups stop
drc on
drc style drc(full)
units internal

cellname rename (UNNAMED) drc_demo_broken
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

# Input A on inv_1/A (92+72=164..198, y=221..255)
box 164 221 198 255
paint locali
paint mcon
# VIOLATION 1 (met1.2): Two parallel met1 stripes spaced only 18 units (0.09um < 0.14um)!
box 140 202 220 264
paint metal1
box 140 282 220 344
paint metal1
box 150 210 210 256
label A s metal1
port make 3

# inv_1/Y (92+164=256..290, y=221..255) -> buf_1/A (368+29=397..431, y=221..255)
# VIOLATION 2 (via1 / met1.5): Undersized metal1 enclosure around via1 on inv_1/Y
box 256 221 290 255
paint locali
paint mcon
box 254 218 292 258
paint metal1
box 258 223 288 253
paint via1
box 248 214 438 262
paint metal2

# Connect met2 down to buf_1/A (397..431, y=221..255)
box 397 221 431 255
paint locali
paint mcon
box 375 202 453 274
paint metal1
box 388 212 440 264
paint via1
box 370 192 458 284
paint metal2

# VIOLATION 3 (met2.6): Undersized isolated met2 landing pad at buf_1/X (368+211=579..613, y=357..391)
# Area = 36 x 48 internal units (0.18um x 0.24um = 0.0432um^2 < 0.0676um^2)
box 579 357 613 391
paint locali
paint mcon
box 560 340 632 412
paint metal1
box 578 358 614 406
paint metal2
box 560 340 632 412
label X s metal1
port make 4

save drc_demo_broken
gds write drc_demo_broken.gds

select top cell
expand
drc check
drc catchup
puts "=== CASE02 BROKEN DRC CHECK ==="
set cnt [drc list count]
puts "DRC_ERRORS: $cnt"
puts "DRC_DETAILS: [drc listall why]"
quit -noprompt
