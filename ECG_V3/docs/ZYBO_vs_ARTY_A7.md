# Zybo Z7-20 vs Arty A7 — Board Comparison for ECG CNN Accelerator

## Board Overview

| Feature | Zybo Z7-20 | Arty A7-35T | Arty A7-100T |
|---------|-----------|-------------|--------------|
| **FPGA Chip** | XC7Z020CLG400-1 | XC7A35TICPG236-1L | XC7A100TCSG324-1 |
| **FPGA Family** | Zynq-7000 (ARM + FPGA) | Artix-7 (FPGA only) | Artix-7 (FPGA only) |
| **LUTs** | 53,200 | 20,800 | 63,400 |
| **Flip-Flops** | 106,400 | 41,600 | 126,800 |
| **BRAM (36Kb)** | 140 | 50 | 135 |
| **DSP48E1** | 220 | 90 | 240 |
| **Has ARM CPU** | Yes (Dual Cortex-A9) | No | No |
| **Clock** | 125 MHz (PL) | 100 MHz | 100 MHz |
| **Clock Pin** | K17 | E3 | E3 |
| **LEDs** | 4 (LD0-LD3) | 4 Green (LD4-LD7) + 4 RGB | 4 Green + 4 RGB |
| **Buttons** | 4 (BTN0-BTN3) | 4 (BTN0-BTN3) | 4 (BTN0-BTN3) |
| **Switches** | 4 (SW0-SW3) | 4 (SW0-SW3) | 4 (SW0-SW3) |
| **PMOD Headers** | JA, JB, JC, JD | JA, JB, JC, JD | JA, JB, JC, JD |
| **USB-UART** | Yes | Yes | Yes |
| **Price (approx)** | ~$299 | ~$129 | ~$249 |

---

## What Changed in the Port

### 1. Constraints File (XDC)

| Item | Zybo Z7-20 | Arty A7 | Reason |
|------|-----------|---------|--------|
| Clock pin | K17 | E3 | Different board layout |
| Clock frequency | 125 MHz (constrained to 100) | 100 MHz (native) | Arty A7 has 100 MHz osc |
| Reset pin | K18 (BTN0) | D9 (BTN0) | Different pin package |
| LED pins | M14, M15, G14, D18 | H5, J5, T9, T10 | Different LED locations |
| PMOD JA pins | N15,L14,K16,K14,... | G13,B11,A11,D12,... | Different package pins |
| PMOD JB pins | V8,W8,U7,V7,... | E15,E16,D15,C15,... | Different package pins |
| PMOD JC pins | AB1,Y4,AB2,AA4,... | U12,V12,V10,V11,... | Different package pins |
| PMOD JD pins | V15,W17,W16,V18,... | D4,D3,F4,F3,... | Different package pins |
| PS7 stub | Required (ZPS7-1 DRC) | NOT needed | No Zynq PS on Artix-7! |
| CFGBVS | VCCO / 3.3V | VCCO / 3.3V | Same |

### 2. TCL Project Script

| Item | Zybo Z7-20 | Arty A7 |
|------|-----------|---------|
| Part number | `xc7z020clg400-1` | `xc7a35ticpg236-1L` |
| Project name | `ecg_cnn_accelerator` | `ecg_cnn_arty_a7` |
| Constraint file | `ecg_constr.xdc` | `arty_a7_ecg.xdc` |

### 3. RTL Code

**No changes required.** The design uses:
- ✅ Standard LUTs and flip-flops only
- ✅ No BRAM inference
- ✅ No DSP48 inference
- ✅ No Zynq PS primitives (PS7 was only a stub in the original)
- ✅ Single clock domain (100 MHz)
- ✅ Generic Xilinx 7-series compatible code

---

## Resource Utilization Comparison

| Resource | Zybo Z7-20 Usage | Arty A7-35T Usage | Arty A7-100T Usage |
|----------|------------------|--------------------|--------------------|
| LUTs | ~1,834 / 53,200 (**3.4%**) | ~1,834 / 20,800 (**8.8%**) | ~1,834 / 63,400 (**2.9%**) |
| FFs | ~946 / 106,400 (**0.9%**) | ~946 / 41,600 (**2.3%**) | ~946 / 126,800 (**0.7%**) |
| BRAM | 0 | 0 | 0 |
| DSP | 0 | 0 | 0 |
| BUFG | 1 | 1 | 1 |

> The design easily fits on all three boards with plenty of room for expansion.

---

## Advantages of Arty A7 Over Zybo Z7-20

1. **No PS7 headaches** — Pure Artix-7, so no ZPS7-1 DRC warnings
2. **Simpler design flow** — No need for PS configuration or Block Design
3. **Lower cost** — Arty A7-35T is ~$170 cheaper than Zybo Z7-20
4. **Exact 100 MHz clock** — No need to overconstrain a 125 MHz oscillator
5. **Clean DRC** — 0 violations expected (vs 1 on Zybo without PS7 stub)
6. **More PMOD headers** — Arty A7 has easily accessible PMOD + ChipKit headers

## When Would You Prefer Zybo Z7-20?

1. **Need ARM CPU** — For software processing alongside FPGA acceleration
2. **AXI interfaces** — When connecting FPGA logic to PS via AXI
3. **Linux/RTOS** — Running embedded Linux with FPGA co-processing
4. **More resources** — Zybo Z7-20 has 2.5x more LUTs than Arty A7-35T

---

## Pin Mapping Side-by-Side

### Clock & Reset
| Signal | Zybo Z7-20 | Arty A7 |
|--------|-----------|---------|
| clk | K17 | E3 |
| rst_n | K18 | D9 |

### LEDs (Status Outputs)
| Signal | Zybo Z7-20 | Arty A7 |
|--------|-----------|---------|
| arrhythmia_det | M14 (LD0) | H5 (LD4) |
| result_valid | M15 (LD1) | J5 (LD5) |
| buffer_ready | G14 (LD2) | T9 (LD6) |
| busy | D18 (LD3) | T10 (LD7) |

### ECG Input (PMOD JA)
| Signal | Zybo Z7-20 | Arty A7 |
|--------|-----------|---------|
| sample_in[0] | N15 | G13 |
| sample_in[1] | L14 | B11 |
| sample_in[2] | K16 | A11 |
| sample_in[3] | K14 | D12 |
| sample_in[4] | N16 | D13 |
| sample_in[5] | L15 | B18 |
| sample_in[6] | J16 | A18 |
| sample_in[7] | K14 | K16 |
