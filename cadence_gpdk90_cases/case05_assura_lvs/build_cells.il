;; 1. Build reference schematic pv_lib:inv_lvs:schematic
cv_sch = dbOpenCellViewByType("pv_lib" "inv_lvs" "schematic" "schematic" "w")
unless(cv_sch error("Failed to open pv_lib:inv_lvs:schematic"))

pm_sym = dbOpenCellViewByType("gpdk090" "pmos1v" "symbol" "" "r")
nm_sym = dbOpenCellViewByType("gpdk090" "nmos1v" "symbol" "" "r")
ipin   = dbOpenCellViewByType("basic" "ipin" "symbol" "" "r")
opin   = dbOpenCellViewByType("basic" "opin" "symbol" "" "r")
iopin  = dbOpenCellViewByType("basic" "iopin" "symbol" "" "r")

dbCreateParamInst(cv_sch pm_sym "PM0" list(1.0 2.0) "R0" 1 list(
    list("w" "string" "240n")
    list("l" "string" "100n")
))
dbCreateParamInst(cv_sch nm_sym "NM0" list(1.0 1.0) "R0" 1 list(
    list("w" "string" "120n")
    list("l" "string" "100n")
))

schCreatePin(cv_sch ipin  "IN"  "input"       nil list(0.25 1.5)  "R0")
schCreatePin(cv_sch opin  "OUT" "output"      nil list(2.0  1.5)  "R0")
schCreatePin(cv_sch iopin "VDD" "inputOutput" nil list(1.25 2.75) "R0")
schCreatePin(cv_sch iopin "GND" "inputOutput" nil list(1.25 0.25) "R0")

;; IN net
schCreateWire(cv_sch "draw" "direct" list(list(0.25 1.5) list(0.75 1.5)) 0.0625 0.0625 0)
schCreateWire(cv_sch "draw" "direct" list(list(0.75 1.0) list(0.75 2.0)) 0.0625 0.0625 0)
schCreateWire(cv_sch "draw" "direct" list(list(0.75 2.0) list(1.0  2.0)) 0.0625 0.0625 0)
schCreateWire(cv_sch "draw" "direct" list(list(0.75 1.0) list(1.0  1.0)) 0.0625 0.0625 0)

;; OUT net
schCreateWire(cv_sch "draw" "direct" list(list(1.25 1.8125) list(1.25 1.1875)) 0.0625 0.0625 0)
schCreateWire(cv_sch "draw" "direct" list(list(1.25 1.5)    list(2.0  1.5))    0.0625 0.0625 0)

;; VDD net
schCreateWire(cv_sch "draw" "direct" list(list(1.25 2.75) list(1.25 2.1875)) 0.0625 0.0625 0)
schCreateWire(cv_sch "draw" "direct" list(list(1.25 2.0)  list(1.6  2.0) list(1.6 2.4) list(1.25 2.4)) 0.0625 0.0625 0)

;; GND net
schCreateWire(cv_sch "draw" "direct" list(list(1.25 0.25) list(1.25 0.8125)) 0.0625 0.0625 0)
schCreateWire(cv_sch "draw" "direct" list(list(1.25 1.0)  list(1.6  1.0) list(1.6 0.6) list(1.25 0.6)) 0.0625 0.0625 0)

schCheck(cv_sch)
dbSave(cv_sch)
printf("SCH_CHECK_ERRS=%L\n" cv_sch~>markers)
dbClose(cv_sch)
dbClose(pm_sym)
dbClose(nm_sym)
dbClose(ipin)
dbClose(opin)
dbClose(iopin)

;; 2. Build broken & fixed layouts
procedure(createInvLvsLayout(cellName isBroken)
    let((cv pm_lay nm_lay)
        cv = dbOpenCellViewByType("pv_lib" cellName "layout" "maskLayout" "w")
        unless(cv error("Failed to open pv_lib:%s:layout" cellName))

        pm_lay = dbOpenCellViewByType("gpdk090" "pmos1v" "layout" "" "r")
        nm_lay = dbOpenCellViewByType("gpdk090" "nmos1v" "layout" "" "r")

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

        ;; VDD and GND Metal1 rails
        dbCreateRect(cv list("Metal1" "drawing") list(list(-1.2 3.2) list(1.2 3.8)))
        dbCreateRect(cv list("Metal1" "pin")     list(list(-1.2 3.2) list(1.2 3.8)))
        dbCreateLabel(cv list("Metal1" "label") list(0.0 3.5) "VDD" "centerCenter" "R0" "stick" 0.2)

        dbCreateRect(cv list("Metal1" "drawing") list(list(-1.2 -0.4) list(1.2 0.2)))
        dbCreateRect(cv list("Metal1" "pin")     list(list(-1.2 -0.4) list(1.2 0.2)))
        dbCreateLabel(cv list("Metal1" "label") list(0.0 -0.1) "GND" "centerCenter" "R0" "stick" 0.2)

        ;; N-well tap (N+ Oxide + Nimp + Cont)
        dbCreateRect(cv list("Nimp" "drawing")   list(list(-1.05 2.2) list(-0.55 3.6)))
        dbCreateRect(cv list("Oxide" "drawing")  list(list(-0.95 2.3) list(-0.65 3.5)))
        if(isBroken then
            ;; LVS BUG: N-well tap Cont at y=2.64..2.76 wired down to GND rail (y=0.2..2.84), NOT touching VDD rail (y=3.2..3.8).
            ;; Shorts PM0 bulk (Nwell) to GND instead of VDD while keeping VDD & GND rails separate!
            dbCreateRect(cv list("Cont" "drawing")   list(list(-0.86 2.64) list(-0.74 2.76)))
            dbCreateRect(cv list("Metal1" "drawing") list(list(-0.92 0.2)  list(-0.68 2.84)))
        else
            ;; FIXED: N-well tap Cont at y=3.14..3.26 tied cleanly up to VDD rail
            dbCreateRect(cv list("Cont" "drawing")   list(list(-0.86 3.14) list(-0.74 3.26)))
            dbCreateRect(cv list("Metal1" "drawing") list(list(-0.92 3.08) list(-0.68 3.6)))
        )

        ;; P-sub tap (P+ Oxide + Pimp + Cont + M1 strap to GND)
        dbCreateRect(cv list("Pimp" "drawing")   list(list(-1.05 -0.25) list(-0.55 0.95)))
        dbCreateRect(cv list("Oxide" "drawing")  list(list(-0.95 -0.15) list(-0.65 0.85)))
        dbCreateRect(cv list("Cont" "drawing")   list(list(-0.86 0.24)  list(-0.74 0.36)))
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.92 -0.2)  list(-0.68 0.42)))

        ;; Shared Poly gate strip + landing pad + Cont
        dbCreateRect(cv list("Poly" "drawing") list(list(0.0 0.3) list(0.1 2.95)))
        dbCreateRect(cv list("Poly" "drawing") list(list(-0.07 1.40) list(0.17 1.60)))
        dbCreateRect(cv list("Cont" "drawing") list(list(-0.01 1.44) list(0.11 1.56)))

        ;; PM0 source -> VDD; NM0 source -> GND
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.28 2.4) list(-0.16 3.4)))
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.28 -0.1) list(-0.16 0.6)))

        ;; Shared drain (OUT) vertical Metal1 strap
        dbCreateRect(cv list("Metal1" "drawing") list(list(0.25 0.35) list(0.43 2.80)))

        ;; IN pin & Metal1 connection (>= 0.18 um from x=-0.68 so layout remains DRC-clean)
        dbCreateRect(cv list("Metal1" "drawing") list(list(-0.50 1.36) list(0.12 1.64)))
        dbCreateRect(cv list("Metal1" "pin")     list(list(-0.50 1.36) list(-0.18 1.64)))
        dbCreateLabel(cv list("Metal1" "label") list(-0.34 1.50) "IN" "centerCenter" "R0" "stick" 0.15)

        ;; OUT trace & pin
        dbCreateRect(cv list("Metal1" "drawing") list(list(0.43 1.38) list(1.00 1.62)))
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

createInvLvsLayout("inv_lvs_broken" t)
createInvLvsLayout("inv_lvs_fixed" nil)
exit()
