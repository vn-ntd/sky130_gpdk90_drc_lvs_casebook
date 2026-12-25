// Golden structural Sky130A netlist: Y = ~((~A) & B)
module asym_logic (
    input  wire A,
    input  wire B,
    inout  wire VPWR,
    inout  wire VGND,
    output wire Y
);
    wire n_abar;

    sky130_fd_sc_hd__inv_1 u_inv (
        .A    (A),
        .VGND (VGND),
        .VNB  (VGND),
        .VPB  (VPWR),
        .VPWR (VPWR),
        .Y    (n_abar)
    );

    sky130_fd_sc_hd__nand2_1 u_nand (
        .A    (n_abar),
        .B    (B),
        .VGND (VGND),
        .VNB  (VGND),
        .VPB  (VPWR),
        .VPWR (VPWR),
        .Y    (Y)
    );
endmodule
