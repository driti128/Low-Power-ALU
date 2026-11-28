// ===== 4-bit ALU (complete guide): netlists + simulator. Also loaded by node for testing. =====
var ALU4 = (function () {
  var PRIMS = {
    AND2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA & i.VB }; } },
    OR2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA | i.VB }; } },
    XOR2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA ^ i.VB }; } },
    NOT: { inp: ["IN"], out: ["OUT"], f: function (i) { return { OUT: i.IN ? 0 : 1 }; } },
    FULL_ADDER: { inp: ["A", "B", "Cin"], out: ["S", "Cout"], f: function (i) { var s = i.A + i.B + i.Cin; return { S: s & 1, Cout: s >> 1 }; } },
    FULL_SUBTRACTOR: { inp: ["A", "B", "Bin"], out: ["D", "Bout"], f: function (i) {
      var d = i.A ^ i.B ^ i.Bin; var bo = ((i.A ? 0 : 1) & i.Bin) | (i.B & ((i.A ^ i.Bin) ? 0 : 1)); return { D: d, Bout: bo }; } },
    MULTIPLIER: { inp: ["A1", "A0", "B1", "B0"], out: ["P3", "P2", "P1", "P0"], f: function (i) {
      var p = (i.A1 * 2 + i.A0) * (i.B1 * 2 + i.B0); return { P3: p >> 3 & 1, P2: p >> 2 & 1, P1: p >> 1 & 1, P0: p & 1 }; } },
    "2x1MUX": { inp: ["N0", "N1", "S"], out: ["VOUT"], f: function (i) { return { VOUT: i.S ? i.N1 : i.N0 }; } },
    "8x1MUX": { inp: ["N0", "N1", "N2", "N3", "N4", "N5", "N6", "N7", "S2", "S1", "S0"], out: ["VOUT"], f: function (i) {
      return { VOUT: i["N" + (i.S2 * 4 + i.S1 * 2 + i.S0)] }; } },
    DECODER: { inp: ["S2", "S1", "S0"], out: ["EN0", "EN1", "EN2", "EN3", "EN4", "EN5", "EN6", "EN7"], f: function (i) {
      var k = i.S2 * 4 + i.S1 * 2 + i.S0, o = {}; for (var j = 0; j < 8; j++) o["EN" + j] = j === k ? 1 : 0; return o; } },
    pmos1v: { inp: ["G", "S", "B"], out: ["D"], nosim: true }
  };
  var CELLS = {};
  function inst(n, t, p) { return { n: n, t: t, p: p }; }
  function bus(pre, from, to) { var a = []; for (var k = from; k >= to; k--) a.push(pre + k); return a; }
  var A4 = bus("A", 3, 0), B4 = bus("B", 3, 0), AB = A4.concat(B4);

  // ---------- 1 ADDER4 ----------
  CELLS.ADDER4 = { inp: AB, out: bus("S", 3, 0).concat(["COUT"]), inst: [
    inst("FA0", "FULL_ADDER", { A: "A0", B: "B0", Cin: "GND", S: "S0", Cout: "c1" }),
    inst("FA1", "FULL_ADDER", { A: "A1", B: "B1", Cin: "c1", S: "S1", Cout: "c2" }),
    inst("FA2", "FULL_ADDER", { A: "A2", B: "B2", Cin: "c2", S: "S2", Cout: "c3" }),
    inst("FA3", "FULL_ADDER", { A: "A3", B: "B3", Cin: "c3", S: "S3", Cout: "COUT" })] };
  // ---------- 2 SUBTRACTOR4 ----------
  CELLS.SUBTRACTOR4 = { inp: AB, out: bus("D", 3, 0).concat(["BOUT"]), inst: [
    inst("FS0", "FULL_SUBTRACTOR", { A: "A0", B: "B0", Bin: "GND", D: "D0", Bout: "b1" }),
    inst("FS1", "FULL_SUBTRACTOR", { A: "A1", B: "B1", Bin: "b1", D: "D1", Bout: "b2" }),
    inst("FS2", "FULL_SUBTRACTOR", { A: "A2", B: "B2", Bin: "b2", D: "D2", Bout: "b3" }),
    inst("FS3", "FULL_SUBTRACTOR", { A: "A3", B: "B3", Bin: "b3", D: "D3", Bout: "BOUT" })] };
  // ---------- 3 MULTIPLIER4 (four 2-bit MULTIPLIERs + ten FULL_ADDERs) ----------
  function m2(n, a1, a0, b1, b0, o) { return inst(n, "MULTIPLIER", { A1: a1, A0: a0, B1: b1, B0: b0, P3: o[0], P2: o[1], P1: o[2], P0: o[3] }); }
  function fa(n, a, b, ci, s, co) { return inst(n, "FULL_ADDER", { A: a, B: b, Cin: ci, S: s, Cout: co }); }
  CELLS.MULTIPLIER4 = { inp: AB, out: bus("P", 7, 0), inst: [
    m2("M0", "A1", "A0", "B1", "B0", ["x0_3", "x0_2", "P1", "P0"]),
    m2("M1", "A3", "A2", "B1", "B0", ["x1_3", "x1_2", "x1_1", "x1_0"]),
    m2("M2", "A1", "A0", "B3", "B2", ["x2_3", "x2_2", "x2_1", "x2_0"]),
    m2("M3", "A3", "A2", "B3", "B2", ["x3_3", "x3_2", "x3_1", "x3_0"]),
    fa("F1_0", "x1_0", "x2_0", "GND", "t0", "k1"), fa("F1_1", "x1_1", "x2_1", "k1", "t1", "k2"),
    fa("F1_2", "x1_2", "x2_2", "k2", "t2", "k3"), fa("F1_3", "x1_3", "x2_3", "k3", "t3", "t4"),
    fa("F2_2", "x0_2", "t0", "GND", "P2", "m3"), fa("F2_3", "x0_3", "t1", "m3", "P3", "m4"),
    fa("F2_4", "x3_0", "t2", "m4", "P4", "m5"), fa("F2_5", "x3_1", "t3", "m5", "P5", "m6"),
    fa("F2_6", "x3_2", "t4", "m6", "P6", "m7"), fa("F2_7", "x3_3", "GND", "m7", "P7", "(open)")] };
  // ---------- 4 DIV_ROW ----------
  CELLS.DIV_ROW = { inp: ["R4", "R3", "R2", "R1", "R0", "B3", "B2", "B1", "B0"], out: ["Q", "RN3", "RN2", "RN1", "RN0"], inst: [
    inst("FS0", "FULL_SUBTRACTOR", { A: "R0", B: "B0", Bin: "GND", D: "d0", Bout: "w1" }),
    inst("FS1", "FULL_SUBTRACTOR", { A: "R1", B: "B1", Bin: "w1", D: "d1", Bout: "w2" }),
    inst("FS2", "FULL_SUBTRACTOR", { A: "R2", B: "B2", Bin: "w2", D: "d2", Bout: "w3" }),
    inst("FS3", "FULL_SUBTRACTOR", { A: "R3", B: "B3", Bin: "w3", D: "d3", Bout: "w4" }),
    inst("FS4", "FULL_SUBTRACTOR", { A: "R4", B: "GND", Bin: "w4", D: "(open)", Bout: "bo" }),
    inst("INV1", "NOT", { IN: "bo", OUT: "Q" }),
    inst("MX0", "2x1MUX", { N0: "R0", N1: "d0", S: "Q", VOUT: "RN0" }),
    inst("MX1", "2x1MUX", { N0: "R1", N1: "d1", S: "Q", VOUT: "RN1" }),
    inst("MX2", "2x1MUX", { N0: "R2", N1: "d2", S: "Q", VOUT: "RN2" }),
    inst("MX3", "2x1MUX", { N0: "R3", N1: "d3", S: "Q", VOUT: "RN3" })] };
  // ---------- 5 DIVIDER4 ----------
  function row(n, rin, a, q, rout) {
    return inst(n, "DIV_ROW", { R4: rin[0], R3: rin[1], R2: rin[2], R1: rin[3], R0: a, B3: "B3", B2: "B2", B1: "B1", B0: "B0",
      Q: q, RN3: rout[0], RN2: rout[1], RN1: rout[2], RN0: rout[3] });
  }
  CELLS.DIVIDER4 = { inp: AB, out: bus("Q", 3, 0).concat(bus("R", 3, 0)), inst: [
    row("ROW3", ["GND", "GND", "GND", "GND"], "A3", "Q3", ["r3_3", "r3_2", "r3_1", "r3_0"]),
    row("ROW2", ["r3_3", "r3_2", "r3_1", "r3_0"], "A2", "Q2", ["r2_3", "r2_2", "r2_1", "r2_0"]),
    row("ROW1", ["r2_3", "r2_2", "r2_1", "r2_0"], "A1", "Q1", ["r1_3", "r1_2", "r1_1", "r1_0"]),
    row("ROW0", ["r1_3", "r1_2", "r1_1", "r1_0"], "A0", "Q0", ["R3", "R2", "R1", "R0"])] };
  // ---------- 6 logic cells: AND4, OR4, XOR4, NOT4 ----------
  function logic(t) {
    var I = [];
    for (var b = 3; b >= 0; b--) I.push(inst("G" + b, t, { VA: "A" + b, VB: "B" + b, VOUT: "Y" + b }));
    return { inp: AB, out: bus("Y", 3, 0), inst: I };
  }
  CELLS.AND4 = logic("AND2"); CELLS.OR4 = logic("OR2"); CELLS.XOR4 = logic("XOR2");
  CELLS.NOT4 = { inp: A4, out: bus("Y", 3, 0), inst: [3, 2, 1, 0].map(function (b) { return inst("G" + b, "NOT", { IN: "A" + b, OUT: "Y" + b }); }) };
  // ---------- 7 INV_STAGE ----------
  CELLS.INV_STAGE = { inp: ["M3", "M2", "M1", "M0", "S3", "S2"], out: bus("Y", 3, 0), inst: [
    inst("GINV", "AND2", { VA: "S3", VB: "S2", VOUT: "inv" }),
    inst("X3", "XOR2", { VA: "M3", VB: "inv", VOUT: "Y3" }), inst("X2", "XOR2", { VA: "M2", VB: "inv", VOUT: "Y2" }),
    inst("X1", "XOR2", { VA: "M1", VB: "inv", VOUT: "Y1" }), inst("X0", "XOR2", { VA: "M0", VB: "inv", VOUT: "Y0" })] };
  // ---------- 9 isolation cells: ISO8 (A and B), ISO4 (A only) ----------
  CELLS.ISO8 = { inp: AB.concat(["EN"]), out: bus("XA", 3, 0).concat(bus("XB", 3, 0)), inst:
    A4.map(function (s) { return inst("GA" + s[1], "AND2", { VA: s, VB: "EN", VOUT: "X" + s }); }).concat(
    B4.map(function (s) { return inst("GB" + s[1], "AND2", { VA: s, VB: "EN", VOUT: "X" + s }); })) };
  CELLS.ISO4 = { inp: A4.concat(["EN"]), out: bus("XA", 3, 0), inst:
    A4.map(function (s) { return inst("GA" + s[1], "AND2", { VA: s, VB: "EN", VOUT: "X" + s }); }) };

  // ---------- 8,10,11,12 ALU4 top level (versions N, B, A, C) ----------
  var MUXMAP = { // N0..N7 for base opcodes 000..111
    Y7: ["GND", "GND", "P7", "R3", "GND", "GND", "GND", "GND"],
    Y6: ["GND", "GND", "P6", "R2", "GND", "GND", "GND", "GND"],
    Y5: ["GND", "GND", "P5", "R1", "GND", "GND", "GND", "GND"],
    Y4: ["COUT", "BOUT", "P4", "R0", "GND", "GND", "GND", "GND"],
    Y3: ["SUM3", "D3", "P3", "Q3", "LA3", "LO3", "LX3", "LN3"],
    Y2: ["SUM2", "D2", "P2", "Q2", "LA2", "LO2", "LX2", "LN2"],
    Y1: ["SUM1", "D1", "P1", "Q1", "LA1", "LO1", "LX1", "LN1"],
    Y0: ["SUM0", "D0", "P0", "Q0", "LA0", "LO0", "LX0", "LN0"] };
  var UNITS = [ // instance, cell, enable index, outputs pin->net, uses B?
    ["U_ADD", "ADDER4", 0, { S3: "SUM3", S2: "SUM2", S1: "SUM1", S0: "SUM0", COUT: "COUT" }, true],
    ["U_SUB", "SUBTRACTOR4", 1, { D3: "D3", D2: "D2", D1: "D1", D0: "D0", BOUT: "BOUT" }, true],
    ["U_MUL", "MULTIPLIER4", 2, { P7: "P7", P6: "P6", P5: "P5", P4: "P4", P3: "P3", P2: "P2", P1: "P1", P0: "P0" }, true],
    ["U_DIV", "DIVIDER4", 3, { Q3: "Q3", Q2: "Q2", Q1: "Q1", Q0: "Q0", R3: "R3", R2: "R2", R1: "R1", R0: "R0" }, true],
    ["U_AND", "AND4", 4, { Y3: "LA3", Y2: "LA2", Y1: "LA1", Y0: "LA0" }, true],
    ["U_OR", "OR4", 5, { Y3: "LO3", Y2: "LO2", Y1: "LO1", Y0: "LO0" }, true],
    ["U_XOR", "XOR4", 6, { Y3: "LX3", Y2: "LX2", Y1: "LX1", Y0: "LX0" }, true],
    ["U_NOT", "NOT4", 7, { Y3: "LN3", Y2: "LN2", Y1: "LN1", Y0: "LN0" }, false]];
  function makeALU4(ver) {
    var I = [], arithIso = ver !== "N", logicIso = ver === "A";
    if (arithIso) I.push(inst("DEC", "DECODER", { S2: "S2", S1: "S1", S0: "S0", EN0: "EN0", EN1: "EN1", EN2: "EN2", EN3: "EN3",
      EN4: logicIso ? "EN4" : "(open)", EN5: logicIso ? "EN5" : "(open)", EN6: logicIso ? "EN6" : "(open)", EN7: logicIso ? "EN7" : "(open)" }));
    UNITS.forEach(function (u) {
      var k = u[2], iso = (k < 4 && arithIso) || (k >= 4 && logicIso);
      if (iso) {
        var p = { EN: "EN" + k };
        A4.forEach(function (s) { p[s] = s; p["X" + s] = s + "_" + k; });
        if (u[4]) B4.forEach(function (s) { p[s] = s; p["X" + s] = s + "_" + k; });
        I.push(inst("ISO" + k, u[4] ? "ISO8" : "ISO4", p));
      }
    });
    if (ver === "C") for (var k2 = 0; k2 < 4; k2++) {
      I.push(inst("NEN" + k2, "NOT", { IN: "EN" + k2, OUT: "ENB" + k2 }));
      I.push(inst("PM" + k2, "pmos1v", { G: "ENB" + k2, S: "VDD", B: "VDD", D: "VVDD" + k2 }));
    }
    UNITS.forEach(function (u) {
      var k = u[2], iso = (k < 4 && arithIso) || (k >= 4 && logicIso), sfx = iso ? "_" + k : "", p = {};
      A4.forEach(function (s) { p[s] = s + sfx; });
      if (u[4]) B4.forEach(function (s) { p[s] = s + sfx; });
      for (var o in u[3]) p[o] = u[3][o];
      var x = inst(u[0], u[1], p); if (ver === "C" && k < 4) x.vdd = "VVDD" + k; I.push(x);
    });
    ["Y7", "Y6", "Y5", "Y4", "Y3", "Y2", "Y1", "Y0"].forEach(function (y) {
      var p = { S2: "S2", S1: "S1", S0: "S0" }, m = MUXMAP[y];
      for (var q = 0; q < 8; q++) p["N" + q] = m[q];
      p.VOUT = +y[1] <= 3 ? "M" + y[1] : y;
      I.push(inst("MUX_" + y, "8x1MUX", p));
    });
    I.push(inst("U_INV", "INV_STAGE", { M3: "M3", M2: "M2", M1: "M1", M0: "M0", S3: "S3", S2: "S2", Y3: "Y3", Y2: "Y2", Y1: "Y1", Y0: "Y0" }));
    return { inp: AB.concat(["S3", "S2", "S1", "S0"]), out: bus("Y", 7, 0), inst: I };
  }
  CELLS.ALU4_VER1 = makeALU4("N"); CELLS.ALU4_VER2 = makeALU4("B"); CELLS.ALU4_VER3 = makeALU4("A"); CELLS.ALU4_VER_C = makeALU4("C");

  // ---------- transistor counts (AND2/OR2 = 6, XOR2 = 12 assumed only for reference; added hardware uses AND2 = 6, NOT = 2, PMOS = 1) ----------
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
  function toBits(prefix, v, w) { var o = {}; for (var k = 0; k < w; k++) o[prefix + k] = (v >> k) & 1; return o; }
  function fromBits(o, prefix, w) { var v = 0; for (var k = 0; k < w; k++) v |= (o[prefix + k] << k); return v; }
  function ab(A, B) { var o = toBits("A", A, 4), b = toBits("B", B, 4); for (var k in b) o[k] = b[k]; return o; }
  function aluRun(cell, A, B, op) { var i = ab(A, B); i.S3 = op >> 3 & 1; i.S2 = op >> 2 & 1; i.S1 = op >> 1 & 1; i.S0 = op & 1; return fromBits(sim(cell, i), "Y", 8); }
  return { PRIMS: PRIMS, CELLS: CELLS, sim: sim, ab: ab, fromBits: fromBits, aluRun: aluRun, MUXMAP: MUXMAP };
})();
if (typeof module !== "undefined") module.exports = ALU4;
