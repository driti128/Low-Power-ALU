<div align="center">

<img src="assets/banner.svg" alt="Low-Power 2-Bit ALU: operand isolation and PMOS power gating in 45 nm CMOS" width="100%">

<br>

![Cadence Virtuoso](https://img.shields.io/badge/Cadence-Virtuoso-22d3ee?style=for-the-badge&labelColor=0d1117)
![gpdk045](https://img.shields.io/badge/Process-45%20nm%20gpdk045-a78bfa?style=for-the-badge&labelColor=0d1117)
![Spectre](https://img.shields.io/badge/Simulator-Spectre-3987e5?style=for-the-badge&labelColor=0d1117)
![Level](https://img.shields.io/badge/Design-Transistor%20level-199e70?style=for-the-badge&labelColor=0d1117)
![UROP](https://img.shields.io/badge/UROP-SRM%20University%20AP-d95926?style=for-the-badge&labelColor=0d1117)

### Every time the operands change, an ALU computes **eight** answers and throws **seven** away.
### We stopped the seven. Then we measured exactly what it cost.

</div>

<img src="assets/stats.svg" alt="Key results" width="100%">

<p align="center">
  <a href="#-the-problem">Problem</a> ·
  <a href="#-the-fix-three-low-power-alus">The fix</a> ·
  <a href="#-results">Results</a> ·
  <a href="#-verified-in-cadence">Verified in Cadence</a> ·
  <a href="#-whats-next-the-4-bit-alu">4-bit ALU</a> ·
  <a href="#-papers">Papers</a> ·
  <a href="#-whats-inside">What's inside</a>
</p>

---

## 🔥 The problem

A multi-function ALU feeds operands **A** and **B** to all of its units at once: adder, subtractor, multiplier, divider, AND, OR, XOR, NOT. Only one result leaves through the output multiplexer, yet **every unit toggles** on every input change.

In CMOS, switching *is* power:

$$P_{dyn} = \alpha C_L V_{DD}^{2} f$$

So seven of eight units burn dynamic power for nothing, and all eight leak while they wait.

> **The catch nobody had measured:** in a *small* datapath, the circuitry you add to stop that waste is about as big as the units it protects. Does it still pay?

## 🛠 The fix: three low-power ALUs

Every version keeps the **same eight units, four 8-to-1 multiplexers and invert stage**, so any difference in power comes only from the added circuitry.

```mermaid
flowchart TB
    AB(["Operands A, B"]) --> ISO["ISO_k · AND gates<br/>idle inputs held at 0"]
    OP(["Opcode S2 S1 S0"]) --> DEC["3-to-8 decoder"]
    DEC -- "EN_k, one-hot" --> ISO
    ISO --> U["8 units<br/>ADD SUB MUL DIV · AND OR XOR NOT"]
    DEC -. "Version C" .-> PG["PMOS header<br/>cuts idle units from VDD"]
    PG -.-> U
    U --> MUX["4 × 8-to-1 MUX + invert stage"] --> Y(["Y3..Y0"])
    classDef added fill:#0b2a33,stroke:#22d3ee,color:#e6f6fb
    classDef gate fill:#2a1416,stroke:#e66767,color:#fbe9e9
    class DEC,ISO added
    class PG gate
```

| | Version A · full isolation | Version B · arithmetic isolation | Version C · isolation + power gating |
|---|---|---|---|
| Isolation cells | all **8 units** | **ADD, SUB, MUL, DIV** only | **ADD, SUB, MUL, DIV** only |
| Power gating | none | none | **PMOS header** on each arithmetic unit |
| Added transistors | **+258** | **+174** | **+186** |

<details>
<summary><b>See the Version A circuit</b></summary>
<img src="assets/fig1_verA.png" alt="Version A block diagram" width="100%">
</details>
<details>
<summary><b>See the Version B circuit</b></summary>
<img src="assets/fig1_verB.png" alt="Version B block diagram" width="100%">
</details>
<details>
<summary><b>See the Version C circuit</b></summary>
<img src="assets/fig1_verC.png" alt="Version C block diagram" width="100%">
</details>

## 📊 Results

<img src="assets/power_chart.svg" alt="Average power per operation for the normal ALU, Version A and Version B" width="100%">

<img src="assets/leakage_chart.svg" alt="Leakage power of the four designs" width="100%">

| Finding | Number |
|---|---|
| ⚡ Full isolation cuts mean power | **−56.3 %** |
| 🎯 Arithmetic-only isolation cuts mean power | **−48.4 %** with 84 fewer transistors |
| 🧩 Isolating the tiny logic units *too* still pays | a further **−15.4 %** |
| 🔋 PMOS header vs Version B | dynamic power unchanged (< 1 %), leakage **−11.7 %** |
| ⏱ Break-even idle time for the header | **≈ 64 µs** (8.9 fJ per wake-up ÷ 0.14 nW saved) |
| 🔻 At a reduced 0.8 V supply | **−48.5 %** (full) and **−39.8 %** (selective) |

**The takeaway:** operand isolation is the effective technique for small ALUs; header-based power gating earns its keep only where leakage dominates and units stay idle for long stretches.

<details>
<summary><b>Show the data table</b> (average power in µW, 1 V)</summary>

| Operation | Normal | Version A | Version B | Version C |
|---|---:|---:|---:|---:|
| ADD | 4.657 | 3.172 | 3.712 | 3.711 |
| SUB | 4.522 | 3.147 | 3.565 | 3.542 |
| MUL | 3.695 | 1.757 | 2.381 | 2.366 |
| DIV | 3.389 | 1.923 | 2.281 | 2.263 |
| AND | 3.209 | 0.879 | 1.126 | 1.126 |
| OR | 3.129 | 0.998 | 1.101 | 1.101 |
| XOR | 3.812 | 1.810 | 1.887 | 1.886 |
| NOT A | 2.533 | 0.402 | 0.655 | 0.655 |
| NAND | 3.208 | 0.877 | 1.125 | 1.125 |
| NOR | 3.128 | 0.998 | 1.100 | 1.100 |
| XNOR | 3.811 | 1.809 | 1.885 | 1.885 |
| PASS A | 2.533 | 0.402 | 0.655 | 0.655 |
| **Static power (nW)** | 1.069 | 1.278 | 1.192 | **1.052** |

</details>

<details>
<summary><b>Show the opcode map</b> (12 operations from 8 units)</summary>

| S3 S2 S1 S0 | Operation | | S3 S2 S1 S0 | Operation |
|---|---|---|---|---|
| 0 0 0 0 | ADD | | 0 1 0 0 | AND |
| 0 0 0 1 | SUB | | 0 1 0 1 | OR |
| 0 0 1 0 | MUL | | 0 1 1 0 | XOR |
| 0 0 1 1 | DIV | | 0 1 1 1 | NOT A |
| | | | 1 1 0 0 | NAND |
| | | | 1 1 0 1 | NOR |
| | | | 1 1 1 0 | XNOR |
| | | | 1 1 1 1 | PASS A |

S2 S1 S0 picks one of eight base results; when S3 · S2 = 1 the invert stage flips the logic result, turning AND, OR, XOR and NOT A into NAND, NOR, XNOR and PASS A.

</details>

## 🔬 Verified in Cadence

Every gate is a transistor-level schematic in Cadence Virtuoso (gpdk045, typical corner, 27 °C), every unit was checked for all operand pairs, and every ALU gives the correct output in all 16 opcode windows.

<table>
<tr>
<td width="33%"><img src="cadence_screenshots/C_normal_ALU_VER1/081_2026-11-01_aluver1_run1_CORRECT.png" alt="Normal ALU waveform"><br><sub>Normal ALU, Run 1</sub></td>
<td width="33%"><img src="cadence_screenshots/E_versionA_ALU_VER3/098_2026-11-10_verA_TB1_run1_CORRECT.png" alt="Version A waveform"><br><sub>Version A, Run 1</sub></td>
<td width="33%"><img src="cadence_screenshots/D_versionB_ALU_VER2/087_2026-11-09_verB_run1_CORRECT.png" alt="Version B waveform"><br><sub>Version B, Run 1</sub></td>
</tr>
<tr>
<td><img src="cadence_screenshots/B_unit_circuits/047_2026-10-30_mul2_waveform_VERIFIED.jpeg" alt="Multiplier waveform"><br><sub>2-bit multiplier</sub></td>
<td><img src="cadence_screenshots/B_unit_circuits/044_2026-10-30_div2_waveform_VERIFIED.jpeg" alt="Divider waveform"><br><sub>2-bit divider</sub></td>
<td><img src="cadence_screenshots/B_unit_circuits/048_2026-10-30_decoder_waveform_EN7_EN0_VERIFIED.jpeg" alt="Decoder waveform"><br><sub>3-to-8 enable decoder</sub></td>
</tr>
</table>

More than 100 schematics, testbenches and waveforms, including the mistakes and their fixes, are in [`cadence_screenshots/`](cadence_screenshots) with a full index in [`image_index.csv`](cadence_screenshots/image_index.csv).

## 🚀 What's next: the 4-bit ALU

The same design and the same three versions, scaled to a **4-bit ALU with an 8-bit output**, to answer one question: *do the savings grow when the units are much bigger than the cells that guard them?*

| | 2-bit (done) | 4-bit (in progress) |
|---|---|---|
| Operands / output | 2-bit / 4-bit | **4-bit / 8-bit** |
| Multiplier | 2 × 2 | **4 × 4 array** (4 MUL2 + 10 FA) |
| Divider | 2-bit | **4-bit restoring array** |
| Added transistors A / B / C | 258 / 174 / 186 | **438 / 270 / 282** |

- [x] 4-bit adder, subtractor, multiplier and divider built and verified
- [x] Normal ALU, Version A and Version B built; first functional test passed
- [ ] Version C and verification over all 256 operand pairs
- [ ] Power runs and the 2-bit vs 4-bit comparison

The gate-level build guides and SKILL scripts for the 4-bit ALU are in [`interactive_guides/`](interactive_guides) and [`cadence_scripts/`](cadence_scripts).

## 📄 Papers

| | |
|---|---|
| 📘 **Journal paper** · full study at 1 V, all three versions, dynamic and static power | [PDF](papers/journal/journal_paper.pdf) · [LaTeX](papers/journal/latex) |
| 📗 **Conference paper** · *Transistor-Overhead-Aware Selective Operand Isolation in a Low-Voltage CMOS ALU* (0.8 V), ICE 2027 | [PDF](papers/conference/conference_paper_ICE2027.pdf) · [LaTeX](papers/conference/latex) |
| 📝 **Conference abstract** · IICE 2027 | [PDF](papers/conference_abstract/abstract_IICE2027.pdf) |
| 🎓 **UROP** · presentation and final report | [Slides](urop/UROP_presentation.pptx) · [Report](urop/UROP_Report_LowPower_ALU.pdf) |

## 📂 What's inside

```text
Low-Power-ALU/
├── papers/
│   ├── journal/              journal paper (PDF, Word) + LaTeX source
│   ├── conference/           ICE 2027 paper (A4 template) + LaTeX source
│   └── conference_abstract/  IICE 2027 abstract
├── urop/                     UROP slides and final report
├── reports/                  weekly progress reports
├── cadence_screenshots/      schematics, testbenches and waveforms, by stage
├── gate_level_figures/       decoder and divider gate-level diagrams
├── interactive_guides/       HTML gate-level schematics of the 2-bit and 4-bit ALUs
├── cadence_scripts/          SKILL scripts that build the 4-bit ALU in Virtuoso
└── assets/                   images used in this README
```

> 💡 The pages in `interactive_guides/` are self-contained HTML. Download one and open it in a browser to explore the schematics; nets light up as signals go high.

## 👥 Team

**Driti Macherla** · **Nikhil Adapala**
Guided by **Vinod Sharma**, Department of Electronics and Communication Engineering, SRM University AP

<div align="center">
<sub>Built transistor by transistor in Cadence Virtuoso · 45 nm CMOS · 2026</sub>
</div>
