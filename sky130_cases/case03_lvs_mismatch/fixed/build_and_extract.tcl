crashbackups stop
drc on
drc style drc(full)
units internal

cellname rename (UNNAMED) asym_logic_fixed
# FIXED 1: Include sky130_fd_sc_hd__tapvpwrvgnd_1 to strap VPB->VPWR and VNB->VGND
box 0 0 0 0
getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0
box 92 0 92 0
getcell sky130_fd_sc_hd__inv_1 child 0 0
box 368 0 368 0
getcell sky130_fd_sc_hd__nand2_1 child 0 0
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

# FIXED 2: Proper pin assignment A -> inv_1/A -> nand2_1/A, B -> nand2_1/B
# inv_1/A (92+72=164..198, 221..255) -> A
box 164 221 198 255
paint locali
paint mcon
box 142 202 220 274
paint metal1
label A s metal1
port make 3

# inv_1/Y (92+164=256..290, 221..255) -> nand2_1/A (368+212=580..614, 221..255) via DRC-clean met2 bridge
box 256 221 290 255
paint locali
paint mcon
box 250 202 328 274
paint metal1
box 250 212 302 264
paint via1
box 236 192 328 420
paint metal2
box 236 330 636 420
paint metal2
box 558 192 636 420
paint metal2
box 571 212 623 264
paint via1
box 558 202 636 274
paint metal1
box 580 221 614 255
paint locali
paint mcon

# nand2_1/B (368+28=396..430, 221..255) -> B
box 396 221 430 255
paint locali
paint mcon
box 374 202 452 274
paint metal1
label B s metal1
port make 4

# nand2_1/Y (368+120=488..522, 85..119) -> Y
box 488 153 522 187
paint locali
paint mcon
box 482 124 530 200
paint metal1
label Y s metal1
port make 5

save asym_logic_fixed
gds write asym_logic_fixed.gds

select top cell
expand
drc check
drc catchup
puts "=== CASE03 FIXED DRC CHECK ==="
set cnt [drc list count]
if {[llength $cnt] == 0} {
    puts "DRC_ERRORS: 0"
} else {
    puts "DRC_ERRORS: $cnt"
    puts "DRC_DETAILS: [drc listall why]"
}

extract do local
extract all
ext2spice lvs
ext2spice -o asym_logic_fixed.spice
quit -noprompt
