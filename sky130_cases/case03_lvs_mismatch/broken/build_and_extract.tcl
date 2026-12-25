crashbackups stop
drc on
drc style drc(full)
units internal

cellname rename (UNNAMED) asym_logic_broken
# BROKEN 1: Missing sky130_fd_sc_hd__tapvpwrvgnd_1 cell (no VPB/VNB well/substrate taps!)
box 0 0 0 0
getcell sky130_fd_sc_hd__inv_1 child 0 0
box 276 0 276 0
getcell sky130_fd_sc_hd__nand2_1 child 0 0

# Power rails
box 0 -48 552 48
paint metal1
box 0 496 552 592
paint metal1
box 20 -20 80 20
label VGND s metal1
port make 1
box 20 520 80 560
label VPWR s metal1
port make 2

# BROKEN 2: Swapped A and B pins!
# inv_1/A (72..106, 221..255) incorrectly labeled B
box 72 221 106 255
paint locali
paint mcon
box 50 202 128 274
paint metal1
label B s metal1
port make 3

# inv_1/Y (164..198, 221..255) -> nand2_1/A (488..522, 221..255) via clean met2 bridge
box 164 221 198 255
paint locali
paint mcon
box 158 202 236 274
paint metal1
box 158 212 210 264
paint via1
box 144 192 236 420
paint metal2
box 144 330 544 420
paint metal2
box 466 192 544 420
paint metal2
box 479 212 531 264
paint via1
box 466 202 544 274
paint metal1
box 488 221 522 255
paint locali
paint mcon

# nand2_1/B (304..338, 221..255) incorrectly labeled A
box 304 221 338 255
paint locali
paint mcon
box 282 202 360 274
paint metal1
label A s metal1
port make 4

# nand2_1/Y (396..430, 85..119) -> Y
box 396 153 430 187
paint locali
paint mcon
box 390 124 438 200
paint metal1
label Y s metal1
port make 5

save asym_logic_broken
gds write asym_logic_broken.gds

select top cell
expand
extract do local
extract all
ext2spice lvs
ext2spice -o asym_logic_broken.spice
quit -noprompt
