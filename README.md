# Low-Power 2-Bit ALU Using Operand Isolation and Power Gating

Transistor-level design and comparison of a 12-operation 2-bit ALU and three low-power versions in **45-nm CMOS** (Cadence Virtuoso, gpdk045, Spectre).

UROP project, Department of Electronics and Communication Engineering, **SRM University AP**.
**Authors:** Driti Macherla, Nikhil Adapala · **Guide:** Vinod Sharma

---

## The idea

An ALU sends its operands to **all** of its functional units, but the output multiplexer uses only **one** result. The other units switch for nothing. This project measures how much of that wasted power can be removed, and what the extra circuitry costs, when the units are as small as the cells added to control them.

| Design | Added circuitry | Added transistors |
|---|---|---|
| Normal ALU | none | 0 |
| **Version A**, full operand isolation | 3-to-8 decoder + isolation cells on all 8 units | 258 |
| **Version B**, arithmetic isolation | decoder + isolation cells on ADD, SUB, MUL, DIV | 174 |
| **Version C**, isolation + power gating | Version B + 4 inverters + 4 PMOS headers | 186 |

All versions share the same eight units (ADD, SUB, MUL, DIV, AND, OR, XOR, NOT), the same four 8-to-1 output multiplexers and the same invert stage, which together give 12 operations (adding NAND, NOR, XNOR and PASS A).

## Results (2-bit, 1 V)

| | Version A | Version B | Version C |
|---|---|---|---|
| Mean average-power reduction (12 operations) | **56.3 %** | **48.4 %** | **48.6 %** |
| Static (leakage) power | 1.278 nW | 1.192 nW | **1.052 nW** |

- Isolating the small logic units as well (A vs B) saves a further **15.4 %** of power for 84 more transistors.
- The PMOS header leaves dynamic power unchanged (< 1 %) and cuts leakage by **11.7 %** compared with B, but that is only 0.14 nW, so it pays off only after long idle periods (about 64 µs).
- At a reduced supply of **0.8 V** (conference paper), full and selective isolation cut power by **48.5 %** and **39.8 %**; selective isolation gives about 82 % of the saving with 67 % of the transistor overhead.

## Repository contents

| Folder | What it holds |
|---|---|
| `papers/journal/` | Journal paper (PDF, Word) and its LaTeX source |
| `papers/conference/` | Conference paper in the ICE 2027 A4 template (PDF, Word) and its LaTeX source |
| `papers/conference_abstract/` | Abstract for IICE 2027 (Electrons 2027 template) |
| `urop/` | UROP presentation and final report |
| `reports/` | Weekly progress reports |
| `cadence_screenshots/` | Cadence schematics, testbenches and waveforms for every unit and version, grouped by stage; `image_index.csv` describes each image |
| `gate_level_figures/` | Gate-level diagrams of the decoder and divider |
| `interactive_guides/` | HTML pages with gate-level schematics of the 2-bit and 4-bit ALUs (open in a browser) |
| `cadence_scripts/` | SKILL scripts that build the 4-bit ALU schematics and testbenches in Virtuoso |

## Future work: 4-bit ALU

The same design and the same three versions are being extended to a **4-bit ALU** with an 8-bit output: 4-bit ripple adder and subtractor, a 4 × 4 array multiplier and a 4-bit restoring array divider (added transistors 438 / 270 / 282 for A / B / C). The aim is to check whether the savings grow when the arithmetic units are much larger than the isolation cells.

## Tools

Cadence Virtuoso (schematic, ADE L, Spectre), gpdk045 45-nm process, LaTeX (IEEEtran).
