procedure(dumpCellGeom(p lib cell firstCell)
    let((cv firstShape b ll ur xform instMaster ib ill iur)
        cv = dbOpenCellViewByType(lib cell "layout" "" "r")
        unless(cv error("Cannot open %s:%s:layout" lib cell))
        unless(firstCell fprintf(p ",\n"))
        fprintf(p "  \"%s\": {\n    \"shapes\": [\n" cell)
        firstShape = t

        ;; Top-level shapes
        foreach(sh cv~>shapes
            if(sh~>objType != "label" then
                b = sh~>bBox
                ll = car(b)
                ur = cadr(b)
                unless(firstShape fprintf(p ",\n"))
                firstShape = nil
                fprintf(p "      {\"layer\": \"%s\", \"purpose\": \"%s\", \"x1\": %g, \"y1\": %g, \"x2\": %g, \"y2\": %g}"
                    car(sh~>lpp) cadr(sh~>lpp) car(ll) cadr(ll) car(ur) cadr(ur))
            )
        )

        ;; Instance shapes (1 level, transformed to top coordinates)
        foreach(inst cv~>instances
            instMaster = inst~>master
            xform = inst~>transform
            if(instMaster then
                foreach(ish instMaster~>shapes
                    if(ish~>objType != "label" then
                        ib = dbTransformBBox(ish~>bBox xform)
                        ill = car(ib)
                        iur = cadr(ib)
                        unless(firstShape fprintf(p ",\n"))
                        firstShape = nil
                        fprintf(p "      {\"layer\": \"%s\", \"purpose\": \"%s\", \"x1\": %g, \"y1\": %g, \"x2\": %g, \"y2\": %g}"
                            car(ish~>lpp) cadr(ish~>lpp) car(ill) cadr(ill) car(iur) cadr(iur))
                    )
                )
            )
        )
        fprintf(p "\n    ],\n    \"labels\": [\n")

        firstShape = t
        foreach(sh cv~>shapes
            if(sh~>objType == "label" then
                unless(firstShape fprintf(p ",\n"))
                firstShape = nil
                fprintf(p "      {\"text\": \"%s\", \"layer\": \"%s\", \"x\": %g, \"y\": %g}"
                    sh~>theLabel car(sh~>lpp) car(sh~>xy) cadr(sh~>xy))
            )
        )
        fprintf(p "\n    ]\n  }")
        dbClose(cv)
    )
)

p = outfile("/home/buet/pd_pv_casebook/cadence_gpdk90_cases/geom_dump.json" "w")
fprintf(p "{\n")
dumpCellGeom(p "pv_lib" "inv_drc_broken" t)
dumpCellGeom(p "pv_lib" "inv_drc_fixed" nil)
dumpCellGeom(p "pv_lib" "inv_lvs_broken" nil)
dumpCellGeom(p "pv_lib" "inv_lvs_fixed" nil)
fprintf(p "\n}\n")
close(p)
printf("GEOM_DUMP_OK\n")
exit()
