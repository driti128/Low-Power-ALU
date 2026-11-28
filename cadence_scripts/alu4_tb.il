;; =====================================================================
;;  alu4_tb.il  --  builds the testbench for the 4-bit ALU in Virtuoso
;;
;;  In the CIW:   load("alu4_tb.il")
;;    -> builds ALU4_VER3_TB (version A) next to ALU4_VER3.
;;  Other versions (their ALU cell must exist first):
;;    alu4MakeTB("N")  alu4MakeTB("B")  alu4MakeTB("C")
;;
;;  What it places:
;;    - the ALU symbol
;;    - vdc VDD = 1 V
;;    - 12 vdc input sources A3..A0 B3..B0 S3..S0 with DC voltage set to
;;      the variables a3..a0 b3..b0 s3..s0 (change them in ADE > Variables)
;;    - 10 fF load cap on each output Y7..Y0
;;    - ground (gnd!) for all sources, caps and the ALU's GND pin
;;  All connections are made with wire labels (same name = connected).
;; =====================================================================

alu4tbOverwrite = nil     ; set to t to rebuild an existing testbench

;; (no backslash characters anywhere in this file: messages use printf + newline)

procedure( alu4tbSnap(v) round(v / 0.0625) * 0.0625 )

procedure( alu4tbH(m) yCoord(cadr(m~>bBox)) - yCoord(car(m~>bBox)) )
procedure( alu4tbW(m) xCoord(cadr(m~>bBox)) - xCoord(car(m~>bBox)) )

;; centre of a terminal's pin shape, in schematic coordinates
procedure( alu4tbPinXY(term xf)
  let( (fb)
    fb = car(term~>pins)~>fig~>bBox
    dbTransformPoint(list((xCoord(car(fb)) + xCoord(cadr(fb))) / 2.0
                          (yCoord(car(fb)) + yCoord(cadr(fb))) / 2.0) xf)))

;; place symbol m with its lower-left corner at (x y).
;; Every pin gets a short wire + label. nets = list of (pinName netName);
;; a pin not in the list is labelled with its own name.
procedure( alu4tbPlace(cv m name x y nets)
  let( (bb inst ll ur pt px py dl dr dt db net w ex ey)
    bb = m~>bBox
    inst = schCreateInst(cv m name
             list(alu4tbSnap(x - xCoord(car(bb))) alu4tbSnap(y - yCoord(car(bb)))) "R0")
    ll = car(inst~>bBox)  ur = cadr(inst~>bBox)
    foreach(term m~>terminals
      net = cadr(assoc(term~>name nets))
      unless(net net = term~>name)
      pt = alu4tbPinXY(term inst~>transform)
      px = xCoord(pt)  py = yCoord(pt)
      dl = px - xCoord(ll)  dr = xCoord(ur) - px  dt = yCoord(ur) - py  db = py - yCoord(ll)
      ex = cond(
        (dl <= dr && dl <= dt && dl <= db  list(px - 0.25 py))
        (dr <= dt && dr <= db              list(px + 0.25 py))
        (dt <= db                          list(px py + 0.25))
        (t                                 list(px py - 0.25)))
      ey = cadr(ex)  ex = car(ex)
      w = car(schCreateWire(cv "draw" "full" list(list(px py) list(ex ey)) 0.0625 0.0625 0.0))
      schCreateWireLabel(cv w list(ex ey) net "lowerCenter" "R0" "stick" 0.0625 nil))
    inst))

procedure( alu4MakeTB(ver)
  prog( (dut tb lib cv m vm cm gm y x inst ins outs names missing errs)
    dut = cond((ver == "N" "ALU4_VER1") (ver == "B" "ALU4_VER2")
               (ver == "A" "ALU4_VER3") (ver == "C" "ALU4_VER_C"))
    unless(dut printf("alu4MakeTB: version must be N, B, A or C") newline() return(nil))
    tb = strcat(dut "_TB")
    printf("  === Building testbench %s ===" tb) newline()
    ;; find the library that holds the ALU symbol
    lib = nil
    foreach(l ddGetLibList() when(!lib && ddGetObj(l~>name dut "symbol") lib = l~>name))
    unless(lib
      printf("  No library has a symbol for %s. Build the ALU first, then load this file again." dut) newline()
      return(nil))
    when(ddGetObj(lib tb "schematic") && !alu4tbOverwrite
      printf("  %s / %s already exists. Delete it, or type alu4tbOverwrite = t and run again." lib tb) newline()
      return(nil))
    m  = dbOpenCellViewByType(lib dut "symbol" nil "r")
    vm = dbOpenCellViewByType("analogLib" "vdc" "symbol" nil "r")
    cm = dbOpenCellViewByType("analogLib" "cap" "symbol" nil "r")
    gm = dbOpenCellViewByType("analogLib" "gnd" "symbol" nil "r")
    unless(vm && cm && gm printf("  analogLib vdc / cap / gnd not found.") newline() return(nil))
    ins  = '("A3" "A2" "A1" "A0" "B3" "B2" "B1" "B0" "S3" "S2" "S1" "S0")
    outs = '("Y7" "Y6" "Y5" "Y4" "Y3" "Y2" "Y1" "Y0")
    names = m~>terminals~>name
    missing = setof(n append(append(ins outs) '("VDD" "GND")) !member(n names))
    when(missing
      printf("  The %s symbol has no pin(s): %L   Its pins are: %L" dut missing names) newline()
      return(nil))
    cv = dbOpenCellViewByType(lib tb "schematic" "schematic" "w")
    unless(cv printf("  Could not create %s / %s." lib tb) newline() return(nil))

    ;; the ALU (its GND pin goes to ground gnd!)
    alu4tbPlace(cv m "I_ALU" 0.0 0.0 list(list("GND" "gnd!")))

    ;; sources in a column on the left
    x = -6.0 - alu4tbW(vm)
    y = alu4tbH(m) + 1.0
    alu4tbPlace(cv gm "I_GND" x - 3.0 y + 1.0 nil)          ; ground symbol on net gnd!
    y = y - alu4tbH(vm)
    inst = alu4tbPlace(cv vm "V_VDD" x y list(list("PLUS" "VDD") list("MINUS" "gnd!")))
    dbReplaceProp(inst "vdc" "string" "1")
    foreach(n ins
      y = y - alu4tbH(vm) - 1.0
      inst = alu4tbPlace(cv vm strcat("V_" n) x y list(list("PLUS" n) list("MINUS" "gnd!")))
      dbReplaceProp(inst "vdc" "string" lowerCase(n)))

    ;; 10 fF loads in a column on the right
    x = alu4tbW(m) + 5.0
    y = alu4tbH(m) + 1.0
    foreach(n outs
      y = y - alu4tbH(cm) - 1.0
      inst = alu4tbPlace(cv cm strcat("C_" n) x y list(list("PLUS" n) list("MINUS" "gnd!")))
      dbReplaceProp(inst "c" "string" "10f"))

    errs = schCheck(cv)
    dbSave(cv)
    dbClose(cv)
    printf("  Placed ALU + 13 vdc + 8 caps. Check and Save (errors warnings): %L" errs) newline()
    printf("  Done. Open %s / %s / schematic, then Launch > ADE L." lib tb) newline()
    printf("  In ADE: Variables > Copy From Cellview, set a3..a0 b3..b0 s3..s0 to 0 or 1,") newline()
    printf("  Analyses > tran stop 50n, Outputs > Select On Schematic Y7..Y0, Run.") newline()
    return(t)))

;; build the version A testbench when the file is loaded
alu4MakeTB("A")
