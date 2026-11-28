;; =====================================================================
;;  alu4_import.il  --  builds the 4-bit ALU schematics in Cadence Virtuoso
;;
;;  HOW TO USE (in the CIW, the Virtuoso main window):
;;    1. CONFIG below already has your cell names (from your library list).
;;    2. load("/full/path/to/alu4_import.il")
;;    3. It builds version A (cell ALU4_VER3) and prints a report.
;;       Other versions:  alu4Make("N")  alu4Make("B")  alu4Make("C")
;;
;;  Every symbol is placed and each of its pins gets a short wire with a
;;  wire label carrying the net name. Pins with the same label are
;;  connected (this is the same as drawing the wire).
;;  Nothing is built if a cell or a pin name is not found: the report
;;  says exactly which name to change in CONFIG.
;; =====================================================================

;; ---------------------------- CONFIG --------------------------------
;; Library that holds your cells; the ALU cells are created here too.
;; Leave it "" and the script finds the library that has 8x1MUX and 4BITADDER.
alu4Lib = ""

;; Your cell name for each block:  ( key  ("name" "other name to try" ...)  [library] )
;; The first name whose symbol has all the needed pins is used; if none fits,
;; the whole library is searched for a cell with those pins.
alu4Cell = '(
  ("AND2" ("AND" "AND2"))          ; 2-input AND gate
  ("OR2"  ("OR" "OR2"))            ; 2-input OR gate
  ("XOR2" ("XOR" "XOR2"))          ; 2-input XOR gate
  ("NOT"  ("NOT" "INV"))           ; inverter
  ("MUX8" ("8x1MUX"))              ; 8-to-1 multiplexer
  ("DEC"  ("DECODER"))             ; 3-to-8 decoder
  ("ADD4" ("4BITADDER"))           ; 4-bit adder
  ("SUB4" ("4BITsubtractior"))     ; 4-bit subtractor (spelled as in your library)
  ("MUL4" ("4BITmultiplier"))      ; 4-bit multiplier
  ("DIV4" ("4BIT_DIV_ROW"))        ; full 4-bit divider (in your library it is named 4BIT_DIV_ROW)
  ("PMOS" ("pmos1v") "gpdk045")    ; header switch, version C only
)

;; Pin names: list only the pins whose name on YOUR symbol differs from
;; the guide's name.  ( key  ( ("guide name" "your name") ... ) )
;; Guide names: AND2/OR2/XOR2: VA VB VOUT;  NOT: IN OUT;
;; MUX8: N0..N7 S2 S1 S0 VOUT;  DEC: S2 S1 S0 EN0..EN7;
;; ADD4: A3..A0 B3..B0 S3..S0 COUT;  SUB4: A3..A0 B3..B0 D3..D0 BOUT;
;; MUL4: A3..A0 B3..B0 P7..P0;  DIV4: A3..A0 B3..B0 Q3..Q0 R3..R0;
;; every block: VDD GND (power);  PMOS: G S D B.
;; Use "-" as your name if your symbol has no such pin (e.g. a gate that
;; uses global vdd!/gnd! instead of VDD/GND pins):  ("AND2" (("VDD" "-") ("GND" "-")))
;; Example:  ("ADD4" (("S3" "SUM3") ("S2" "SUM2") ("S1" "SUM1") ("S0" "SUM0")))
alu4Pin = '(
  ("NOT" (("GND" "VSS")))  ; your NOT gate's ground pin is called VSS
)

;; Set to t to replace a cell that already exists (default: refuse).
alu4Overwrite = nil
;; ---------------------------------------------------------------------


;; ============================ DATA ==================================
;; Generated from the verified netlist (19,376 simulation checks).
;; Each instance: ( name key ( (pin net) ... ) )
alu4Data_N = (list "ALU4_VER1" "N"
  '("A3" "A2" "A1" "A0" "B3" "B2" "B1" "B0" "S3" "S2" "S1" "S0")
  '("Y7" "Y6" "Y5" "Y4" "Y3" "Y2" "Y1" "Y0")
  '(
   ( ()
     (("U_ADD" "ADD4" (("A3" "A3") ("A2" "A2") ("A1" "A1") ("A0" "A0") ("B3" "B3") ("B2" "B2") ("B1" "B1") ("B0" "B0") ("S3" "SUM3") ("S2" "SUM2") ("S1" "SUM1") ("S0" "SUM0") ("COUT" "COUT") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_SUB" "SUB4" (("A3" "A3") ("A2" "A2") ("A1" "A1") ("A0" "A0") ("B3" "B3") ("B2" "B2") ("B1" "B1") ("B0" "B0") ("D3" "D3") ("D2" "D2") ("D1" "D1") ("D0" "D0") ("BOUT" "BOUT") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_MUL" "MUL4" (("A3" "A3") ("A2" "A2") ("A1" "A1") ("A0" "A0") ("B3" "B3") ("B2" "B2") ("B1" "B1") ("B0" "B0") ("P7" "P7") ("P6" "P6") ("P5" "P5") ("P4" "P4") ("P3" "P3") ("P2" "P2") ("P1" "P1") ("P0" "P0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_DIV" "DIV4" (("A3" "A3") ("A2" "A2") ("A1" "A1") ("A0" "A0") ("B3" "B3") ("B2" "B2") ("B1" "B1") ("B0" "B0") ("Q3" "Q3") ("Q2" "Q2") ("Q1" "Q1") ("Q0" "Q0") ("R3" "R3") ("R2" "R2") ("R1" "R1") ("R0" "R0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_AND_G3" "AND2" (("VA" "A3") ("VB" "B3") ("VOUT" "LA3") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G2" "AND2" (("VA" "A2") ("VB" "B2") ("VOUT" "LA2") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G1" "AND2" (("VA" "A1") ("VB" "B1") ("VOUT" "LA1") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G0" "AND2" (("VA" "A0") ("VB" "B0") ("VOUT" "LA0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_OR_G3" "OR2" (("VA" "A3") ("VB" "B3") ("VOUT" "LO3") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G2" "OR2" (("VA" "A2") ("VB" "B2") ("VOUT" "LO2") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G1" "OR2" (("VA" "A1") ("VB" "B1") ("VOUT" "LO1") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G0" "OR2" (("VA" "A0") ("VB" "B0") ("VOUT" "LO0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_XOR_G3" "XOR2" (("VA" "A3") ("VB" "B3") ("VOUT" "LX3") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G2" "XOR2" (("VA" "A2") ("VB" "B2") ("VOUT" "LX2") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G1" "XOR2" (("VA" "A1") ("VB" "B1") ("VOUT" "LX1") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G0" "XOR2" (("VA" "A0") ("VB" "B0") ("VOUT" "LX0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_NOT_G3" "NOT" (("IN" "A3") ("OUT" "LN3") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G2" "NOT" (("IN" "A2") ("OUT" "LN2") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G1" "NOT" (("IN" "A1") ("OUT" "LN1") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G0" "NOT" (("IN" "A0") ("OUT" "LN0") ("VDD" "VDD") ("GND" "GND")))) )
  )
  '(
   (4 (("MUX_Y7" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P7") ("N3" "R3") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y7") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y6" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P6") ("N3" "R2") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y6") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y5" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P5") ("N3" "R1") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y5") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y4" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "COUT") ("N1" "BOUT") ("N2" "P4") ("N3" "R0") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y4") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y3" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM3") ("N1" "D3") ("N2" "P3") ("N3" "Q3") ("N4" "LA3") ("N5" "LO3") ("N6" "LX3") ("N7" "LN3") ("VOUT" "M3") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y2" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM2") ("N1" "D2") ("N2" "P2") ("N3" "Q2") ("N4" "LA2") ("N5" "LO2") ("N6" "LX2") ("N7" "LN2") ("VOUT" "M2") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y1" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM1") ("N1" "D1") ("N2" "P1") ("N3" "Q1") ("N4" "LA1") ("N5" "LO1") ("N6" "LX1") ("N7" "LN1") ("VOUT" "M1") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y0" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM0") ("N1" "D0") ("N2" "P0") ("N3" "Q0") ("N4" "LA0") ("N5" "LO0") ("N6" "LX0") ("N7" "LN0") ("VOUT" "M0") ("VDD" "VDD") ("GND" "GND")))))
   (5 (("INV_AND" "AND2" (("VA" "S3") ("VB" "S2") ("VOUT" "INV") ("VDD" "VDD") ("GND" "GND"))) ("INV_X3" "XOR2" (("VA" "M3") ("VB" "INV") ("VOUT" "Y3") ("VDD" "VDD") ("GND" "GND"))) ("INV_X2" "XOR2" (("VA" "M2") ("VB" "INV") ("VOUT" "Y2") ("VDD" "VDD") ("GND" "GND"))) ("INV_X1" "XOR2" (("VA" "M1") ("VB" "INV") ("VOUT" "Y1") ("VDD" "VDD") ("GND" "GND"))) ("INV_X0" "XOR2" (("VA" "M0") ("VB" "INV") ("VOUT" "Y0") ("VDD" "VDD") ("GND" "GND")))))
  ))

alu4Data_B = (list "ALU4_VER2" "B"
  '("A3" "A2" "A1" "A0" "B3" "B2" "B1" "B0" "S3" "S2" "S1" "S0")
  '("Y7" "Y6" "Y5" "Y4" "Y3" "Y2" "Y1" "Y0")
  '(
   ( (("ISO0_A3" "AND2" (("VA" "A3") ("VB" "EN0") ("VOUT" "A3_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A2" "AND2" (("VA" "A2") ("VB" "EN0") ("VOUT" "A2_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A1" "AND2" (("VA" "A1") ("VB" "EN0") ("VOUT" "A1_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A0" "AND2" (("VA" "A0") ("VB" "EN0") ("VOUT" "A0_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B3" "AND2" (("VA" "B3") ("VB" "EN0") ("VOUT" "B3_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B2" "AND2" (("VA" "B2") ("VB" "EN0") ("VOUT" "B2_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B1" "AND2" (("VA" "B1") ("VB" "EN0") ("VOUT" "B1_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B0" "AND2" (("VA" "B0") ("VB" "EN0") ("VOUT" "B0_0") ("VDD" "VDD") ("GND" "GND"))))
     (("U_ADD" "ADD4" (("A3" "A3_0") ("A2" "A2_0") ("A1" "A1_0") ("A0" "A0_0") ("B3" "B3_0") ("B2" "B2_0") ("B1" "B1_0") ("B0" "B0_0") ("S3" "SUM3") ("S2" "SUM2") ("S1" "SUM1") ("S0" "SUM0") ("COUT" "COUT") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO1_A3" "AND2" (("VA" "A3") ("VB" "EN1") ("VOUT" "A3_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A2" "AND2" (("VA" "A2") ("VB" "EN1") ("VOUT" "A2_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A1" "AND2" (("VA" "A1") ("VB" "EN1") ("VOUT" "A1_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A0" "AND2" (("VA" "A0") ("VB" "EN1") ("VOUT" "A0_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B3" "AND2" (("VA" "B3") ("VB" "EN1") ("VOUT" "B3_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B2" "AND2" (("VA" "B2") ("VB" "EN1") ("VOUT" "B2_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B1" "AND2" (("VA" "B1") ("VB" "EN1") ("VOUT" "B1_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B0" "AND2" (("VA" "B0") ("VB" "EN1") ("VOUT" "B0_1") ("VDD" "VDD") ("GND" "GND"))))
     (("U_SUB" "SUB4" (("A3" "A3_1") ("A2" "A2_1") ("A1" "A1_1") ("A0" "A0_1") ("B3" "B3_1") ("B2" "B2_1") ("B1" "B1_1") ("B0" "B0_1") ("D3" "D3") ("D2" "D2") ("D1" "D1") ("D0" "D0") ("BOUT" "BOUT") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO2_A3" "AND2" (("VA" "A3") ("VB" "EN2") ("VOUT" "A3_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A2" "AND2" (("VA" "A2") ("VB" "EN2") ("VOUT" "A2_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A1" "AND2" (("VA" "A1") ("VB" "EN2") ("VOUT" "A1_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A0" "AND2" (("VA" "A0") ("VB" "EN2") ("VOUT" "A0_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B3" "AND2" (("VA" "B3") ("VB" "EN2") ("VOUT" "B3_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B2" "AND2" (("VA" "B2") ("VB" "EN2") ("VOUT" "B2_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B1" "AND2" (("VA" "B1") ("VB" "EN2") ("VOUT" "B1_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B0" "AND2" (("VA" "B0") ("VB" "EN2") ("VOUT" "B0_2") ("VDD" "VDD") ("GND" "GND"))))
     (("U_MUL" "MUL4" (("A3" "A3_2") ("A2" "A2_2") ("A1" "A1_2") ("A0" "A0_2") ("B3" "B3_2") ("B2" "B2_2") ("B1" "B1_2") ("B0" "B0_2") ("P7" "P7") ("P6" "P6") ("P5" "P5") ("P4" "P4") ("P3" "P3") ("P2" "P2") ("P1" "P1") ("P0" "P0") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO3_A3" "AND2" (("VA" "A3") ("VB" "EN3") ("VOUT" "A3_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A2" "AND2" (("VA" "A2") ("VB" "EN3") ("VOUT" "A2_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A1" "AND2" (("VA" "A1") ("VB" "EN3") ("VOUT" "A1_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A0" "AND2" (("VA" "A0") ("VB" "EN3") ("VOUT" "A0_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B3" "AND2" (("VA" "B3") ("VB" "EN3") ("VOUT" "B3_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B2" "AND2" (("VA" "B2") ("VB" "EN3") ("VOUT" "B2_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B1" "AND2" (("VA" "B1") ("VB" "EN3") ("VOUT" "B1_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B0" "AND2" (("VA" "B0") ("VB" "EN3") ("VOUT" "B0_3") ("VDD" "VDD") ("GND" "GND"))))
     (("U_DIV" "DIV4" (("A3" "A3_3") ("A2" "A2_3") ("A1" "A1_3") ("A0" "A0_3") ("B3" "B3_3") ("B2" "B2_3") ("B1" "B1_3") ("B0" "B0_3") ("Q3" "Q3") ("Q2" "Q2") ("Q1" "Q1") ("Q0" "Q0") ("R3" "R3") ("R2" "R2") ("R1" "R1") ("R0" "R0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_AND_G3" "AND2" (("VA" "A3") ("VB" "B3") ("VOUT" "LA3") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G2" "AND2" (("VA" "A2") ("VB" "B2") ("VOUT" "LA2") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G1" "AND2" (("VA" "A1") ("VB" "B1") ("VOUT" "LA1") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G0" "AND2" (("VA" "A0") ("VB" "B0") ("VOUT" "LA0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_OR_G3" "OR2" (("VA" "A3") ("VB" "B3") ("VOUT" "LO3") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G2" "OR2" (("VA" "A2") ("VB" "B2") ("VOUT" "LO2") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G1" "OR2" (("VA" "A1") ("VB" "B1") ("VOUT" "LO1") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G0" "OR2" (("VA" "A0") ("VB" "B0") ("VOUT" "LO0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_XOR_G3" "XOR2" (("VA" "A3") ("VB" "B3") ("VOUT" "LX3") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G2" "XOR2" (("VA" "A2") ("VB" "B2") ("VOUT" "LX2") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G1" "XOR2" (("VA" "A1") ("VB" "B1") ("VOUT" "LX1") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G0" "XOR2" (("VA" "A0") ("VB" "B0") ("VOUT" "LX0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_NOT_G3" "NOT" (("IN" "A3") ("OUT" "LN3") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G2" "NOT" (("IN" "A2") ("OUT" "LN2") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G1" "NOT" (("IN" "A1") ("OUT" "LN1") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G0" "NOT" (("IN" "A0") ("OUT" "LN0") ("VDD" "VDD") ("GND" "GND")))) )
  )
  '(
   (1 (("DEC" "DEC" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("EN0" "EN0") ("EN1" "EN1") ("EN2" "EN2") ("EN3" "EN3") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y7" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P7") ("N3" "R3") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y7") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y6" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P6") ("N3" "R2") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y6") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y5" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P5") ("N3" "R1") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y5") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y4" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "COUT") ("N1" "BOUT") ("N2" "P4") ("N3" "R0") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y4") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y3" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM3") ("N1" "D3") ("N2" "P3") ("N3" "Q3") ("N4" "LA3") ("N5" "LO3") ("N6" "LX3") ("N7" "LN3") ("VOUT" "M3") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y2" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM2") ("N1" "D2") ("N2" "P2") ("N3" "Q2") ("N4" "LA2") ("N5" "LO2") ("N6" "LX2") ("N7" "LN2") ("VOUT" "M2") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y1" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM1") ("N1" "D1") ("N2" "P1") ("N3" "Q1") ("N4" "LA1") ("N5" "LO1") ("N6" "LX1") ("N7" "LN1") ("VOUT" "M1") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y0" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM0") ("N1" "D0") ("N2" "P0") ("N3" "Q0") ("N4" "LA0") ("N5" "LO0") ("N6" "LX0") ("N7" "LN0") ("VOUT" "M0") ("VDD" "VDD") ("GND" "GND")))))
   (5 (("INV_AND" "AND2" (("VA" "S3") ("VB" "S2") ("VOUT" "INV") ("VDD" "VDD") ("GND" "GND"))) ("INV_X3" "XOR2" (("VA" "M3") ("VB" "INV") ("VOUT" "Y3") ("VDD" "VDD") ("GND" "GND"))) ("INV_X2" "XOR2" (("VA" "M2") ("VB" "INV") ("VOUT" "Y2") ("VDD" "VDD") ("GND" "GND"))) ("INV_X1" "XOR2" (("VA" "M1") ("VB" "INV") ("VOUT" "Y1") ("VDD" "VDD") ("GND" "GND"))) ("INV_X0" "XOR2" (("VA" "M0") ("VB" "INV") ("VOUT" "Y0") ("VDD" "VDD") ("GND" "GND")))))
  ))

alu4Data_A = (list "ALU4_VER3" "A"
  '("A3" "A2" "A1" "A0" "B3" "B2" "B1" "B0" "S3" "S2" "S1" "S0")
  '("Y7" "Y6" "Y5" "Y4" "Y3" "Y2" "Y1" "Y0")
  '(
   ( (("ISO0_A3" "AND2" (("VA" "A3") ("VB" "EN0") ("VOUT" "A3_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A2" "AND2" (("VA" "A2") ("VB" "EN0") ("VOUT" "A2_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A1" "AND2" (("VA" "A1") ("VB" "EN0") ("VOUT" "A1_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A0" "AND2" (("VA" "A0") ("VB" "EN0") ("VOUT" "A0_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B3" "AND2" (("VA" "B3") ("VB" "EN0") ("VOUT" "B3_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B2" "AND2" (("VA" "B2") ("VB" "EN0") ("VOUT" "B2_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B1" "AND2" (("VA" "B1") ("VB" "EN0") ("VOUT" "B1_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B0" "AND2" (("VA" "B0") ("VB" "EN0") ("VOUT" "B0_0") ("VDD" "VDD") ("GND" "GND"))))
     (("U_ADD" "ADD4" (("A3" "A3_0") ("A2" "A2_0") ("A1" "A1_0") ("A0" "A0_0") ("B3" "B3_0") ("B2" "B2_0") ("B1" "B1_0") ("B0" "B0_0") ("S3" "SUM3") ("S2" "SUM2") ("S1" "SUM1") ("S0" "SUM0") ("COUT" "COUT") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO1_A3" "AND2" (("VA" "A3") ("VB" "EN1") ("VOUT" "A3_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A2" "AND2" (("VA" "A2") ("VB" "EN1") ("VOUT" "A2_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A1" "AND2" (("VA" "A1") ("VB" "EN1") ("VOUT" "A1_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A0" "AND2" (("VA" "A0") ("VB" "EN1") ("VOUT" "A0_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B3" "AND2" (("VA" "B3") ("VB" "EN1") ("VOUT" "B3_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B2" "AND2" (("VA" "B2") ("VB" "EN1") ("VOUT" "B2_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B1" "AND2" (("VA" "B1") ("VB" "EN1") ("VOUT" "B1_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B0" "AND2" (("VA" "B0") ("VB" "EN1") ("VOUT" "B0_1") ("VDD" "VDD") ("GND" "GND"))))
     (("U_SUB" "SUB4" (("A3" "A3_1") ("A2" "A2_1") ("A1" "A1_1") ("A0" "A0_1") ("B3" "B3_1") ("B2" "B2_1") ("B1" "B1_1") ("B0" "B0_1") ("D3" "D3") ("D2" "D2") ("D1" "D1") ("D0" "D0") ("BOUT" "BOUT") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO2_A3" "AND2" (("VA" "A3") ("VB" "EN2") ("VOUT" "A3_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A2" "AND2" (("VA" "A2") ("VB" "EN2") ("VOUT" "A2_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A1" "AND2" (("VA" "A1") ("VB" "EN2") ("VOUT" "A1_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A0" "AND2" (("VA" "A0") ("VB" "EN2") ("VOUT" "A0_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B3" "AND2" (("VA" "B3") ("VB" "EN2") ("VOUT" "B3_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B2" "AND2" (("VA" "B2") ("VB" "EN2") ("VOUT" "B2_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B1" "AND2" (("VA" "B1") ("VB" "EN2") ("VOUT" "B1_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B0" "AND2" (("VA" "B0") ("VB" "EN2") ("VOUT" "B0_2") ("VDD" "VDD") ("GND" "GND"))))
     (("U_MUL" "MUL4" (("A3" "A3_2") ("A2" "A2_2") ("A1" "A1_2") ("A0" "A0_2") ("B3" "B3_2") ("B2" "B2_2") ("B1" "B1_2") ("B0" "B0_2") ("P7" "P7") ("P6" "P6") ("P5" "P5") ("P4" "P4") ("P3" "P3") ("P2" "P2") ("P1" "P1") ("P0" "P0") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO3_A3" "AND2" (("VA" "A3") ("VB" "EN3") ("VOUT" "A3_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A2" "AND2" (("VA" "A2") ("VB" "EN3") ("VOUT" "A2_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A1" "AND2" (("VA" "A1") ("VB" "EN3") ("VOUT" "A1_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A0" "AND2" (("VA" "A0") ("VB" "EN3") ("VOUT" "A0_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B3" "AND2" (("VA" "B3") ("VB" "EN3") ("VOUT" "B3_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B2" "AND2" (("VA" "B2") ("VB" "EN3") ("VOUT" "B2_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B1" "AND2" (("VA" "B1") ("VB" "EN3") ("VOUT" "B1_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B0" "AND2" (("VA" "B0") ("VB" "EN3") ("VOUT" "B0_3") ("VDD" "VDD") ("GND" "GND"))))
     (("U_DIV" "DIV4" (("A3" "A3_3") ("A2" "A2_3") ("A1" "A1_3") ("A0" "A0_3") ("B3" "B3_3") ("B2" "B2_3") ("B1" "B1_3") ("B0" "B0_3") ("Q3" "Q3") ("Q2" "Q2") ("Q1" "Q1") ("Q0" "Q0") ("R3" "R3") ("R2" "R2") ("R1" "R1") ("R0" "R0") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO4_A3" "AND2" (("VA" "A3") ("VB" "EN4") ("VOUT" "A3_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_A2" "AND2" (("VA" "A2") ("VB" "EN4") ("VOUT" "A2_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_A1" "AND2" (("VA" "A1") ("VB" "EN4") ("VOUT" "A1_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_A0" "AND2" (("VA" "A0") ("VB" "EN4") ("VOUT" "A0_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_B3" "AND2" (("VA" "B3") ("VB" "EN4") ("VOUT" "B3_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_B2" "AND2" (("VA" "B2") ("VB" "EN4") ("VOUT" "B2_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_B1" "AND2" (("VA" "B1") ("VB" "EN4") ("VOUT" "B1_4") ("VDD" "VDD") ("GND" "GND")))
      ("ISO4_B0" "AND2" (("VA" "B0") ("VB" "EN4") ("VOUT" "B0_4") ("VDD" "VDD") ("GND" "GND"))))
     (("U_AND_G3" "AND2" (("VA" "A3_4") ("VB" "B3_4") ("VOUT" "LA3") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G2" "AND2" (("VA" "A2_4") ("VB" "B2_4") ("VOUT" "LA2") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G1" "AND2" (("VA" "A1_4") ("VB" "B1_4") ("VOUT" "LA1") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G0" "AND2" (("VA" "A0_4") ("VB" "B0_4") ("VOUT" "LA0") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO5_A3" "AND2" (("VA" "A3") ("VB" "EN5") ("VOUT" "A3_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_A2" "AND2" (("VA" "A2") ("VB" "EN5") ("VOUT" "A2_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_A1" "AND2" (("VA" "A1") ("VB" "EN5") ("VOUT" "A1_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_A0" "AND2" (("VA" "A0") ("VB" "EN5") ("VOUT" "A0_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_B3" "AND2" (("VA" "B3") ("VB" "EN5") ("VOUT" "B3_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_B2" "AND2" (("VA" "B2") ("VB" "EN5") ("VOUT" "B2_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_B1" "AND2" (("VA" "B1") ("VB" "EN5") ("VOUT" "B1_5") ("VDD" "VDD") ("GND" "GND")))
      ("ISO5_B0" "AND2" (("VA" "B0") ("VB" "EN5") ("VOUT" "B0_5") ("VDD" "VDD") ("GND" "GND"))))
     (("U_OR_G3" "OR2" (("VA" "A3_5") ("VB" "B3_5") ("VOUT" "LO3") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G2" "OR2" (("VA" "A2_5") ("VB" "B2_5") ("VOUT" "LO2") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G1" "OR2" (("VA" "A1_5") ("VB" "B1_5") ("VOUT" "LO1") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G0" "OR2" (("VA" "A0_5") ("VB" "B0_5") ("VOUT" "LO0") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO6_A3" "AND2" (("VA" "A3") ("VB" "EN6") ("VOUT" "A3_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_A2" "AND2" (("VA" "A2") ("VB" "EN6") ("VOUT" "A2_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_A1" "AND2" (("VA" "A1") ("VB" "EN6") ("VOUT" "A1_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_A0" "AND2" (("VA" "A0") ("VB" "EN6") ("VOUT" "A0_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_B3" "AND2" (("VA" "B3") ("VB" "EN6") ("VOUT" "B3_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_B2" "AND2" (("VA" "B2") ("VB" "EN6") ("VOUT" "B2_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_B1" "AND2" (("VA" "B1") ("VB" "EN6") ("VOUT" "B1_6") ("VDD" "VDD") ("GND" "GND")))
      ("ISO6_B0" "AND2" (("VA" "B0") ("VB" "EN6") ("VOUT" "B0_6") ("VDD" "VDD") ("GND" "GND"))))
     (("U_XOR_G3" "XOR2" (("VA" "A3_6") ("VB" "B3_6") ("VOUT" "LX3") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G2" "XOR2" (("VA" "A2_6") ("VB" "B2_6") ("VOUT" "LX2") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G1" "XOR2" (("VA" "A1_6") ("VB" "B1_6") ("VOUT" "LX1") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G0" "XOR2" (("VA" "A0_6") ("VB" "B0_6") ("VOUT" "LX0") ("VDD" "VDD") ("GND" "GND")))) )
   ( (("ISO7_A3" "AND2" (("VA" "A3") ("VB" "EN7") ("VOUT" "A3_7") ("VDD" "VDD") ("GND" "GND")))
      ("ISO7_A2" "AND2" (("VA" "A2") ("VB" "EN7") ("VOUT" "A2_7") ("VDD" "VDD") ("GND" "GND")))
      ("ISO7_A1" "AND2" (("VA" "A1") ("VB" "EN7") ("VOUT" "A1_7") ("VDD" "VDD") ("GND" "GND")))
      ("ISO7_A0" "AND2" (("VA" "A0") ("VB" "EN7") ("VOUT" "A0_7") ("VDD" "VDD") ("GND" "GND"))))
     (("U_NOT_G3" "NOT" (("IN" "A3_7") ("OUT" "LN3") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G2" "NOT" (("IN" "A2_7") ("OUT" "LN2") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G1" "NOT" (("IN" "A1_7") ("OUT" "LN1") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G0" "NOT" (("IN" "A0_7") ("OUT" "LN0") ("VDD" "VDD") ("GND" "GND")))) )
  )
  '(
   (1 (("DEC" "DEC" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("EN0" "EN0") ("EN1" "EN1") ("EN2" "EN2") ("EN3" "EN3") ("EN4" "EN4") ("EN5" "EN5") ("EN6" "EN6") ("EN7" "EN7") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y7" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P7") ("N3" "R3") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y7") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y6" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P6") ("N3" "R2") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y6") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y5" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P5") ("N3" "R1") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y5") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y4" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "COUT") ("N1" "BOUT") ("N2" "P4") ("N3" "R0") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y4") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y3" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM3") ("N1" "D3") ("N2" "P3") ("N3" "Q3") ("N4" "LA3") ("N5" "LO3") ("N6" "LX3") ("N7" "LN3") ("VOUT" "M3") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y2" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM2") ("N1" "D2") ("N2" "P2") ("N3" "Q2") ("N4" "LA2") ("N5" "LO2") ("N6" "LX2") ("N7" "LN2") ("VOUT" "M2") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y1" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM1") ("N1" "D1") ("N2" "P1") ("N3" "Q1") ("N4" "LA1") ("N5" "LO1") ("N6" "LX1") ("N7" "LN1") ("VOUT" "M1") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y0" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM0") ("N1" "D0") ("N2" "P0") ("N3" "Q0") ("N4" "LA0") ("N5" "LO0") ("N6" "LX0") ("N7" "LN0") ("VOUT" "M0") ("VDD" "VDD") ("GND" "GND")))))
   (5 (("INV_AND" "AND2" (("VA" "S3") ("VB" "S2") ("VOUT" "INV") ("VDD" "VDD") ("GND" "GND"))) ("INV_X3" "XOR2" (("VA" "M3") ("VB" "INV") ("VOUT" "Y3") ("VDD" "VDD") ("GND" "GND"))) ("INV_X2" "XOR2" (("VA" "M2") ("VB" "INV") ("VOUT" "Y2") ("VDD" "VDD") ("GND" "GND"))) ("INV_X1" "XOR2" (("VA" "M1") ("VB" "INV") ("VOUT" "Y1") ("VDD" "VDD") ("GND" "GND"))) ("INV_X0" "XOR2" (("VA" "M0") ("VB" "INV") ("VOUT" "Y0") ("VDD" "VDD") ("GND" "GND")))))
  ))

alu4Data_C = (list "ALU4_VER_C" "C"
  '("A3" "A2" "A1" "A0" "B3" "B2" "B1" "B0" "S3" "S2" "S1" "S0")
  '("Y7" "Y6" "Y5" "Y4" "Y3" "Y2" "Y1" "Y0")
  '(
   ( (("NEN0" "NOT" (("IN" "EN0") ("OUT" "ENB0") ("VDD" "VDD") ("GND" "GND")))
      ("PM0" "PMOS" (("G" "ENB0") ("S" "VDD") ("B" "VDD") ("D" "VVDD0")))
      ("ISO0_A3" "AND2" (("VA" "A3") ("VB" "EN0") ("VOUT" "A3_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A2" "AND2" (("VA" "A2") ("VB" "EN0") ("VOUT" "A2_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A1" "AND2" (("VA" "A1") ("VB" "EN0") ("VOUT" "A1_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_A0" "AND2" (("VA" "A0") ("VB" "EN0") ("VOUT" "A0_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B3" "AND2" (("VA" "B3") ("VB" "EN0") ("VOUT" "B3_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B2" "AND2" (("VA" "B2") ("VB" "EN0") ("VOUT" "B2_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B1" "AND2" (("VA" "B1") ("VB" "EN0") ("VOUT" "B1_0") ("VDD" "VDD") ("GND" "GND")))
      ("ISO0_B0" "AND2" (("VA" "B0") ("VB" "EN0") ("VOUT" "B0_0") ("VDD" "VDD") ("GND" "GND"))))
     (("U_ADD" "ADD4" (("A3" "A3_0") ("A2" "A2_0") ("A1" "A1_0") ("A0" "A0_0") ("B3" "B3_0") ("B2" "B2_0") ("B1" "B1_0") ("B0" "B0_0") ("S3" "SUM3") ("S2" "SUM2") ("S1" "SUM1") ("S0" "SUM0") ("COUT" "COUT") ("VDD" "VVDD0") ("GND" "GND")))) )
   ( (("NEN1" "NOT" (("IN" "EN1") ("OUT" "ENB1") ("VDD" "VDD") ("GND" "GND")))
      ("PM1" "PMOS" (("G" "ENB1") ("S" "VDD") ("B" "VDD") ("D" "VVDD1")))
      ("ISO1_A3" "AND2" (("VA" "A3") ("VB" "EN1") ("VOUT" "A3_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A2" "AND2" (("VA" "A2") ("VB" "EN1") ("VOUT" "A2_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A1" "AND2" (("VA" "A1") ("VB" "EN1") ("VOUT" "A1_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_A0" "AND2" (("VA" "A0") ("VB" "EN1") ("VOUT" "A0_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B3" "AND2" (("VA" "B3") ("VB" "EN1") ("VOUT" "B3_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B2" "AND2" (("VA" "B2") ("VB" "EN1") ("VOUT" "B2_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B1" "AND2" (("VA" "B1") ("VB" "EN1") ("VOUT" "B1_1") ("VDD" "VDD") ("GND" "GND")))
      ("ISO1_B0" "AND2" (("VA" "B0") ("VB" "EN1") ("VOUT" "B0_1") ("VDD" "VDD") ("GND" "GND"))))
     (("U_SUB" "SUB4" (("A3" "A3_1") ("A2" "A2_1") ("A1" "A1_1") ("A0" "A0_1") ("B3" "B3_1") ("B2" "B2_1") ("B1" "B1_1") ("B0" "B0_1") ("D3" "D3") ("D2" "D2") ("D1" "D1") ("D0" "D0") ("BOUT" "BOUT") ("VDD" "VVDD1") ("GND" "GND")))) )
   ( (("NEN2" "NOT" (("IN" "EN2") ("OUT" "ENB2") ("VDD" "VDD") ("GND" "GND")))
      ("PM2" "PMOS" (("G" "ENB2") ("S" "VDD") ("B" "VDD") ("D" "VVDD2")))
      ("ISO2_A3" "AND2" (("VA" "A3") ("VB" "EN2") ("VOUT" "A3_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A2" "AND2" (("VA" "A2") ("VB" "EN2") ("VOUT" "A2_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A1" "AND2" (("VA" "A1") ("VB" "EN2") ("VOUT" "A1_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_A0" "AND2" (("VA" "A0") ("VB" "EN2") ("VOUT" "A0_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B3" "AND2" (("VA" "B3") ("VB" "EN2") ("VOUT" "B3_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B2" "AND2" (("VA" "B2") ("VB" "EN2") ("VOUT" "B2_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B1" "AND2" (("VA" "B1") ("VB" "EN2") ("VOUT" "B1_2") ("VDD" "VDD") ("GND" "GND")))
      ("ISO2_B0" "AND2" (("VA" "B0") ("VB" "EN2") ("VOUT" "B0_2") ("VDD" "VDD") ("GND" "GND"))))
     (("U_MUL" "MUL4" (("A3" "A3_2") ("A2" "A2_2") ("A1" "A1_2") ("A0" "A0_2") ("B3" "B3_2") ("B2" "B2_2") ("B1" "B1_2") ("B0" "B0_2") ("P7" "P7") ("P6" "P6") ("P5" "P5") ("P4" "P4") ("P3" "P3") ("P2" "P2") ("P1" "P1") ("P0" "P0") ("VDD" "VVDD2") ("GND" "GND")))) )
   ( (("NEN3" "NOT" (("IN" "EN3") ("OUT" "ENB3") ("VDD" "VDD") ("GND" "GND")))
      ("PM3" "PMOS" (("G" "ENB3") ("S" "VDD") ("B" "VDD") ("D" "VVDD3")))
      ("ISO3_A3" "AND2" (("VA" "A3") ("VB" "EN3") ("VOUT" "A3_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A2" "AND2" (("VA" "A2") ("VB" "EN3") ("VOUT" "A2_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A1" "AND2" (("VA" "A1") ("VB" "EN3") ("VOUT" "A1_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_A0" "AND2" (("VA" "A0") ("VB" "EN3") ("VOUT" "A0_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B3" "AND2" (("VA" "B3") ("VB" "EN3") ("VOUT" "B3_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B2" "AND2" (("VA" "B2") ("VB" "EN3") ("VOUT" "B2_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B1" "AND2" (("VA" "B1") ("VB" "EN3") ("VOUT" "B1_3") ("VDD" "VDD") ("GND" "GND")))
      ("ISO3_B0" "AND2" (("VA" "B0") ("VB" "EN3") ("VOUT" "B0_3") ("VDD" "VDD") ("GND" "GND"))))
     (("U_DIV" "DIV4" (("A3" "A3_3") ("A2" "A2_3") ("A1" "A1_3") ("A0" "A0_3") ("B3" "B3_3") ("B2" "B2_3") ("B1" "B1_3") ("B0" "B0_3") ("Q3" "Q3") ("Q2" "Q2") ("Q1" "Q1") ("Q0" "Q0") ("R3" "R3") ("R2" "R2") ("R1" "R1") ("R0" "R0") ("VDD" "VVDD3") ("GND" "GND")))) )
   ( ()
     (("U_AND_G3" "AND2" (("VA" "A3") ("VB" "B3") ("VOUT" "LA3") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G2" "AND2" (("VA" "A2") ("VB" "B2") ("VOUT" "LA2") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G1" "AND2" (("VA" "A1") ("VB" "B1") ("VOUT" "LA1") ("VDD" "VDD") ("GND" "GND")))
      ("U_AND_G0" "AND2" (("VA" "A0") ("VB" "B0") ("VOUT" "LA0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_OR_G3" "OR2" (("VA" "A3") ("VB" "B3") ("VOUT" "LO3") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G2" "OR2" (("VA" "A2") ("VB" "B2") ("VOUT" "LO2") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G1" "OR2" (("VA" "A1") ("VB" "B1") ("VOUT" "LO1") ("VDD" "VDD") ("GND" "GND")))
      ("U_OR_G0" "OR2" (("VA" "A0") ("VB" "B0") ("VOUT" "LO0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_XOR_G3" "XOR2" (("VA" "A3") ("VB" "B3") ("VOUT" "LX3") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G2" "XOR2" (("VA" "A2") ("VB" "B2") ("VOUT" "LX2") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G1" "XOR2" (("VA" "A1") ("VB" "B1") ("VOUT" "LX1") ("VDD" "VDD") ("GND" "GND")))
      ("U_XOR_G0" "XOR2" (("VA" "A0") ("VB" "B0") ("VOUT" "LX0") ("VDD" "VDD") ("GND" "GND")))) )
   ( ()
     (("U_NOT_G3" "NOT" (("IN" "A3") ("OUT" "LN3") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G2" "NOT" (("IN" "A2") ("OUT" "LN2") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G1" "NOT" (("IN" "A1") ("OUT" "LN1") ("VDD" "VDD") ("GND" "GND")))
      ("U_NOT_G0" "NOT" (("IN" "A0") ("OUT" "LN0") ("VDD" "VDD") ("GND" "GND")))) )
  )
  '(
   (1 (("DEC" "DEC" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("EN0" "EN0") ("EN1" "EN1") ("EN2" "EN2") ("EN3" "EN3") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y7" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P7") ("N3" "R3") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y7") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y6" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P6") ("N3" "R2") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y6") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y5" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "GND") ("N1" "GND") ("N2" "P5") ("N3" "R1") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y5") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y4" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "COUT") ("N1" "BOUT") ("N2" "P4") ("N3" "R0") ("N4" "GND") ("N5" "GND") ("N6" "GND") ("N7" "GND") ("VOUT" "Y4") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y3" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM3") ("N1" "D3") ("N2" "P3") ("N3" "Q3") ("N4" "LA3") ("N5" "LO3") ("N6" "LX3") ("N7" "LN3") ("VOUT" "M3") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y2" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM2") ("N1" "D2") ("N2" "P2") ("N3" "Q2") ("N4" "LA2") ("N5" "LO2") ("N6" "LX2") ("N7" "LN2") ("VOUT" "M2") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y1" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM1") ("N1" "D1") ("N2" "P1") ("N3" "Q1") ("N4" "LA1") ("N5" "LO1") ("N6" "LX1") ("N7" "LN1") ("VOUT" "M1") ("VDD" "VDD") ("GND" "GND")))))
   (4 (("MUX_Y0" "MUX8" (("S2" "S2") ("S1" "S1") ("S0" "S0") ("N0" "SUM0") ("N1" "D0") ("N2" "P0") ("N3" "Q0") ("N4" "LA0") ("N5" "LO0") ("N6" "LX0") ("N7" "LN0") ("VOUT" "M0") ("VDD" "VDD") ("GND" "GND")))))
   (5 (("INV_AND" "AND2" (("VA" "S3") ("VB" "S2") ("VOUT" "INV") ("VDD" "VDD") ("GND" "GND"))) ("INV_X3" "XOR2" (("VA" "M3") ("VB" "INV") ("VOUT" "Y3") ("VDD" "VDD") ("GND" "GND"))) ("INV_X2" "XOR2" (("VA" "M2") ("VB" "INV") ("VOUT" "Y2") ("VDD" "VDD") ("GND" "GND"))) ("INV_X1" "XOR2" (("VA" "M1") ("VB" "INV") ("VOUT" "Y1") ("VDD" "VDD") ("GND" "GND"))) ("INV_X0" "XOR2" (("VA" "M0") ("VB" "INV") ("VOUT" "Y0") ("VDD" "VDD") ("GND" "GND")))))
  ))


;; =========================== PROGRAM ================================
alu4CurData = nil   ; design being built (set by alu4Make)
alu4Cache = nil     ; chosen cell name per block
procedure( alu4Get(alist key) cadr(assoc(key alist)) )

procedure( alu4PinName(key pin)
  let( (m r)
    m = alu4Get(alu4Pin key)
    r = when(m cadr(assoc(pin m)))
    if(r then r else pin)))

;; library of a block, and the first of its candidate names that has a symbol
procedure( alu4CellLib(key)
  let( (e) e = assoc(key alu4Cell)
    if(e && caddr(e) then caddr(e) else alu4Lib)))

;; pin names (on your symbol) that a block must have in the design being built
procedure( alu4Needed(key)
  let( (r pn)
    r = nil
    foreach(i alu4AllInsts(alu4CurData)
      when(cadr(i) == key
        foreach(p caddr(i)
          pn = alu4PinName(key car(p))
          unless(pn == "-" || member(pn r) r = cons(pn r)))))
    r))

;; t if cell 'name' in 'lib' has a symbol with all pins in 'need'
procedure( alu4Fits(lib name need)
  let( (m ok names)
    m = when(ddGetObj(lib name "symbol") dbOpenCellViewByType(lib name "symbol" nil "r"))
    when(m
      names = m~>terminals~>name
      ok = t
      foreach(n need unless(member(n names) ok = nil))
      ok)))

;; choose the cell for a block:
;;  1. a name from alu4Cell whose symbol has all the needed pins
;;  2. otherwise ANY cell in the library with all the needed pins (not *_TB)
;;  3. otherwise the first listed name that exists (the check then reports its pins)
procedure( alu4CellName(key)
  let( (e names lib found need)
    unless(alu4Cache alu4Cache = makeTable("alu4" nil))
    found = alu4Cache[key]
    unless(found
      e = assoc(key alu4Cell)
      names = when(e if(stringp(cadr(e)) then list(cadr(e)) else cadr(e)))
      lib = alu4CellLib(key)
      need = when(alu4CurData alu4Needed(key))
      foreach(n names when(!found && alu4Fits(lib n need) found = n))
      when(!found && need && e && !caddr(e)
        foreach(c ddGetObj(lib)~>cells
          when(!found && !rexMatchp("_TB" c~>name) && !rexMatchp("TEST" c~>name)
               && alu4Fits(lib c~>name need)
            found = c~>name)))
      foreach(n names when(!found && ddGetObj(lib n "symbol") found = n))
      when(found alu4Cache[key] = found))
    found))

procedure( alu4Master(key)
  let( (n) n = alu4CellName(key)
    when(n dbOpenCellViewByType(alu4CellLib(key) n "symbol" nil "r"))))

;; find the library that holds the ALU blocks (used when alu4Lib is "")
procedure( alu4FindLib()
  let( (found)
    found = nil
    foreach(lib ddGetLibList()
      when(!found && ddGetObj(lib~>name "8x1MUX") && ddGetObj(lib~>name "4BITADDER")
        found = lib~>name))
    found))

procedure( alu4AllInsts(d)
  let( (r)
    r = nil
    foreach(row nth(4 d) r = append(r append(car(row) cadr(row))))
    foreach(o nth(5 d) r = append(r cadr(o)))
    r))

procedure( alu4Check(d)
  let( (ok seen m names key pn)
    ok = t  seen = nil
    foreach(i alu4AllInsts(d)
      key = cadr(i)
      m = alu4Master(key)
      if(!m then
        unless(member(key seen)
          printf("  MISSING CELL : none of %L has a symbol view in library %s  (key %s)\n"
                 alu4Get(alu4Cell key) alu4CellLib(key) key))
        ok = nil
      else
        names = m~>terminals~>name
        foreach(p caddr(i)
          pn = alu4PinName(key car(p))
          unless(pn == "-" || member(pn names) || member(list(key pn) seen)
            printf("  MISSING PIN  : %s on cell %s   (its pins are: %L)\n" pn alu4CellName(key) names)
            seen = cons(list(key pn) seen)
            ok = nil)))
      seen = cons(key seen))
    unless(ok
      printf("  Cells found in library %s:\n  %L\n" alu4Lib ddGetObj(alu4Lib)~>cells~>name))
    ok))

;; size of a symbol: list(width height)
procedure( alu4Size(m)
  let( (bb) bb = m~>bBox
    list(xCoord(cadr(bb)) - xCoord(car(bb)) yCoord(cadr(bb)) - yCoord(car(bb)))))

procedure( alu4Snap(v) round(v / 0.0625) * 0.0625 )

;; centre of a terminal's pin shape, in schematic coordinates
procedure( alu4PinXY(term xf)
  let( (fb)
    fb = car(term~>pins)~>fig~>bBox
    dbTransformPoint(list((xCoord(car(fb)) + xCoord(cadr(fb))) / 2.0
                          (yCoord(car(fb)) + yCoord(cadr(fb))) / 2.0) xf)))

;; a short wire from (px py) to (ex ey), with a net-name label at its far end
procedure( alu4Stub(cv px py ex ey net)
  let( (w)
    w = car(schCreateWire(cv "draw" "full" list(list(px py) list(ex ey)) 0.0625 0.0625 0.0))
    schCreateWireLabel(cv w list(ex ey) net "lowerCenter" "R0" "stick" 0.0625 nil)))

;; place one instance with its lower-left corner at (x y); stub + label on every pin
procedure( alu4Place(cv i x y)
  let( (key m inst bb ll ur term pt px py dl dr dt db pn net)
    key = cadr(i)  m = alu4Master(key)
    bb = m~>bBox
    inst = schCreateInst(cv m car(i)
             list(alu4Snap(x - xCoord(car(bb))) alu4Snap(y - yCoord(car(bb)))) "R0")
    ll = car(inst~>bBox)  ur = cadr(inst~>bBox)
    foreach(p caddr(i)
      pn = alu4PinName(key car(p))  net = cadr(p)
      unless(pn == "-"          ; "-" in alu4Pin = this symbol has no such pin, skip it
        term = car(setof(tt m~>terminals tt~>name == pn))
        pt = alu4PinXY(term inst~>transform)
        px = xCoord(pt)  py = yCoord(pt)
        dl = px - xCoord(ll)  dr = xCoord(ur) - px  dt = yCoord(ur) - py  db = py - yCoord(ll)
        cond(
          (dl <= dr && dl <= dt && dl <= db  alu4Stub(cv px py px - 0.25 py net))
          (dr <= dt && dr <= db              alu4Stub(cv px py px + 0.25 py net))
          (dt <= db                          alu4Stub(cv px py px py + 0.25 net))
          (t                                 alu4Stub(cv px py px py - 0.25 net)))))
    inst))

;; a schematic pin (from library "basic") with a stub + label of the same name
procedure( alu4MakePin(cv name dir x y)
  let( (pm pinst pt px py)
    pm = dbOpenCellViewByType("basic" cond((dir == "input" "ipin") (dir == "output" "opin") (t "iopin")) "symbol" nil "r")
    pinst = schCreatePin(cv pm name dir nil list(alu4Snap(x) alu4Snap(y)) "R0")
    pt = alu4PinXY(car(pm~>terminals) pinst~>transform)
    px = xCoord(pt)  py = yCoord(pt)
    if(dir == "output"
      then alu4Stub(cv px py px - 0.375 py name)
      else alu4Stub(cv px py px + 0.375 py name))
    pinst))

procedure( alu4Stack(cv lst x y gap)   ; place a vertical stack, top at y; returns new y
  let( (sz)
    foreach(i lst
      sz = alu4Size(alu4Master(cadr(i)))
      alu4Place(cv i x y - cadr(sz))
      y = y - cadr(sz) - gap)
    y))

procedure( alu4StackH(lst gap)       ; height of a stack
  let( (h) h = 0
    foreach(i lst h = h + cadr(alu4Size(alu4Master(cadr(i)))) + gap)
    h))

procedure( alu4MaxW(lst)
  let( (w) w = 0
    foreach(i lst w = max(w car(alu4Size(alu4Master(cadr(i))))))
    w))

procedure( alu4Make(ver)
  prog( (d cell cv gap colGap x0 x1 x2 x3 x4 x5 x6 y rowH hL hU leftW unitW decW muxW invW
         decList muxList invList errs)
    d = cond((ver == "N" alu4Data_N) (ver == "B" alu4Data_B) (ver == "A" alu4Data_A) (ver == "C" alu4Data_C))
    unless(d printf("alu4Make: version must be \"N\", \"B\", \"A\" or \"C\"\n") return(nil))
    cell = car(d)
    alu4CurData = d
    alu4Cache = makeTable("alu4" nil)
    unless(alu4Lib != "" && ddGetObj(alu4Lib)
      when(alu4Lib != "" printf("  Library %s not found, searching...\n" alu4Lib))
      alu4Lib = alu4FindLib())
    unless(alu4Lib
      alu4Lib = ""
      printf("  No library with cells 8x1MUX and 4BITADDER was found.\n  Your libraries: %L\n  Set alu4Lib = \"yourLibName\" in the CIW, then alu4Make(\"%s\")\n" ddGetLibList()~>name ver)
      return(nil))
    printf("\n=== Building %s (version %s) in library %s ===\n" cell ver alu4Lib)
    printf("  Cells used: %L\n" mapcar(lambda((e) list(car(e) alu4CellName(car(e)))) alu4Cell))
    unless(alu4Check(d) printf("  Nothing was built. Fix the names above in CONFIG, then load the file again.\n") return(nil))
    when(ddGetObj(alu4Lib cell "schematic") && !alu4Overwrite
      printf("  Cell %s already has a schematic. Delete or rename it, or set alu4Overwrite = t.\n" cell)
      return(nil))
    cv = dbOpenCellViewByType(alu4Lib cell "schematic" "schematic" "w")
    unless(cv printf("  Could not open %s/%s/schematic for writing (library write-protected?).\n" alu4Lib cell) return(nil))
    gap = 1.0  colGap = 2.0      ; gap > two stubs (0.25 + 0.25), so stubs of neighbours never touch
    decList = nil  muxList = nil  invList = nil
    foreach(o nth(5 d)
      cond((car(o) == 1 decList = append(decList cadr(o)))
           (car(o) == 4 muxList = append(muxList cadr(o)))
           (car(o) == 5 invList = append(invList cadr(o)))))
    leftW = 0  unitW = 0
    foreach(row nth(4 d) leftW = max(leftW alu4MaxW(car(row)))  unitW = max(unitW alu4MaxW(cadr(row))))
    decW = alu4MaxW(decList)  muxW = alu4MaxW(muxList)  invW = alu4MaxW(invList)
    x0 = 0.0                      ; input pins
    x1 = x0 + 2.0                 ; decoder
    x2 = x1 + decW + colGap       ; isolation gates (and version C sleep switches)
    x3 = x2 + leftW + colGap      ; units and logic gates
    x4 = x3 + unitW + colGap      ; output muxes
    x5 = x4 + muxW + colGap       ; invert stage
    x6 = x5 + invW + colGap + 0.5 ; output pins
    ;; cell pins
    y = 0.0
    foreach(n nth(2 d) alu4MakePin(cv n "input" x0 y) y = y - 0.5)
    alu4MakePin(cv "VDD" "inputOutput" x0 y - 0.5)
    alu4MakePin(cv "GND" "inputOutput" x0 y - 1.0)
    y = 0.0
    foreach(n nth(3 d) alu4MakePin(cv n "output" x6 y) y = y - 0.5)
    ;; decoder, muxes, invert stage: independent columns
    alu4Stack(cv decList x1 0.0 gap)
    alu4Stack(cv muxList x4 0.0 gap)
    alu4Stack(cv invList x5 0.0 gap)
    ;; one row per unit: isolation stack on the left, unit (or its 4 gates) on the right
    y = 0.0
    foreach(row nth(4 d)
      hL = alu4StackH(car(row) gap)  hU = alu4StackH(cadr(row) gap)
      rowH = max(hL hU)
      alu4Stack(cv car(row) x2 y gap)
      alu4Stack(cv cadr(row) x3 y - (rowH - hU) / 2.0 gap)
      y = y - rowH - 1.5)
    errs = schCheck(cv)
    dbSave(cv)
    printf("  Placed %d instances. Check and Save (errors warnings): %L\n" length(alu4AllInsts(d)) errs)
    dbClose(cv)
    errset(schViewToView(alu4Lib cell alu4Lib cell "schematic" "symbol" "schSchemToPinList" "schPinListToSymbol") t)
    printf("  Done. Open %s / %s / schematic.\n" alu4Lib cell)
    printf("  If no symbol appeared: open the schematic, Create > Cellview > From Cellview.\n")
    return(t)))

;; build version A when the file is loaded
alu4Make("A")
