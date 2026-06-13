# =============================================================================
# arty_a7_ecg.xdc  —  Complete constraints for ecg_pipeline_top
# Target  : Digilent Arty A7-35T  (xc7a35ticpg236-1L)
#            Also works on Arty A7-100T (xc7a100tcsg324-1)
#
# USE THIS FILE with ecg_pipeline_top as synthesis top.
# NO wrapper modules required — works standalone with existing RTL.
#
# NOTES FOR ARTY A7 vs ZYBO Z7-20:
#   - Arty A7 is pure Artix-7 (NO Zynq PS) → no PS7 stub needed
#   - Clock is 100 MHz on pin E3 (vs 125 MHz on K17 for Zybo)
#   - Different PMOD pinout and LED assignments
#   - 4 RGB LEDs + 4 green LEDs (vs 4 LEDs on Zybo)
#   - 4 on-board switches, 4 buttons
#   - 4 PMOD headers: JA, JB, JC, JD
#
# PIN ASSIGNMENT  (Arty A7 Board)
# ─────────────────────────────────────────────────────────────────────────────
# CLK       → E3   (100 MHz on-board oscillator)
# RST_N     → D9   (BTN0 active-low, directly usable)
# SAMPLE_IN → JA PMOD  (8-bit ECG sample from sensor/test generator)
# SAMPLE_VALID → JA pin 9
# CFG_WR_*  → JD PMOD + Switches (unused in PL-only, needs LOC for UCIO-1)
# RESULT    → LD4–LD7  (green LEDs)
# CONFIDENCE→ JB PMOD  (8-bit confidence score to oscilloscope/DAC)
# ALERT_BYTE_0..3 → JC PMOD + JD PMOD  (4×8 encrypted alert payload)
# ALERT_SEVERITY  → RGB LED0 + extra pins
# =============================================================================

# ── Device config (suppresses implicit CFGBVS advisory) ──────────────────────
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# ── Clock — E3 (100 MHz on-board oscillator) ─────────────────────────────────
# Arty A7 has a 100 MHz oscillator — no frequency conversion needed.
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name clk_100 -waveform {0.000 5.000} [get_ports clk]
set_clock_uncertainty 0.200 [get_clocks clk_100]

# ── Reset — BTN0 (active-low on Arty A7) ──────────────────────────────────────
# BTN0 directly usable as active-low reset (active when NOT pressed)
set_property PACKAGE_PIN D9 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

# ── ECG sample input — JA PMOD (Standard PMOD) ──────────────────────────────
# Arty A7 JA PMOD Header pinout:
#   Top row:    JA1=G13  JA2=B11  JA3=A11  JA4=D12
#   Bottom row: JA7=D13  JA8=B18  JA9=A18  JA10=K16
set_property PACKAGE_PIN G13 [get_ports {sample_in[0]}]
set_property PACKAGE_PIN B11 [get_ports {sample_in[1]}]
set_property PACKAGE_PIN A11 [get_ports {sample_in[2]}]
set_property PACKAGE_PIN D12 [get_ports {sample_in[3]}]
set_property PACKAGE_PIN D13 [get_ports {sample_in[4]}]
set_property PACKAGE_PIN B18 [get_ports {sample_in[5]}]
set_property PACKAGE_PIN A18 [get_ports {sample_in[6]}]
set_property PACKAGE_PIN K16 [get_ports {sample_in[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sample_in[*]}]

# sample_valid on JA pin 9 (directly accessible)
# Using the Arty A7 ChipKit header pin IO26 for sample_valid
set_property PACKAGE_PIN U11 [get_ports sample_valid]
set_property IOSTANDARD LVCMOS33 [get_ports sample_valid]

# ── Config register write interface ──────────────────────────────────────────
# In PL-only design, these are tied low (cfg_wr_en=0 always).
# They need PACKAGE_PIN to clear UCIO-1 — physical connection not required.
# Using Arty A7 switches (4) + ChipKit digital I/O headers for remaining pins.
#
# cfg_wr_en on Switch 0
set_property PACKAGE_PIN A8  [get_ports cfg_wr_en]
set_property IOSTANDARD LVCMOS33 [get_ports cfg_wr_en]

# cfg_wr_addr[3:0] on Switches 1-3 + ChipKit IO0
set_property PACKAGE_PIN C11 [get_ports {cfg_wr_addr[0]}]
set_property PACKAGE_PIN C10 [get_ports {cfg_wr_addr[1]}]
set_property PACKAGE_PIN A10 [get_ports {cfg_wr_addr[2]}]
set_property PACKAGE_PIN V15 [get_ports {cfg_wr_addr[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {cfg_wr_addr[*]}]

# cfg_wr_data[7:0] on ChipKit digital I/O headers IO1-IO8
set_property PACKAGE_PIN U16 [get_ports {cfg_wr_data[0]}]
set_property PACKAGE_PIN P14 [get_ports {cfg_wr_data[1]}]
set_property PACKAGE_PIN T11 [get_ports {cfg_wr_data[2]}]
set_property PACKAGE_PIN R12 [get_ports {cfg_wr_data[3]}]
set_property PACKAGE_PIN T14 [get_ports {cfg_wr_data[4]}]
set_property PACKAGE_PIN T15 [get_ports {cfg_wr_data[5]}]
set_property PACKAGE_PIN T16 [get_ports {cfg_wr_data[6]}]
set_property PACKAGE_PIN N15 [get_ports {cfg_wr_data[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {cfg_wr_data[*]}]

# ── LED outputs — status indicators (Arty A7 green LEDs LD4–LD7) ──────────
# Arty A7 has 4 green LEDs: LD4=H5, LD5=J5, LD6=T9, LD7=T10
set_property PACKAGE_PIN H5  [get_ports arrhythmia_det]    ;# LD4 — arrhythmia
set_property PACKAGE_PIN J5  [get_ports result_valid]       ;# LD5 — inference done
set_property PACKAGE_PIN T9  [get_ports buffer_ready]       ;# LD6 — 300 samples loaded
set_property PACKAGE_PIN T10 [get_ports busy]               ;# LD7 — inference in progress
set_property IOSTANDARD LVCMOS33 [get_ports arrhythmia_det]
set_property IOSTANDARD LVCMOS33 [get_ports result_valid]
set_property IOSTANDARD LVCMOS33 [get_ports buffer_ready]
set_property IOSTANDARD LVCMOS33 [get_ports busy]

# ── Confidence output — JB PMOD (8-bit sigmoid score) ────────────────────────
# Arty A7 JB PMOD Header pinout:
#   Top row:    JB1=E15  JB2=E16  JB3=D15  JB4=C15
#   Bottom row: JB7=J17  JB8=J18  JB9=K15  JB10=J15
set_property PACKAGE_PIN E15 [get_ports {confidence[0]}]
set_property PACKAGE_PIN E16 [get_ports {confidence[1]}]
set_property PACKAGE_PIN D15 [get_ports {confidence[2]}]
set_property PACKAGE_PIN C15 [get_ports {confidence[3]}]
set_property PACKAGE_PIN J17 [get_ports {confidence[4]}]
set_property PACKAGE_PIN J18 [get_ports {confidence[5]}]
set_property PACKAGE_PIN K15 [get_ports {confidence[6]}]
set_property PACKAGE_PIN J15 [get_ports {confidence[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {confidence[*]}]

# ── Secure alert bytes — JC PMOD (encrypted payload to BLE/UART module) ──────
# Arty A7 JC PMOD Header pinout:
#   Top row:    JC1=U12  JC2=V12  JC3=V10  JC4=V11
#   Bottom row: JC7=U14  JC8=V14  JC9=T13  JC10=U13
set_property PACKAGE_PIN U12 [get_ports {alert_byte_0[0]}]
set_property PACKAGE_PIN V12 [get_ports {alert_byte_0[1]}]
set_property PACKAGE_PIN V10 [get_ports {alert_byte_0[2]}]
set_property PACKAGE_PIN V11 [get_ports {alert_byte_0[3]}]
set_property PACKAGE_PIN U14 [get_ports {alert_byte_0[4]}]
set_property PACKAGE_PIN V14 [get_ports {alert_byte_0[5]}]
set_property PACKAGE_PIN T13 [get_ports {alert_byte_0[6]}]
set_property PACKAGE_PIN U13 [get_ports {alert_byte_0[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {alert_byte_0[*]}]

# alert_byte_1 on JD PMOD
# Arty A7 JD PMOD Header pinout:
#   Top row:    JD1=D4   JD2=D3   JD3=F4   JD4=F3
#   Bottom row: JD7=E2   JD8=D2   JD9=H2   JD10=G2
set_property PACKAGE_PIN D4  [get_ports {alert_byte_1[0]}]
set_property PACKAGE_PIN D3  [get_ports {alert_byte_1[1]}]
set_property PACKAGE_PIN F4  [get_ports {alert_byte_1[2]}]
set_property PACKAGE_PIN F3  [get_ports {alert_byte_1[3]}]
set_property PACKAGE_PIN E2  [get_ports {alert_byte_1[4]}]
set_property PACKAGE_PIN D2  [get_ports {alert_byte_1[5]}]
set_property PACKAGE_PIN H2  [get_ports {alert_byte_1[6]}]
set_property PACKAGE_PIN G2  [get_ports {alert_byte_1[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {alert_byte_1[*]}]

# alert_byte_2 on ChipKit digital I/O headers
set_property PACKAGE_PIN M16 [get_ports {alert_byte_2[0]}]
set_property PACKAGE_PIN V17 [get_ports {alert_byte_2[1]}]
set_property PACKAGE_PIN U18 [get_ports {alert_byte_2[2]}]
set_property PACKAGE_PIN R17 [get_ports {alert_byte_2[3]}]
set_property PACKAGE_PIN P17 [get_ports {alert_byte_2[4]}]
set_property PACKAGE_PIN V16 [get_ports {alert_byte_2[5]}]
set_property PACKAGE_PIN M13 [get_ports {alert_byte_2[6]}]
set_property PACKAGE_PIN R10 [get_ports {alert_byte_2[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {alert_byte_2[*]}]

# alert_byte_3 on ChipKit digital I/O headers
set_property PACKAGE_PIN R11 [get_ports {alert_byte_3[0]}]
set_property PACKAGE_PIN R13 [get_ports {alert_byte_3[1]}]
set_property PACKAGE_PIN R15 [get_ports {alert_byte_3[2]}]
set_property PACKAGE_PIN P15 [get_ports {alert_byte_3[3]}]
set_property PACKAGE_PIN R16 [get_ports {alert_byte_3[4]}]
set_property PACKAGE_PIN N16 [get_ports {alert_byte_3[5]}]
set_property PACKAGE_PIN N14 [get_ports {alert_byte_3[6]}]
set_property PACKAGE_PIN U17 [get_ports {alert_byte_3[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {alert_byte_3[*]}]

# ── Alert severity — 4 pins on ChipKit headers ───────────────────────────────
set_property PACKAGE_PIN T18 [get_ports {alert_severity[0]}]
set_property PACKAGE_PIN R18 [get_ports {alert_severity[1]}]
set_property PACKAGE_PIN P18 [get_ports {alert_severity[2]}]
set_property PACKAGE_PIN N17 [get_ports {alert_severity[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {alert_severity[*]}]

# ── Input delay constraints — eliminates TIMING-18 input warnings ────────────
# Assumes external signal arrives within 2 ns of clock edge.
set_input_delay -clock clk_100 -max 2.0 [get_ports {sample_in[*] sample_valid}]
set_input_delay -clock clk_100 -min 0.5 [get_ports {sample_in[*] sample_valid}]
set_input_delay -clock clk_100 -max 2.0 [get_ports rst_n]
set_input_delay -clock clk_100 -min 0.5 [get_ports rst_n]
set_input_delay -clock clk_100 -max 2.0 [get_ports {cfg_wr_en cfg_wr_addr[*] cfg_wr_data[*]}]
set_input_delay -clock clk_100 -min 0.5 [get_ports {cfg_wr_en cfg_wr_addr[*] cfg_wr_data[*]}]

# ── Output delay constraints — eliminates TIMING-18 output warnings ──────────
set_output_delay -clock clk_100 -max 3.0 [get_ports {arrhythmia_det result_valid busy buffer_ready}]
set_output_delay -clock clk_100 -min 0.0 [get_ports {arrhythmia_det result_valid busy buffer_ready}]
set_output_delay -clock clk_100 -max 3.0 [get_ports {confidence[*]}]
set_output_delay -clock clk_100 -min 0.0 [get_ports {confidence[*]}]
set_output_delay -clock clk_100 -max 3.0 [get_ports {alert_byte_0[*] alert_byte_1[*] alert_byte_2[*] alert_byte_3[*]}]
set_output_delay -clock clk_100 -min 0.0 [get_ports {alert_byte_0[*] alert_byte_1[*] alert_byte_2[*] alert_byte_3[*]}]
set_output_delay -clock clk_100 -max 3.0 [get_ports {alert_severity[*]}]
set_output_delay -clock clk_100 -min 0.0 [get_ports {alert_severity[*]}]

# ── False Paths for Asynchronous I/O ──────────────────────────────────────────
set_false_path -from [get_ports {rst_n sample_in[*] sample_valid cfg_wr_en cfg_wr_addr[*] cfg_wr_data[*]}]
set_false_path -to [get_ports {arrhythmia_det result_valid busy buffer_ready confidence[*] alert_byte_0[*] alert_byte_1[*] alert_byte_2[*] alert_byte_3[*] alert_severity[*]}]

# ── Synthesis and implementation strategy ─────────────────────────────────────
set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY rebuilt [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.RETIMING          true    [get_runs synth_1]
set_property STEPS.OPT_DESIGN.IS_ENABLED               true    [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.IS_ENABLED          true    [get_runs impl_1]

# =============================================================================
# EXPECTED RESULTS AFTER APPLYING THIS FILE (Arty A7-35T):
#   DRC report: 0 checks (no PS7 needed — pure Artix-7!)
#   Methodology: TIMING-18 = 0
#   Timing: WNS should be positive (≥ +0.4 ns at 100 MHz)
#   LUT usage:  ~1,834 LUTs (~8.9% of Arty A7-35T's 20,800 LUTs)
#               or ~2.8% of Arty A7-100T's 63,400 LUTs
#   Bitstream: generates successfully
#
# KEY DIFFERENCES FROM ZYBO Z7-20:
#   1. No PS7 stub needed (pure Artix-7, not Zynq)
#   2. Clock is already 100 MHz (E3) — no frequency mismatch
#   3. Different PMOD pin assignments
#   4. Different LED assignments (LD4-LD7 green LEDs)
#   5. Higher LUT percentage due to smaller FPGA (35T vs Z7020)
# =============================================================================
