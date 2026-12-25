*******************************************************************************
****** inv_lvs schematic pv_lib  <vs>  inv_lvs_broken layout pv_lib
*******************************************************************************

Reduce Statistics
=================                               Original             Reduced
Cell/Device                               schematic  layout   schematic  layout
(nmos1v) MOS                                      1       1           1       1
(pmos1v) MOS                                      1       1           1       1

Match Statistics
================                                  Total             Unmatched
Cell/Device                               schematic  layout   schematic  layout
(nmos1v) MOS                                      1       1           0       0
(pmos1v) MOS                                      1       1           0       0
                                             ------  ------      ------  ------
Total                                             2       2           0       0

Match Statistics for Nets                         4       4           0       0

======================================================================[inv_lvs]
====== Bad Initial Net Bindings (nets don't match) ============================
===============================================================================

= = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = (badbind 1)
Schematic Net:  VDD
S       1   of pmos1v {D S}
S      *1   of pmos1v B

Layout Net:  VDD
L       1   of pmos1v {D S}

= = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = (badbind 2)
Schematic Net:  GND
S       1   of nmos1v {D S}
S       1   of nmos1v B

Layout Net:  GND
L      *1   of pmos1v B
L       1   of nmos1v {D S}
L       1   of nmos1v B

======================================================================[inv_lvs]
====== Suggested Terminal Rewire ==============================================
===============================================================================

In the layout, terminal 'B' of instance avD7_1 probably should connect to net 
VDD instead of net GND.
This makes a better match between layout net VDD and schematic net VDD.


======================================================================[inv_lvs]
====== Problem Schematic Nets (no exact match in layout) ======================
===============================================================================
S
S ?VDD
S       1   of pmos1v {D S}
S       1   of pmos1v B
S
S ?GND
S       1   of nmos1v {D S}
S       1   of nmos1v B

======================================================================[inv_lvs]
====== Problem Layout Nets (no exact match in schematic) ======================
===============================================================================
L
L ?VDD
L       1   of pmos1v {D S}
L
L ?GND
L       1   of pmos1v B
L       1   of nmos1v {D S}
L       1   of nmos1v B

======================================================================[inv_lvs]
====== Matched Instances with Bad Net Connections =============================
===============================================================================

= = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = =(badcon 1)
Schematic Instance: PM0  pmos1v
Layout Instance:    avD7_1  pmos1v

Pin        SchNet                      : LayNet
---        ------                      : ------
B          VDD                         : GND

======================================================================[inv_lvs]
====== Summary of Errors ======================================================
===============================================================================

Schematic  Layout     Error Type
---------  ------     ----------
 2          2         Bad Initial Net Bindings
 -          1         Suggested Terminal Rewire
 1          1         Matched Instances with Bad Net Connections

