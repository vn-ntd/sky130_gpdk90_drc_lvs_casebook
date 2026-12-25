procedure(createInvDrcLayout(cellName isBroken)
    let((cv pm_lay nm_lay)
        cv = dbOpenCellViewByType("pv_lib" cellName "layout" "maskLayout" "w")
        unless(cv error("Failed to open pv_lib:%s:layout" cellName))

        pm_lay = dbOpenCellViewByType("gpdk090" "pmos1v" "layout" "" "r")
        nm_lay = dbOpenCellViewByType("gpdk090" "nmos1v" "layout" "" "r")

        ;; Place PM0 (W=240n, L=100n) at (0.0, 2.5) and NM0 (W=120n, L=100n) at (0.0, 0.5)
        dbCreateParamInst(cv pm_lay "PM0" list(0.0 2.5) "R0" 1 list(
            list("fw" "float" 2.4e-7)
            list("l"  "float" 1.0e-7)
        ))
        dbCreateParamInst(cv nm_lay "NM0" list(0.0 0.5) "R0" 1 list(
            list("fw" "float" 1.2e-7)
            list("l"  "float" 1.0e-7)
        ))

        ;; Nwell covering PM0 (W=240n) and Ntap
        dbCreateRect(cv list("Nwell" "drawing") list(list(-1.1 1.7) list(1.1 3.9)))

        ;; VDD and GND Metal1 power rails (y=3.2..3.8 and y=-0.4..0.2)
        dbCreateRect(cv list("Metal1" "drawing") list(list(-1.2 3.2) list(1.2 3.8)))
        dbCreateRect(cv list("Metal1" "pin")     list(list(-1.2 3.2) list(1.2 3.8)))
        dbCreateLabel(cv list("Metal1" "label") list(0.0 3.5) "VDD" "centerCenter" "R0" "stick" 0.2)

        dbCreateRect(cv list("Metal1" "drawing") list(list(-1.2 -0.4) list(1.2 0.2)))
        dbCreateRect(cv list("Metal1" "pin")     list(list(-1.2 -0.4) list(1.2 0.2)))
        dbCreateLabel(cv list("Metal1" "label") list(0.0 -0.1) "GND" "centerCenter" "R0" "stick" 0.2)

        ;; N-well tap (N+ Oxide + Nimp + Cont + M1 strap to VDD)
        dbCreateRect(cv list("Nimp" "drawing")   list(list(-1.05 2.2) list(-0.55 3.6)))
        dbCreateRect(cv list("Oxide" "drawing")  list(list(-0.95 2.3) list(-0.65 3.5)))
        dbCreateRect(cv list("Cont" "drawing")   list(list(-0.86 3.14) list(-0.74 3.26)))
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.92 3.08) list(-0.68 3.6)))

        ;; P-sub tap (P+ Oxide + Pimp + Cont + M1 strap to GND)
        dbCreateRect(cv list("Pimp" "drawing")   list(list(-1.05 -0.25) list(-0.55 0.95)))
        dbCreateRect(cv list("Oxide" "drawing")  list(list(-0.95 -0.15) list(-0.65 0.85)))
        dbCreateRect(cv list("Cont" "drawing")   list(list(-0.86 0.24) list(-0.74 0.36)))
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.92 -0.2) list(-0.68 0.42)))

        ;; Shared Poly gate strip (x=0.0..0.1) + Poly landing pad for 0.12x0.12 Cont
        dbCreateRect(cv list("Poly" "drawing") list(list(0.0 0.3) list(0.1 2.95)))
        dbCreateRect(cv list("Poly" "drawing") list(list(-0.07 1.40) list(0.17 1.60)))
        dbCreateRect(cv list("Cont" "drawing") list(list(-0.01 1.44) list(0.11 1.56)))

        ;; PM0 source (left M1 at x=-0.28..-0.16) to VDD rail; NM0 source to GND rail
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.28 2.4) list(-0.16 3.4)))
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.28 -0.1) list(-0.16 0.6)))

        ;; Shared drain (OUT) vertical Metal1 strap at x=0.25..0.43 (PM0 drain <-> NM0 drain)
        dbCreateRect(cv list("Metal1" "drawing") list(list(0.25 0.35) list(0.43 2.80)))

        ;; IN pin & Metal1 connection to Poly Cont
        if(isBroken then
            ;; VIOLATION 1 (METAL1.SP.1.1 < 0.12 um): IN pad extended to x=0.18, only 0.07 um from OUT strap (x=0.25)
            dbCreateRect(cv list("Metal1" "drawing") list(list(-0.65 1.36) list(0.18 1.64)))
        else
            ;; FIXED: IN Metal1 ends at x=0.12, giving 0.13 um space to OUT strap (>= 0.12 um)
            dbCreateRect(cv list("Metal1" "drawing") list(list(-0.65 1.36) list(0.12 1.64)))
        )
        dbCreateRect(cv list("Metal1" "pin")     list(list(-0.65 1.36) list(-0.25 1.64)))
        dbCreateLabel(cv list("Metal1" "label") list(-0.45 1.50) "IN" "centerCenter" "R0" "stick" 0.15)

        ;; OUT horizontal trace + pin
        if(isBroken then
            ;; VIOLATION 2 (METAL1.W.1 < 0.12 um): narrow 0.08 um OUT trace (y=1.46..1.54)
            dbCreateRect(cv list("Metal1" "drawing") list(list(0.43 1.46) list(1.00 1.54)))
        else
            ;; FIXED: 0.24 um OUT trace (>= 0.12 um)
            dbCreateRect(cv list("Metal1" "drawing") list(list(0.43 1.38) list(1.00 1.62)))
        )
        dbCreateRect(cv list("Metal1" "pin")     list(list(0.65 1.38) list(1.00 1.62)))
        dbCreateLabel(cv list("Metal1" "label") list(0.82 1.50) "OUT" "centerCenter" "R0" "stick" 0.15)

        dbCreateRect(cv list("prBoundary" "boundary") list(list(-1.4 -0.5) list(1.4 4.0)))
        dbSave(cv)
        dbClose(cv)
        dbClose(pm_lay)
        dbClose(nm_lay)
        printf("CREATED_LAYOUT: pv_lib:%s:layout\n" cellName)
    )
)

createInvDrcLayout("inv_drc_broken" t)
createInvDrcLayout("inv_drc_fixed" nil)
exit()
