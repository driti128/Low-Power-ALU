// ===== 4-bit ALU netlists + simulator (DOM-free; also loaded by node for testing) =====
var ALU4 = (function () {
  var PRIMS = {
    AND2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA & i.VB }; } },
    OR2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA | i.VB }; } },
    XOR2: { inp: ["VA", "VB"], out: ["VOUT"], f: function (i) { return { VOUT: i.VA ^ i.VB }; } },
    NOT: { inp: ["IN"], out: ["OUT"], f: function (i) { return { OUT: i.IN ? 0 : 1 }; } },
    FULL_ADDER: { inp: ["A", "B", "Cin"], out: ["S", "Cout"], f: function (i) { var s = i.A + i.B + i.Cin; return { S: s & 1, Cout: s >> 1 }; } },
    FULL_SUBTRACTOR: { inp: ["A", "B", "Bin"], out: ["D", "Bout"], f: function (i) {
      var d = i.A ^ i.B ^ i.Bin; var bo = ((i.A ? 0 : 1) & i.Bin) | (i.B & ((i.A ^ i.Bin) ? 0 : 1)); return { D: d, Bout: bo }; } },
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
  var AB = bus("A", 3, 0).concat(bus("B", 3, 0));

  // ---------- ADDER4 ----------
  CELLS.ADDER4 = { inp: AB, out: bus("S", 3, 0).concat(["COUT"]), inst: [
    inst("FA0", "FULL_ADDER", { A: "A0", B: "B0", Cin: "GND", S: "S0", Cout: "c1" }),
    inst("FA1", "FULL_ADDER", { A: "A1", B: "B1", Cin: "c1", S: "S1", Cout: "c2" }),
    inst("FA2", "FULL_ADDER", { A: "A2", B: "B2", Cin: "c2", S: "S2", Cout: "c3" }),
    inst("FA3", "FULL_ADDER", { A: "A3", B: "B3", Cin: "c3", S: "S3", Cout: "COUT" })] };
  // ---------- SUBTRACTOR4 ----------
  CELLS.SUBTRACTOR4 = { inp: AB, out: bus("D", 3, 0).concat(["BOUT"]), inst: [
    inst("FS0", "FULL_SUBTRACTOR", { A: "A0", B: "B0", Bin: "GND", D: "D0", Bout: "b1" }),
    inst("FS1", "FULL_SUBTRACTOR", { A: "A1", B: "B1", Bin: "b1", D: "D1", Bout: "b2" }),
    inst("FS2", "FULL_SUBTRACTOR", { A: "A2", B: "B2", Bin: "b2", D: "D2", Bout: "b3" }),
    inst("FS3", "FULL_SUBTRACTOR", { A: "A3", B: "B3", Bin: "b3", D: "D3", Bout: "BOUT" })] };
  // ---------- HALF_ADDER ----------
  CELLS.HALF_ADDER = { inp: ["A", "B"], out: ["S", "C"], inst: [
    inst("X1", "XOR2", { VA: "A", VB: "B", VOUT: "S" }),
    inst("G1", "AND2", { VA: "A", VB: "B", VOUT: "C" })] };
  // ---------- MULTIPLIER4 (array) ----------
  var mul = [];
  for (var j = 0; j < 4; j++) for (var i = 0; i < 4; i++)
    mul.push(inst("G" + i + j, "AND2", { VA: "A" + i, VB: "B" + j, VOUT: (i === 0 && j === 0) ? "P0" : "a" + i + "b" + j }));
  mul.push(
    inst("HA10", "HALF_ADDER", { A: "a1b0", B: "a0b1", S: "P1", C: "c10" }),
    inst("FA11", "FULL_ADDER", { A: "a2b0", B: "a1b1", Cin: "c10", S: "s11", Cout: "c11" }),
    inst("FA12", "FULL_ADDER", { A: "a3b0", B: "a2b1", Cin: "c11", S: "s12", Cout: "c12" }),
    inst("HA13", "HALF_ADDER", { A: "a3b1", B: "c12", S: "s13", C: "c13" }),
    inst("HA20", "HALF_ADDER", { A: "s11", B: "a0b2", S: "P2", C: "c20" }),
    inst("FA21", "FULL_ADDER", { A: "s12", B: "a1b2", Cin: "c20", S: "s21", Cout: "c21" }),
    inst("FA22", "FULL_ADDER", { A: "s13", B: "a2b2", Cin: "c21", S: "s22", Cout: "c22" }),
    inst("FA23", "FULL_ADDER", { A: "c13", B: "a3b2", Cin: "c22", S: "s23", Cout: "c23" }),
    inst("HA30", "HALF_ADDER", { A: "s21", B: "a0b3", S: "P3", C: "c30" }),
    inst("FA31", "FULL_ADDER", { A: "s22", B: "a1b3", Cin: "c30", S: "P4", Cout: "c31" }),
    inst("FA32", "FULL_ADDER", { A: "s23", B: "a2b3", Cin: "c31", S: "P5", Cout: "c32" }),
    inst("FA33", "FULL_ADDER", { A: "c23", B: "a3b3", Cin: "c32", S: "P6", Cout: "P7" }));
  CELLS.MULTIPLIER4 = { inp: AB, out: bus("P", 7, 0), inst: mul };
  // ---------- DIV_ROW (one long-division step) ----------
  CELLS.DIV_ROW = { inp: ["R4", "R3", "R2", "R1", "R0", "B3", "B2", "B1", "B0"], out: ["Q", "RN3", "RN2", "RN1", "RN0"], inst: [
    inst("FS0", "FULL_SUBTRACTOR", { A: "R0", B: "B0", Bin: "GND", D: "d0", Bout: "w1" }),
    inst("FS1", "FULL_SUBTRACTOR", { A: "R1", B: "B1", Bin: "w1", D: "d1", Bout: "w2" }),
    inst("FS2", "FULL_SUBTRACTOR", { A: "R2", B: "B2", Bin: "w2", D: "d2", Bout: "w3" }),
    inst("FS3", "FULL_SUBTRACTOR", { A: "R3", B: "B3", Bin: "w3", D: "d3", Bout: "w4" }),
    inst("FS4", "FULL_SUBTRACTOR", { A: "R4", B: "GND", Bin: "w4", D: "(open)", Bout: "BO" }),
    inst("INV1", "NOT", { IN: "BO", OUT: "Q" }),
    inst("MX0", "2x1MUX", { N0: "R0", N1: "d0", S: "Q", VOUT: "RN0" }),
    inst("MX1", "2x1MUX", { N0: "R1", N1: "d1", S: "Q", VOUT: "RN1" }),
    inst("MX2", "2x1MUX", { N0: "R2", N1: "d2", S: "Q", VOUT: "RN2" }),
    inst("MX3", "2x1MUX", { N0: "R3", N1: "d3", S: "Q", VOUT: "RN3" })] };
  // ---------- DIVIDER4 ----------
  function row(n, rin, a, q, rout) {
    return inst(n, "DIV_ROW", { R4: rin[0], R3: rin[1], R2: rin[2], R1: rin[3], R0: a, B3: "B3", B2: "B2", B1: "B1", B0: "B0",
      Q: q, RN3: rout[0], RN2: rout[1], RN1: rout[2], RN0: rout[3] });
  }
  CELLS.DIVIDER4 = { inp: AB, out: bus("Q", 3, 0).concat(bus("R", 3, 0)), inst: [
    row("ROW3", ["GND", "GND", "GND", "GND"], "A3", "Q3", ["r3_3", "r3_2", "r3_1", "r3_0"]),
    row("ROW2", ["r3_3", "r3_2", "r3_1", "r3_0"], "A2", "Q2", ["r2_3", "r2_2", "r2_1", "r2_0"]),
    row("ROW1", ["r2_3", "r2_2", "r2_1", "r2_0"], "A1", "Q1", ["r1_3", "r1_2", "r1_1", "r1_0"]),
    row("ROW0", ["r1_3", "r1_2", "r1_1", "r1_0"], "A0", "Q0", ["R3", "R2", "R1", "R0"])] };

  // ---------- ALU4 top level (versions N, B, A, C) ----------
  var MUXMAP = { // per output: N0..N7 for base opcodes 000..111
    Y7: ["GND", "GND", "P7", "R3", "GND", "GND", "GND", "GND"],
    Y6: ["GND", "GND", "P6", "R2", "GND", "GND", "GND", "GND"],
    Y5: ["GND", "GND", "P5", "R1", "GND", "GND", "GND", "GND"],
    Y4: ["COUT", "BOUT", "P4", "R0", "GND", "GND", "GND", "GND"],
    Y3: ["SUM3", "D3", "P3", "Q3", "LA3", "LO3", "LX3", "LN3"],
    Y2: ["SUM2", "D2", "P2", "Q2", "LA2", "LO2", "LX2", "LN2"],
    Y1: ["SUM1", "D1", "P1", "Q1", "LA1", "LO1", "LX1", "LN1"],
    Y0: ["SUM0", "D0", "P0", "Q0", "LA0", "LO0", "LX0", "LN0"] };
  var UNITS = [ // name, cell, enable index, output pin->net
    ["U_ADD", "ADDER4", 0, { S3: "SUM3", S2: "SUM2", S1: "SUM1", S0: "SUM0", COUT: "COUT" }],
    ["U_SUB", "SUBTRACTOR4", 1, { D3: "D3", D2: "D2", D1: "D1", D0: "D0", BOUT: "BOUT" }],
    ["U_MUL", "MULTIPLIER4", 2, { P7: "P7", P6: "P6", P5: "P5", P4: "P4", P3: "P3", P2: "P2", P1: "P1", P0: "P0" }],
    ["U_DIV", "DIVIDER4", 3, { Q3: "Q3", Q2: "Q2", Q1: "Q1", Q0: "Q0", R3: "R3", R2: "R2", R1: "R1", R0: "R0" }]];
  function makeALU4(ver) { // ver: "N" normal, "B", "A", "C"
    var I = [], arithIso = ver !== "N", logicIso = ver === "A";
    if (arithIso) I.push(inst("DEC", "DECODER", { S2: "S2", S1: "S1", S0: "S0", EN0: "EN0", EN1: "EN1", EN2: "EN2", EN3: "EN3",
      EN4: logicIso ? "EN4" : "(open)", EN5: logicIso ? "EN5" : "(open)", EN6: logicIso ? "EN6" : "(open)", EN7: logicIso ? "EN7" : "(open)" }));
    function iso(k, withB) { // isolation gates for enable k
      var g = [], sigs = ["A3", "A2", "A1", "A0"].concat(withB ? ["B3", "B2", "B1", "B0"] : []);
      sigs.forEach(function (s) { g.push(inst("ISO" + k + "_" + s, "AND2", { VA: s, VB: "EN" + k, VOUT: s + "_" + k })); });
      return g;
    }
    if (arithIso) for (var k = 0; k < 4; k++) I = I.concat(iso(k, true));
    if (logicIso) { I = I.concat(iso(4, true), iso(5, true), iso(6, true), iso(7, false)); }
    if (ver === "C") for (var k2 = 0; k2 < 4; k2++) {
      I.push(inst("NEN" + k2, "NOT", { IN: "EN" + k2, OUT: "ENb" + k2 }));
      I.push(inst("PM" + k2, "pmos1v", { G: "ENb" + k2, S: "VDD", B: "VDD", D: "VVDD" + k2 }));
    }
    UNITS.forEach(function (u) {
      var p = {}, sfx = arithIso ? "_" + u[2] : "";
      ["A3", "A2", "A1", "A0", "B3", "B2", "B1", "B0"].forEach(function (s) { p[s] = s + sfx; });
      for (var o in u[3]) p[o] = u[3][o];
      var x = inst(u[0], u[1], p); if (ver === "C") x.vdd = "VVDD" + u[2]; I.push(x);
    });
    for (var b = 3; b >= 0; b--) {
      var la = logicIso ? "_4" : "", lo = logicIso ? "_5" : "", lx = logicIso ? "_6" : "", ln = logicIso ? "_7" : "";
      I.push(inst("G_AND" + b, "AND2", { VA: "A" + b + la, VB: "B" + b + la, VOUT: "LA" + b }));
      I.push(inst("G_OR" + b, "OR2", { VA: "A" + b + lo, VB: "B" + b + lo, VOUT: "LO" + b }));
      I.push(inst("G_XOR" + b, "XOR2", { VA: "A" + b + lx, VB: "B" + b + lx, VOUT: "LX" + b }));
      I.push(inst("G_NOT" + b, "NOT", { IN: "A" + b + ln, OUT: "LN" + b }));
    }
    I.push(inst("G_INV", "AND2", { VA: "S3", VB: "S2", VOUT: "INV" }));
    ["Y7", "Y6", "Y5", "Y4", "Y3", "Y2", "Y1", "Y0"].forEach(function (y) {
      var p = { S2: "S2", S1: "S1", S0: "S0" }, m = MUXMAP[y];
      for (var q = 0; q < 8; q++) p["N" + q] = m[q];
      var low = +y[1] <= 3; p.VOUT = low ? "M" + y[1] : y;
      I.push(inst("M_" + y, "8x1MUX", p));
    });
    for (var y2 = 3; y2 >= 0; y2--) I.push(inst("X_Y" + y2, "XOR2", { VA: "M" + y2, VB: "INV", VOUT: "Y" + y2 }));
    return { inp: AB.concat(["S3", "S2", "S1", "S0"]), out: bus("Y", 7, 0), inst: I };
  }
  CELLS.ALU4_VER1 = makeALU4("N"); CELLS.ALU4_VER2 = makeALU4("B"); CELLS.ALU4_VER3 = makeALU4("A"); CELLS.ALU4_VER_C = makeALU4("C");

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
