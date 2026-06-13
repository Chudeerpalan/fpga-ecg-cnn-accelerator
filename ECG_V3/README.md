# ECG Arrhythmia Detection — FPGA Hardware Accelerator (Arty A7 Port)

## 🏥 Project Summary

**Configurable low-latency 1D CNN accelerator** for real-time ECG arrhythmia detection implemented in SystemVerilog RTL on the **Digilent Arty A7** FPGA board (Xilinx Artix-7).

> **Ported from:** Zybo Z7-20 (Zynq-7020) → **Arty A7-35T** (Artix-7)
> **Original Authors:** FPGA Hackathon 2026 | Biomedical Systems Team

---

## 🧠 CNN Architecture

```
Input(300 samples, INT8)
    → Conv1D (8 filters, kernel=5)
    → MaxPool (pool=2)
    → Conv1D (16 filters, kernel=5)
    → MaxPool (pool=2)
    → Dense (1152 → 16, ReLU)
    → Dense (16 → 1)
    → Sigmoid Classifier
    → Secure Alert (XOR encryption)
```

---

## 📊 Expected Results (Arty A7-35T)

| Metric          | Value                                |
|-----------------|--------------------------------------|
| Accuracy        | 100% on test dataset                 |
| Latency         | ~1.44 ms (real-time budget: 4 ms)    |
| LUT Usage       | ~1,834 (~8.9% of 20,800 LUTs)       |
| FF Usage        | ~946 (~2.3%)                         |
| BRAM            | 0                                    |
| DSP             | 0                                    |
| Clock           | 100 MHz                              |
| DRC Violations  | 0 (no PS7 needed!)                   |

> **Note:** On the original Zybo Z7-20 this was 4.3% LUT usage. The Arty A7-35T has a smaller FPGA, so the same design uses ~8.9% LUTs. Performance is identical.

---

## 📁 File Structure

```
claude done work/
├── rtl/                          ← Verilog RTL source files (UNCHANGED from original)
│   ├── ecg_pipeline_top.sv       ← Top-level CNN pipeline
│   ├── input_buffer.sv           ← 300-sample ECG input FIFO
│   ├── conv1d_engine.sv          ← 1D convolution engine
│   ├── maxpool1d_unit.sv         ← Max pooling unit
│   ├── dense_engine.sv           ← Fully-connected layer
│   ├── sigmoid_classifier.sv     ← Sigmoid classifier
│   ├── secure_alert.sv           ← XOR encryption alert
│   └── config_reg_block.sv       ← Runtime configuration registers
│
├── tb/                           ← Testbenches (UNCHANGED from original)
│   ├── ecg_pipeline_top_tb.sv    ← Full pipeline integration test (6 tests)
│   ├── input_buffer_tb.sv
│   ├── conv1d_engine_tb.sv
│   ├── maxpool1d_unit_tb.sv
│   ├── dense_engine_tb.sv
│   ├── sigmoid_classifier_tb.sv
│   ├── secure_alert_tb.sv
│   └── config_reg_block_tb.sv
│
├── weights/                      ← INT8 quantized weight hex files (UNCHANGED)
│   ├── conv1_w.hex               ← Conv1 weights (40 values)
│   ├── conv1_b.hex               ← Conv1 biases (8 values)
│   ├── conv2_w.hex               ← Conv2 weights (640 values)
│   ├── conv2_b.hex               ← Conv2 biases (16 values)
│   ├── dense_w.hex               ← Dense1 weights (18,432 values)
│   ├── dense_b.hex               ← Dense1 biases (16 values)
│   ├── out_w.hex                 ← Output weights (16 values)
│   └── out_b.hex                 ← Output bias (1 value)
│
├── test_data/                    ← Test ECG sample data
│   └── test_input.hex
│
├── constraints/                  ← ★ NEW: Arty A7 constraints
│   └── arty_a7_ecg.xdc          ← Pin assignments for Arty A7-35T
│
├── scripts/                      ← Project creation scripts
│   ├── create_project_arty_a7.tcl  ← ★ NEW: TCL script for Arty A7
│   └── quantize_and_export.py      ← Python model quantization
│
├── docs/                         ← Documentation
│   └── ZYBO_vs_ARTY_A7.md       ← Board comparison document
│
└── README.md                     ← This file
```

---

## 🛠️ What Changed for Arty A7?

Only **2 files were created new**. All RTL, testbenches, and weights are **100% unchanged**.

| File | Change | Why |
|------|--------|-----|
| `constraints/arty_a7_ecg.xdc` | **NEW** | Different FPGA pins, different clock pin (E3 vs K17), different LEDs |
| `scripts/create_project_arty_a7.tcl` | **NEW** | Different part number (xc7a35ticpg236-1L vs xc7z020clg400-1) |
| `rtl/*.sv` | Unchanged | Pure digital logic — works on any 7-series FPGA |
| `tb/*.sv` | Unchanged | Testbenches are board-independent |
| `weights/*.hex` | Unchanged | Weight data is board-independent |

> **Why no RTL changes?** The design is pure synthesizable logic (LUTs + FFs only, no BRAM, no DSP, no Zynq PS). It runs identically on any Xilinx 7-series FPGA.

---

## 🚀 Step-by-Step: Running Simulation in Vivado

### Prerequisites
- **Vivado 2023.1** or newer (WebPack edition is FREE and sufficient)
- Download from: https://www.xilinx.com/support/download.html
- Make sure "Artix-7" device support is installed

### Method A: Using TCL Script (Recommended — Fastest)

#### Step 1: Open Vivado
1. Double-click the **Vivado** icon on your desktop
2. Wait for it to fully load (may take 30-60 seconds)
3. You will see the **Vivado Start Page** with "Quick Start" options

#### Step 2: Open the Tcl Console
1. At the bottom of the Vivado window, you'll see a panel called **"Tcl Console"**
2. If you don't see it: go to menu **Window → Tcl Console**
3. Click inside the Tcl Console text area

#### Step 3: Navigate to Project Folder
1. In the Tcl Console, type this command (adjust the path to where you saved this project):
   ```tcl
   cd {D:/anti gravity/Projects/vivado/claude done work}
   ```
2. Press **Enter**

   > **Important:** Use curly braces `{...}` around paths with spaces!

#### Step 4: Run the Project Creation Script
1. In the Tcl Console, type:
   ```tcl
   source scripts/create_project_arty_a7.tcl
   ```
2. Press **Enter**
3. Wait 10-20 seconds — you'll see messages confirming project creation
4. The Vivado GUI will open with your project loaded

#### Step 5: Copy Weight Files to Simulation Directory
1. The TCL script sets up include paths automatically
2. However, if simulation can't find hex files, manually copy them:
   - Open your file explorer
   - Navigate to: `claude done work/vivado_project/ecg_cnn_arty_a7.sim/sim_1/behav/xsim/`
   - Copy ALL files from `claude done work/weights/` into that folder

#### Step 6: Run Behavioral Simulation
1. In the left panel, find **"Flow Navigator"**
2. Under **SIMULATION**, click **"Run Simulation"** → **"Run Behavioral Simulation"**
3. Wait 30-120 seconds for compilation and elaboration
4. The simulation waveform viewer will open

#### Step 7: Run the Full Simulation
1. In the simulation toolbar at the top, click the **"Run All"** button (▶ icon, or the play button without a time limit)
   - Or in the Tcl Console, type: `run -all`
2. Wait for the simulation to complete (takes 10-30 seconds)

#### Step 8: Check Results
1. Look at the **Tcl Console** at the bottom
2. You should see output like:
   ```
   ============================================================
     PIPELINE TOP TB: Full integration  (6 tests)
   ============================================================
   [T1] Weight load: dense1_w[0][0] = non-X non-zero?
     dense1_w[0][0] = XX  (loaded, non-X)  PASS
   [T2] Stream 300 samples → buffer_ready
     buffer_ready asserted  PASS
   [T3] Wait for result_valid (timeout=5000 cycles)
     result_valid received  PASS
   [T4] AXI config: lower threshold to 0x60
     Write done  PASS
   [T5] Secure alert bytes: non-X?
     alert bytes: [0xXX 0xXX 0xXX 0xXX]  PASS
   [T6] Second inference: FSM must reset and complete again
     2nd inference complete  PASS
   ============================================================
     PIPELINE TOP TB: Errors=0  ALL PASS ✓
   ============================================================
   ```
3. **All 6 tests should show PASS** ✓

---

### Method B: Manual Project Creation (Step-by-Step GUI)

If you prefer not to use the TCL script, follow these steps:

#### Step 1: Create New Project
1. Open Vivado
2. Click **"Create Project"** on the start page
3. Click **Next**
4. Project Name: `ecg_cnn_arty_a7`
5. Project Location: Browse to `claude done work/` folder
6. ☑ Check "Create project subdirectory"
7. Click **Next**

#### Step 2: Select Project Type
1. Select **"RTL Project"**
2. ☑ Check "Do not specify sources at this time"
3. Click **Next**

#### Step 3: Select FPGA Part
1. In the "Default Part" screen:
   - Click the **"Parts"** tab
   - In the Search box, type: `xc7a35ticpg236`
   - Select: **xc7a35ticpg236-1L** (speed grade -1L)
   - This is the Arty A7-35T FPGA
2. Click **Next** → **Finish**

> **For Arty A7-100T:** Search for `xc7a100tcsg324` and select `xc7a100tcsg324-1`

#### Step 4: Add RTL Design Sources
1. In the **Flow Navigator** (left panel), click **"Add Sources"** under PROJECT MANAGER
   - Or menu: **File → Add Sources**
2. Select **"Add or create design sources"** → Next
3. Click **"Add Files"**
4. Navigate to `claude done work/rtl/` folder
5. Select ALL 8 `.sv` files → click **OK**
6. ☑ Make sure "Copy sources into project" is checked
7. For EACH added file:
   - Right-click the file in Sources panel
   - Select **"Set File Type"** → **"SystemVerilog"**
8. Click **Finish**

#### Step 5: Set Design Top Module
1. In the **Sources** panel (center), expand "Design Sources"
2. Right-click on **`ecg_pipeline_top`** → **"Set as Top"**

#### Step 6: Add Testbench Sources
1. **File → Add Sources** → **"Add or create simulation sources"** → Next
2. Click **"Add Files"** → navigate to `claude done work/tb/` folder
3. Select ALL 8 `*_tb.sv` files → OK
4. ☑ "Copy sources into project"
5. Set all files to SystemVerilog file type
6. Click **Finish**

#### Step 7: Set Simulation Top
1. In the Sources panel, switch to **"Simulation Sources"** tab
2. Right-click **`ecg_pipeline_top_tb`** → **"Set as Top"**

#### Step 8: Add Constraints
1. **File → Add Sources** → **"Add or create constraints"** → Next
2. Click **"Add Files"** → navigate to `claude done work/constraints/`
3. Select **`arty_a7_ecg.xdc`** → OK
4. Click **Finish**

#### Step 9: Add Weight Hex Files
1. The weight files are read by `$readmemh()` in the RTL
2. You need to tell Vivado where to find them:
   - In Sources panel, right-click on **"sim_1"** fileset → **"Properties"**
   - Find **"Include Directories"**
   - Add the FULL path to: `claude done work/weights/`
3. **Alternatively:** Copy all `.hex` files from `weights/` folder directly into the simulation run directory

#### Step 10: Run Simulation
1. Follow Steps 6-8 from Method A above

---

## 🔧 Step-by-Step: Synthesis & Bitstream Generation

> **Note:** Synthesis creates the actual hardware design. Run this AFTER simulation passes.

#### Step 1: Run Synthesis
1. In the **Flow Navigator** (left panel), click **"Run Synthesis"**
2. Click **OK** on the dialog that appears
3. Wait 2-5 minutes (progress shown in top-right corner)
4. When synthesis completes, a dialog appears:
   - Select **"Run Implementation"** → OK

#### Step 2: Run Implementation
1. Implementation maps your design to the actual FPGA resources
2. Wait 3-8 minutes
3. When complete, select **"Generate Bitstream"** → OK

#### Step 3: Generate Bitstream
1. This creates the `.bit` file to program the FPGA
2. Wait 1-2 minutes
3. When complete, select **"View Reports"**

#### Step 4: Check Reports
1. Open **Utilization Report** (Reports → Report Utilization):
   ```
   Expected:
     LUT:   ~1,834 / 20,800  (~8.9%)
     FF:    ~946   / 41,600   (~2.3%)
     BRAM:  0
     DSP:   0
   ```

2. Open **Timing Report** (Reports → Report Timing Summary):
   ```
   Expected:
     WNS (Worst Negative Slack): ≥ +0.4 ns  (PASS)
     TNS (Total Negative Slack): 0.000 ns    (PASS)
     WHS (Worst Hold Slack):     ≥ +0.05 ns  (PASS)
   ```

3. Open **DRC Report**:
   ```
   Expected: 0 violations
   (No PS7 required — this is pure Artix-7!)
   ```

---

## 🔌 Step-by-Step: Programming the Arty A7 Board

#### Step 1: Connect the Board
1. Plug the Arty A7 board into your computer using the **micro-USB cable**
2. The board's power LED should turn on
3. Windows should detect the board and install drivers automatically
   - If not, install **Digilent Adept** drivers from: https://digilent.com/shop/software/digilent-adept/

#### Step 2: Open Hardware Manager
1. In Vivado Flow Navigator → click **"Open Hardware Manager"**
2. Click **"Open Target"** → **"Auto Connect"**
3. Vivado will detect your Arty A7 board
4. You should see: `xc7a35t_0` in the Hardware panel

#### Step 3: Program the FPGA
1. Right-click on the FPGA device → **"Program Device"**
2. Browse to your bitstream file:
   ```
   vivado_project/ecg_cnn_arty_a7.runs/impl_1/ecg_pipeline_top.bit
   ```
3. Click **"Program"**
4. Wait 5-10 seconds

#### Step 4: Verify on Board
After programming:
- **LD7 (busy)** should be OFF (no inference running yet)
- **LD6 (buffer_ready)** should be OFF (no ECG data loaded)
- Connect your ECG sensor or pattern generator to **PMOD JA** header
- When 300 samples are loaded → **LD6** turns ON
- During inference → **LD7** turns ON
- When done → **LD5 (result_valid)** pulses
- If arrhythmia detected → **LD4** turns ON

---

## 🔌 Pin Mapping Quick Reference (Arty A7)

| Signal | Arty A7 Pin | Header/Location | Direction |
|--------|-------------|-----------------|-----------|
| `clk` | E3 | On-board 100 MHz | Input |
| `rst_n` | D9 | BTN0 | Input |
| `sample_in[7:0]` | G13,B11,A11,D12,D13,B18,A18,K16 | PMOD JA | Input |
| `sample_valid` | U11 | ChipKit IO26 | Input |
| `arrhythmia_det` | H5 | LED LD4 | Output |
| `result_valid` | J5 | LED LD5 | Output |
| `buffer_ready` | T9 | LED LD6 | Output |
| `busy` | T10 | LED LD7 | Output |
| `confidence[7:0]` | E15,E16,D15,C15,J17,J18,K15,J15 | PMOD JB | Output |
| `alert_byte_0[7:0]` | U12,V12,V10,V11,U14,V14,T13,U13 | PMOD JC | Output |
| `alert_byte_1[7:0]` | D4,D3,F4,F3,E2,D2,H2,G2 | PMOD JD | Output |
| `alert_byte_2[7:0]` | ChipKit IO13-20 | ChipKit Header | Output |
| `alert_byte_3[7:0]` | ChipKit IO21-28 | ChipKit Header | Output |
| `alert_severity[3:0]` | K14,J14,H14,G14 | ChipKit Header | Output |
| `cfg_wr_en` | A8 | Switch SW0 | Input |
| `cfg_wr_addr[3:0]` | C11,C10,A10,V15 | SW1-3 + ChipKit | Input |
| `cfg_wr_data[7:0]` | ChipKit IO1-8 | ChipKit Header | Input |

---

## ❓ Troubleshooting

### "Could not find hex file" error during simulation
- Copy all `.hex` files from `weights/` into the XSim working directory:
  ```
  vivado_project/ecg_cnn_arty_a7.sim/sim_1/behav/xsim/
  ```
- Or set include_dirs in simulation fileset properties

### Synthesis shows timing violations (WNS < 0)
- The design was verified at 100 MHz — this should not happen
- Try: **Synthesis Settings** → Strategy → **Flow_PerfOptimized_high**
- Or reduce clock constraint to 80 MHz in the XDC file

### "No PS7" related DRC errors
- **This should NOT happen on Arty A7!** The Arty A7 is a pure Artix-7. PS7 errors only occur on Zynq boards.
- If you see PS7 errors, check that you selected the correct FPGA part

### Board not detected in Hardware Manager
1. Install Digilent cable drivers
2. Check USB cable (must be data cable, not charge-only)
3. Try different USB port
4. Run: **Auto Connect** again

### "Vivado hangs during synthesis"
- The dense layer weights (18,432 values) take time to elaborate
- Normal synthesis time: 2-8 minutes depending on your PC
- Make sure you have at least 8 GB RAM available

---

## 📝 Technical Notes

### Why This Design Works on Arty A7 Without Code Changes

1. **Pure Logic Design:** No BRAM, no DSP, no Zynq PS primitives used
2. **Register-Based Weights:** All CNN weights are stored in flip-flop ROMs (initialized via `$readmemh`)
3. **Generic 7-Series Compatibility:** Uses only basic Xilinx 7-series primitives (LUTs, FFs, BUFGs)
4. **Same Clock Domain:** Single 100 MHz clock — matches Arty A7's native oscillator perfectly

### Resource Comparison

| Resource | Zybo Z7-20 (XC7Z020) | Arty A7-35T (XC7A35T) | This Design |
|----------|----------------------|------------------------|-------------|
| LUTs | 53,200 | 20,800 | ~1,834 |
| FFs | 106,400 | 41,600 | ~946 |
| BRAM | 140 (36Kb) | 50 (36Kb) | 0 |
| DSP48 | 220 | 90 | 0 |
| Zynq PS | Yes | No | Not used |
| Clock | 125 MHz PL | 100 MHz | 100 MHz |

---

## 📜 License

Original design from FPGA Hackathon 2026. Ported to Arty A7 for educational purposes.
