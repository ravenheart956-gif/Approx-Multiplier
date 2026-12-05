# 8×8 Approximate Multiplier Using Approximate 4:2 Compressors

An 8×8 unsigned approximate multiplier written in Verilog. It uses the area-efficient approximate 4:2 compressor from the paper below in the low-order columns of the partial-product array, and exact full adders in the high-order columns. The design was checked over all 65,536 input pairs, taken through the [OpenLane](https://github.com/The-OpenROAD-Project/OpenLane) flow on the sky130 process, and compared with an exact Wallace tree multiplier built with the same flow and constraints.

> **Reference:** P. J. Edavoor, S. Raveendran and A. D. Rahulkar, "Approximate Multiplier Design Using Novel Dual-Stage 4:2 Compressors," *IEEE Access*, vol. 8, 2020, doi: [10.1109/ACCESS.2020.2978773](https://doi.org/10.1109/ACCESS.2020.2978773).
> This repository is an independent implementation of the compressor from that paper. The multiplier's column arrangement is my own and is not a gate-for-gate copy of the paper's figure, so the numbers here will not match the paper's exactly.

## Highlights

| Metric (vs. exact Wallace tree) | Result |
|---|---|
| Cell count | 244 vs 315 (**−22.5%**) |
| Core area | 5,851 vs 7,607 µm² (**−23.1%**) |
| Power | 3.724 × 10⁻⁴ vs 5.279 × 10⁻⁴ W (**−29.5%**) |
| Worst-case delay (slowest corner) | 6.02 vs 7.33 ns (**−17.9%**) |
| Power-delay product | 2.25 vs 3.87 pJ (**−41.9%**) |
| MRED | 0.0410 |

## The approximate 4:2 compressor

The compressor has four inputs of equal weight and two outputs, with no carry in or carry out:

```
CARRY = A1 | A2
SUM   = (A1 ^ A2) ? (A3 & A4) : (A3 | A4)
```

CARRY is one OR gate. SUM is a multiplexer selected by `A1 ^ A2`, with the AND and OR of `A3` and `A4` as its data inputs.

Of the 16 input combinations, 4 give a wrong result, each by ±1:

| A1 A2 A3 A4 | Exact count | Output | Error |
|---|---|---|---|
| 0011 | 2 | 1 | −1 |
| 0100 | 1 | 2 | +1 |
| 1000 | 1 | 2 | +1 |
| 1111 | 4 | 3 | −1 |

So the compressor's error rate is 4/16 = 25% for uniformly random inputs. Two of the errors are +1 and two are −1, so errors can cancel when compressors are cascaded.

## Multiplier architecture

- 64 partial products `p[i][j] = a[i] & b[j]` with weight 2^(i+j), arranged in 15 columns.
- **Columns 0 to 7:** approximate 4:2 compressors and full adders over three reduction stages. Within a compressor, early-arriving bits go to `A1` and `A2` and late-arriving bits to `A3` and `A4`.
- **Columns 8 to 14:** exact full adders only.
- A ripple-carry adder produces the final 16-bit product.

An error in column *k* is worth 2^k, so approximation is kept in the low columns. In an earlier version with approximate compressors up to column 11 the MRED was 0.227. Restricting them to columns 0 to 7 brought it to 0.041.

## Accuracy

All 65,536 input pairs, compared with exact multiplication:

| Metric | Value |
|---|---|
| Error rate | 82.61% |
| Accurate outputs | 11,396 of 65,536 |
| MED (mean error distance) | 129.90 |
| MRED (mean relative error distance) | 0.0410 |
| NED (MED / 255²) | 0.0020 |
| Maximum error distance | 568 (at a=17, b=248) |
| Median error distance | 128 |

Sample outputs:

| a | b | Exact | Output | Error |
|---|---|---|---|---|
| 127 | 2 | 254 | 254 | 0 |
| 255 | 255 | 65025 | 64457 | −568 |
| 9 | 99 | 891 | 1179 | +288 |
| 237 | 140 | 33180 | 33412 | +232 |
| 45 | 101 | 4545 | 4801 | +256 |

A high error rate does not mean large errors. The errors are small compared with the output range (NED is 0.2%), but they are a large fraction of small products (for example 1 × 13 gives 21), which is why MRED is much higher than NED.

## Hardware results (OpenLane, sky130)

Both designs went through the same OpenLane flow with the same constraints.

| Parameter | Exact (Wallace tree) | Approximate | Change |
|---|---|---|---|
| Cell count | 315 | 244 | −22.5% |
| Core area (µm²) | 7,607 | 5,851 | −23.1% |
| Power (W) | 5.279 × 10⁻⁴ | 3.724 × 10⁻⁴ | −29.5% |
| Delay, slowest corner (ns) | 7.33 | 6.02 | −17.9% |
| Power-delay product (pJ) | 3.87 | 2.25 | −41.9% |
| MRED | 0 | 0.0410 | -- |

The approximate design's total standard-cell area at the floorplan stage is 2,377.28 µm² (244 cells).

**Timing:** the multiplier is combinational, so OpenLane times it with a virtual clock (10 ns period, 2 ns input and output delay, 0.25 ns uncertainty). Worst setup slack is −0.3028 ns for the approximate design and −1.5799 ns for the Wallace tree, both at the slowest corner (100 °C, 1.60 V). Both meet timing at the typical and fast corners. The delay values above are calculated from the setup slack (5.75 ns minus the slack, for a 10 ns period).

**Caveats**
- The area figures are floorplan-stage values (core area from the floorplan log), and they can change slightly after placement and routing.
- These are sky130 (130 nm) results, so the percentages will differ from the paper's 45 nm results.
- Power is the typical-corner figure from OpenLane with its default input activity.

## Repository structure

| File | Description |
|---|---|
| `apmul_flat.v` | Top-level `apmul` module with the compressor and full adder, written with a flat `p[63:0]` partial-product vector. Use this for synthesis and OpenLane. |
| `apmul_fixed.v` | The same design with a 2-D partial-product array (`p[i][j]`), used by the Python checker. |
| `apmul.v` | First version, with approximate compressors up to column 11. Kept for comparison (MRED 0.227). |
| `approx_mult.v` | Generated multiplier from `gen_mult.py` (column-compression generator). |
| `tb_approx_mult.v` | Exhaustive testbench for `approx_mult.v` (reads `expected.hex`). |
| `gen_mult.py` | Generates an N×N approximate multiplier (`python3 gen_mult.py N K`, where K is the number of approximate columns) and prints ER, MED, MRED and NED. `K=0` gives an exact multiplier. |
| `gen_fixed.py` | Generates `apmul_fixed.v` (approximate columns 0 to 7, exact columns 8 to 14). |
| `sim_generic.py` | Parses an explicit `fa`/`comp` netlist, checks column weights, and simulates all 65,536 inputs. |
| `sim_apmul.py` | The same check for the first version, `apmul.v`. |
| `config.json` | Minimal OpenLane 2 configuration. |
| `project_report.tex` | LaTeX source of the project report. |
| `getPDF.pdf` | The reference paper (include only if you are allowed to redistribute it). |

## How to run

**Simulate the Verilog** (Icarus Verilog):

```bash
python3 gen_mult.py 8 8          # writes approx_mult.v and expected.hex
iverilog -g2012 -o sim tb_approx_mult.v approx_mult.v
vvp sim                          # expect: PASS ... all 65536 inputs
```

**Check the top-level design with the Python model:**

```bash
python3 -I sim_generic.py apmul_fixed.v
```

This prints the structural check (column weights, unused or double-driven signals) and the accuracy metrics. Expected output: error rate 82.61%, MED 129.90, MRED 0.0410.

**Run the OpenLane flow:**

```bash
openlane config.json
```

The reports are in `runs/RUN_<timestamp>/`:
- Timing: `*-openroad-stapostpnr/summary.rpt` and the per-corner `max.rpt`
- Area and cell count: the "Cell type report" in the `*-openroad-floorplan` log, or `final/metrics.json`
- Power: `final/metrics.json` (`power__total`)

To get the exact-multiplier baseline, run the same flow on an exact Wallace tree multiplier with the same configuration.

## Limitations

- The multiplier is unsigned and 8×8 only.
- The final adder is a ripple-carry adder, which limits speed. A faster adder would shorten the critical path.
- Exact 4:2 compressors in the upper columns were not tried (full adders were used).
- No application-level test (such as image smoothing with MSSIM) was run.

## License

Choose a license for the repository (MIT is common for student projects) and add it here.

## Author

Pavin Krishna.A and Darshini.D, Department of Electronics and Communication Engineering, Indian Institute of Information Technology, Design and Manufacturing, Kurnool.
Guide: Prof. Rangu Babu.
