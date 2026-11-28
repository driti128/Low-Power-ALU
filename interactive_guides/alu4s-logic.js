// ===== 4-bit ALU from two 2-bit slices: netlists + simulator (DOM-free; node-testable) =====
var ALU4 = (function () {
  var n = function (x) { return x ? 0 : 1; };
  var PRIMS = {
    AND2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA & i.VB }; } },
    OR2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA | i.VB }; } },
    XOR2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA ^ i.VB }; } },
    NOT: { inp: ["IN"], out: ["OUT"], f: function (i) { return { OUT: n(i.IN) }; } },
    FULL_ADDER: { inp: ["A", "B", "Cin"], out: ["S", "Cout"], f: function (i) { var s = i.A + i.B + i.Cin; return { S: s & 1, Cout: s >> 1 }; } },
    FULL_SUBTRACTOR: { inp: ["A", "B", "Bin"], out: ["D", "Bout"], f: function (i) {
      return { D: i.A ^ i.B ^ i.Bin, Bout: (n(i.A) & i.Bin) | (i.B & n(i.A ^ i.Bin)) }; } },
    MULTIPLIER: { inp: ["A1", "A0", "B1", "B0"], out: ["P3", "P2", "P1", "P0"], f: function (i) {
      var x = i.A1 & i.B0, z = i.A0 & i.B1, c = x & z, q = i.A1 & i.B1; return { P0: i.A0 & i.B0, P1: x ^ z, P2: q ^ c, P3: q & c }; } },
    DIVIDER: { inp: ["A1", "A0", "B1", "B0"], out: ["R1", "R0", "Q1", "Q0"], f: function (i) {
      return { Q1: i.A1 & n(i.B1), Q0: (i.A0 & n(i.B1)) | (i.A1 & n(i.B0)) | (i.A1 & i.A0),
        R1: (i.A1 & n(i.A0)) & (i.B1 & i.B0), R0: (i.A0 & n(i.B0)) | ((n(i.A1) & i.A0) & i.B1) }; } },
    "8x1MUX": { inp: ["N0", "N1", "N2", "N3", "N4", "N5", "N6", "N7", "S2", "S1", "S0"], out: ["VOUT"], f: function (i) {
      return { VOUT: i["N" + (i.S2 * 4 + i.S1 * 2 + i.S0)] }; } },
    DECODER: { inp: ["S2", "S1", "S0"], out: ["EN0", "EN1", "EN2", "EN3", "EN4", "EN5", "EN6", "EN7"], f: function (i) {
      var k = i.S2 * 4 + i.S1 * 2 + i.S0, o = {}; for (var j = 0; j < 8; j++) o["EN" + j] = j === k ? 1 : 0; return o; } },
    pmos1v: { inp: ["G", "S", "B"], out: ["D"], nosim: true }
  };
  var CELLS = {};
  function inst(nm, t, p) { return { n: nm, t: t, p: p }; }
  // 2-bit adder / subtractor: originals (carry-in tied to GND) and the new copies with a carry-in pin
  function adder2(cin) { return { inp: ["A1", "A0", "B1", "B0"].concat(cin ? ["CIN"] : []), out: ["S1", "S0", "COUT"], inst: [
    inst("FA0", "FULL_ADDER", { A: "A0", B: "B0", Cin: cin ? "CIN" : "GND", S: "S0", Cout: "c1" }),
    inst("FA1", "FULL_ADDER", { A: "A1", B: "B1", Cin: "c1", S: "S1", Cout: "COUT" })] }; }
  function sub2(bin) { return { inp: ["A1", "A0", "B1", "B0"].concat(bin ? ["BIN"] : []), out: ["D1", "D0", "BOUT"], inst: [
    inst("FS0", "FULL_SUBTRACTOR", { A: "A0", B: "B0", Bin: bin ? "BIN" : "GND", D: "D0", Bout: "b1" }),
    inst("FS1", "FULL_SUBTRACTOR", { A: "A1", B: "B1", Bin: "b1", D: "D1", Bout: "BOUT" })] }; }
  CELLS["2BIT_ADDER"] = adder2(false); CELLS.ADDER2_CIN = adder2(true);
  CELLS["2BIT_SUBTRACTOR"] = sub2(false); CELLS.SUB2_BIN = sub2(true);

  // 2-bit ALU in all versions; slice=true adds the CIN pin
  function makeALU2(ver, slice) {
    var I = [], iso = ver !== "N", lIso = ver === "A";
    if (iso) I.push(inst("DEC", "DECODER", { S2: "S2", S1: "S1", S0: "S0", EN0: "EN0", EN1: "EN1", EN2: "EN2", EN3: "EN3",
      EN4: lIso ? "EN4" : "(open)", EN5: lIso ? "EN5" : "(open)", EN6: lIso ? "EN6" : "(open)", EN7: lIso ? "EN7" : "(open)" }));
    function g(k, withB) { (["A1", "A0"].concat(withB ? ["B1", "B0"] : [])).forEach(function (s) {
      I.push(inst("ISO" + k + "_" + s, "AND2", { VA: s, VB: "EN" + k, VOUT: s + "_" + k })); }); }
    if (iso) for (var k = 0; k < 4; k++) g(k, true);
    if (lIso) { g(4, true); g(5, true); g(6, true); g(7, false); }
    if (slice && iso) {
      I.push(inst("ISO_CIN0", "AND2", { VA: "CIN", VB: "EN0", VOUT: "CIN_0" }));
      I.push(inst("ISO_CIN1", "AND2", { VA: "CIN", VB: "EN1", VOUT: "CIN_1" }));
    }
    if (ver === "C") for (var q = 0; q < 4; q++) {
      I.push(inst("NEN" + q, "NOT", { IN: "EN" + q, OUT: "ENb" + q }));
      I.push(inst("PM" + q, "pmos1v", { G: "ENb" + q, S: "VDD", B: "VDD", D: "VVDD" + q }));
    }
    function ins(k) { var p = {}, sf = iso ? "_" + k : ""; ["A1", "A0", "B1", "B0"].forEach(function (s) { p[s] = s + sf; }); return p; }
    var pa = ins(0); pa.S1 = "SUM1"; pa.S0 = "SUM0"; pa.COUT = "COUT"; if (slice) pa.CIN = iso ? "CIN_0" : "CIN";
    var ps = ins(1); ps.D1 = "D1"; ps.D0 = "D0"; ps.BOUT = "BOUT"; if (slice) ps.BIN = iso ? "CIN_1" : "CIN";
    var pm = ins(2); pm.P3 = "P3"; pm.P2 = "P2"; pm.P1 = "P1"; pm.P0 = "P0";
    var pd = ins(3); pd.R1 = "R1"; pd.R0 = "R0"; pd.Q1 = "Q1"; pd.Q0 = "Q0";
    var U = [inst("U_ADD", slice ? "ADDER2_CIN" : "2BIT_ADDER", pa), inst("U_SUB", slice ? "SUB2_BIN" : "2BIT_SUBTRACTOR", ps),
      inst("U_MUL", "MULTIPLIER", pm), inst("U_DIV", "DIVIDER", pd)];
    U.forEach(function (u, k2) { if (ver === "C") u.vdd = "VVDD" + k2; I.push(u); });
    for (var b = 1; b >= 0; b--) {
      I.push(inst("G_AND" + b, "AND2", { VA: "A" + b + (lIso ? "_4" : ""), VB: "B" + b + (lIso ? "_4" : ""), VOUT: "LA" + b }));
      I.push(inst("G_OR" + b, "OR2", { VA: "A" + b + (lIso ? "_5" : ""), VB: "B" + b + (lIso ? "_5" : ""), VOUT: "LO" + b }));
      I.push(inst("G_XOR" + b, "XOR2", { VA: "A" + b + (lIso ? "_6" : ""), VB: "B" + b + (lIso ? "_6" : ""), VOUT: "LX" + b }));
      I.push(inst("G_NOT" + b, "NOT", { IN: "A" + b + (lIso ? "_7" : ""), OUT: "LN" + b }));
    }
    I.push(inst("G_INV", "AND2", { VA: "S3", VB: "S2", VOUT: "INV" }));
    var M = { Y3: ["GND", "GND", "P3", "R1", "GND", "GND", "GND", "GND"], Y2: ["COUT", "BOUT", "P2", "R0", "GND", "GND", "GND", "GND"],
      Y1: ["SUM1", "D1", "P1", "Q1", "LA1", "LO1", "LX1", "LN1"], Y0: ["SUM0", "D0", "P0", "Q0", "LA0", "LO0", "LX0", "LN0"] };
    ["Y3", "Y2", "Y1", "Y0"].forEach(function (y) { var p = { S2: "S2", S1: "S1", S0: "S0" };
      for (var j = 0; j < 8; j++) p["N" + j] = M[y][j]; p.VOUT = (y === "Y3" || y === "Y2") ? y : "M" + y[1]; I.push(inst("M_" + y, "8x1MUX", p)); });
    I.push(inst("X_Y1", "XOR2", { VA: "M1", VB: "INV", VOUT: "Y1" }));
    I.push(inst("X_Y0", "XOR2", { VA: "M0", VB: "INV", VOUT: "Y0" }));
    return { inp: ["A1", "A0", "B1", "B0", "S3", "S2", "S1", "S0"].concat(slice ? ["CIN"] : []), out: ["Y3", "Y2", "Y1", "Y0"], inst: I };
  }
  CELLS.ALU_VER1 = makeALU2("N", false); CELLS.ALU_VER2 = makeALU2("B", false); CELLS.ALU_VER3 = makeALU2("A", false); CELLS.ALU_VER_C = makeALU2("C", false);
  CELLS.ALU2_SLICE = makeALU2("N", true); CELLS.ALU2_SLICE_B = makeALU2("B", true); CELLS.ALU2_SLICE_A = makeALU2("A", true); CELLS.ALU2_SLICE_C = makeALU2("C", true);

  function top(slice) {
    var S = { S3: "S3", S2: "S2", S1: "S1", S0: "S0" };
    function m(o) { for (var k in S) o[k] = S[k]; return o; }
    return { inp: ["A3", "A2", "A1", "A0", "B3", "B2", "B1", "B0", "S3", "S2", "S1", "S0"], out: ["Y4", "Y3", "Y2", "Y1", "Y0"], inst: [
      inst("I0", slice, m({ A1: "A1", A0: "A0", B1: "B1", B0: "B0", CIN: "GND", Y3: "(open)", Y2: "C2", Y1: "Y1", Y0: "Y0" })),
      inst("I1", slice, m({ A1: "A3", A0: "A2", B1: "B3", B0: "B2", CIN: "C2", Y3: "(open)", Y2: "Y4", Y1: "Y3", Y0: "Y2" }))] };
  }
  CELLS.ALU4S_VER1 = top("ALU2_SLICE"); CELLS.ALU4S_VER2 = top("ALU2_SLICE_B"); CELLS.ALU4S_VER3 = top("ALU2_SLICE_A"); CELLS.ALU4S_VER_C = top("ALU2_SLICE_C");

  function pinsOf(t) { return PRIMS[t] ? PRIMS[t] : { inp: CELLS[t].inp, out: CELLS[t].out }; }
  function sim(cell, inputs) {
    var c = CELLS[cell], net = { GND: 0, VDD: 1 };
    c.inp.forEach(function (p) { net[p] = inputs[p] | 0; });
    c.inst.forEach(function (x) {
      var pr = PRIMS[x.t]; if (pr && pr.nosim) return;
      var pins = pinsOf(x.t), iv = {};
      pins.inp.forEach(function (p) { var v = net[x.p[p]]; if (v === undefined) throw new Error(cell + "." + x.n + "." + p + " undefined net " + x.p[p]); iv[p] = v; });
      var ov = pr ? pr.f(iv) : sim(x.t, iv);
      pins.out.forEach(function (p) { var nn = x.p[p]; if (nn && nn !== "(open)") net[nn] = ov[p]; });
    });
    var o = {}; c.out.forEach(function (p) { o[p] = net[p]; }); return o;
  }
  function ab(A, B) { var o = {}; for (var k = 0; k < 4; k++) { o["A" + k] = (A >> k) & 1; o["B" + k] = (B >> k) & 1; } return o; }
  function fromBits(o, prefix, w) { var v = 0; for (var k = 0; k < w; k++) v |= (o[prefix + k] << k); return v; }
  function aluRun(cell, A, B, op, cin) {
    var c = CELLS[cell], i = ab(A, B); i.S3 = op >> 3 & 1; i.S2 = op >> 2 & 1; i.S1 = op >> 1 & 1; i.S0 = op & 1; i.CIN = cin | 0;
    return fromBits(sim(cell, i), "Y", c.out.length);
  }
  return { PRIMS: PRIMS, CELLS: CELLS, sim: sim, ab: ab, fromBits: fromBits, aluRun: aluRun };
})();
if (typeof module !== "undefined") module.exports = ALU4;
