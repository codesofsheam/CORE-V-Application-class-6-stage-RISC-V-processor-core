# CVA6 RISC-V CPU Core: ASIC Implementation (RTL-to-GDS Implementation Across 7nm and 45nm Technologies)

## Overview

This project explores the RTL-to-GDSII implementation of the OpenHW CVA6 64-bit RISC-V processor using Cadence EDA tools across two different technology platforms the ASAP7 7nm predictive PDK and the GPDK45 45nm generic PDK.

The primary objective is to investigate the ASIC implementation flow of a complex RISC-V processor, from RTL synthesis to physical design and layout implementation, while examining technology-dependent implementation characteristics.

For the ASAP7 7nm platform, a total of 17 synthesis experiments were conducted using Cadence Genus. These experiments investigated different process corners, threshold-voltage library configurations, synthesis optimization strategies, and clock constraints to evaluate their effects on power, performance, and area (PPA).

The project also involves physical implementation using Cadence Innovus, exploring the transformation of the synthesized processor design into a physical layout across the two technology platforms.

## Architecture

### CVA6 RISC-V Processor

CVA6 is an open-source, 64-bit RISC-V application-class processor developed by the OpenHW Group.

The processor consists of interconnected functional units responsible for instruction execution, memory access, control, and data processing.

details
summaryProcessor Architecturesummary

![CVA6 Architecture](docs/ariane_overview.drawio.png)

Block-level architecture of the CVA6 RISC-V processor.

details

## Design Features
### Processor Configuration

- 64-bit CVA6 application-class RISC-V processor (RV64).
- Six-stage processor pipeline.
- Configured using cv64a6_imafdc_sv39_wb_config_pkg.sv.
- Integer, multiplication/division, atomic, single-precision floating-point, double-precision floating-point, and compressed instruction extensions (IMAFDC).
- Bit-manipulation (B) extension enabled.



## Process Nodes

## 1. GPDK45 45nm Generic PDK

The CVA6 processor was also explored using the GPDK45 45nm generic technology platform to investigate the ASIC implementation process using a different standard-cell library.


### Experimental Results

| Exp. | Library |  Threshold Voltage | Optimization Effort | Clock (ps) | Data Path (ps) | Slack (ps) | Area (mm²) | Power (mW) | Total Instances (Million) |
|:---:|:---:|:---|:---:|---:|---:|---:|---:|---:|---:|
| 01 | Slow_lib | LVT  | High | 2500 | 3970 | -1486 | 8.306286 | 132.7600 | 1.504487 |
| 02 | Slow_lib | LVT | High | 3000 | 3896 | -959 | 7.982984 | 87.6925 | 1.445209 |
| 03 | Slow_lib | LVT  | High | 4000 | 3914 | 0 | 6.815411 | 64.9282 | 1.324855 |
| 04 | Slow_lib | LVT| High | 5000 | 4922 | 0 | 6.347827 | 47.5401 | 1.280688 |
| 05 | Slow_lib | LVT | High | 6000 | 5818 | 0 | 6.208718 | 34.5924 | 1.226336 |
| 06 | Slow_lib | LVT  | High | 8000 | 7923 | 0 | 6.009626 | 24.8812 | 1.168089 |

### Experimental Analysis

**From the 4000 ps to 8000 ps experiments:**

- **11.82%** reduction in cell area.
- **61.67%** reduction in power consumption.
- **11.83%** reduction in total instance count.

**Common Observations:**

- Negative slack was observed at 2500 ps and 3000 ps clock constraints.
- Zero reported slack was achieved from 4000 ps onward.
- Cell area, power consumption, and instance count consistently decreased as the clock period increased from 4000 ps to 8000 ps.
- The lowest reported power consumption was **24.88 mW**, at an 8000 ps clock constraint.

# Layout View


## GPDK45 45nm Implementation

### Floorplan and Physical Design

 Floorplan  Cell Placement 
------
 ![GPDK45 Floorplan](docsgpdk45_floorplan.png)  ![GPDK45 Placement](docsgpdk45_placement.png) 

### Routed Layout

![GPDK45 Routed Layout](docsgpdk45_routed_layout.png)

---

### 2. ASAP7 7nm Predictive PDK

The CVA6 processor was synthesized using the ASAP7 7nm predictive technology platform to investigate synthesis behavior under different library and optimization configurations.


## ASAP7 7nm Synthesis Experiments

A total of **17 synthesis experiments** were conducted on the CVA6 RISC-V processor using the ASAP7 7nm predictive PDK and Cadence Genus. The experiments explored different process corners, threshold-voltage library configurations, synthesis optimization strategies, and clock constraints.

### Experimental Results

| Exp. | Corner | Library Configuration | Optimization Strategy | Clock (ps) | Data Path (ps) | Slack (ps)| Area (mm²)| Power (mW)| Total Instances (Million) |
|:---:|:---:|:---|:---|---:|---:|---:|---:|---:|---:|
| 01 | TT | SLVT + LVT | Synth Opt | 400 | 771 | -388 | 5.012 | 254 | 1.305438 |
| 02 | FF | SLVT | Synth Opt | 400 | 607 | -227 | 7.558 | 3803 | 2.193586 |
| 03 | FF | SLVT | Synth Opt + Power Opts | 740 | 719 | 0 | 4.551 | 168 | 1.215627 |
| 04 | FF | SLVT | No Opt (Default) | 740 | 715 | 0 | 7.017 | 1943 | 1.997479 |
| 05 | TT | SLVT + LVT | Synth Opt | 780 | 678 | -64 | 4.677 | 119 | 1.193255 |
| 06 | TT | SLVT + LVT | Synth Opt | 788 | 677 | -57 | 4.650 | 117 | 1.188816 |
| 07 | FF | SLVT + LVT | Synth Opt | 855 | 834 | 0 | 4.614 | 121 | 1.173498 |
| 08 | FF | SLVT + LVT | Synth Opt | 860 | 840 | 0 | 4.777 | 133 | 1.172440 |
| 09 | FF | SLVT + LVT | Synth Opt + Power Opts | 860 | 838 | 0 | 4.781 | 102 | 1.172440 |
| 10 | SS | SLVT + LVT | Synth Opt + Power Opts | 1000 | 939 | -149 | 4.727 | 105 | 1.250508 |
| 11 | SS | SLVT + LVT | Synth Opt | 1000 | 924 | -134 | 4.758 | 206 | 1.198366 |
| 12 | SS | SLVT + LVT | Synth Opt | 1200 | 960 | -10 | 4.640 | 178 | 1.170888 |
| 13 | SS | SLVT + LVT | Synth Opt + Power Opts | 1300 | 1284 | -17 | 4.554 | 62 | 1.198095 |
| 14 | SS | SLVT + LVT | Synth Opt | 1400 | 1367 | 0 | 4.608 | 169 | 1.157367 |
| 15 | SS | SLVT + LVT | Synth Opt + Power Opts | 2000 | 1964 | 0 | 4.700 | 45 | 1.186105 |
| 16 | SS | SLVT + LVT | Synth Opt + Power Opts | 4000 | 3190 | 0 | 4.649 | 34 | 1.172091 |
| 17 | SS | SLVT + LVT | Synth Opt | 10000 | 7837 | 2128 | 4.758 | 159 | 1.146814 |



### Experimental Analysis

**Comparison of matched synthesis experiments:**

- **91.35%** reduction in reported power (Exp. 03 vs. 04, FF corner, 740 ps).
- **49.03%** reduction in reported power (Exp. 10 vs. 11, SS corner, 1000 ps).
- **23.31%** reduction in reported power with only **0.08%** area increase (Exp. 08 vs. 09, FF corner, 860 ps).

**Overall Observations:**

- **17** synthesis experiments across TT, FF, and SS corners.
- Lowest reported area: **4.551** (Exp. 03).
- Lowest reported power: **34** (Exp. 16).
- Lowest instance count: **1.147 million** (Exp. 17).
- Power-aware optimization showed varying area, power, and timing trade-offs across configurations.


## ASAP7 7nm Implementation

### Floorplan and Physical Design

 Floorplan  Cell Placement 
------
 ![ASAP7 Floorplan](docsasap7_floorplan.png)  ![ASAP7 Placement](docsasap7_placement.png) 

### Routed Layout

![ASAP7 Routed Layout](docsasap7_routed_layout.png)


# Results


## GPDK45 45nm Reports

### Post-Synthesis Reports

#### Synthesis QoR

![GPDK45 Synthesis QoR](docsgpdk45_synth_qor.png)

#### Post-Synthesis Timing

![GPDK45 Post-Synthesis Timing](docsgpdk45_post_synth_timing.png)

#### Post-Synthesis Area

![GPDK45 Post-Synthesis Area](docsgpdk45_post_synth_area.png)

#### Post-Synthesis Power

![GPDK45 Post-Synthesis Power](docsgpdk45_post_synth_power.png)

### Post-Route and Signoff Reports

#### Post-Route Area

![GPDK45 Post-Route Area](docsgpdk45_post_route_area.png)

#### Post-Route Power

![GPDK45 Post-Route Power](docsgpdk45_post_route_power.png)

#### Post-Route Timing

![GPDK45 Post-Route Timing](docsgpdk45_post_route_timing.png)

#### Connectivity Verification

![GPDK45 Connectivity Verification](docsgpdk45_connectivity_verification.png)

---

## ASAP7 7nm Reports

### Post-Synthesis Reports

#### Synthesis QoR

![ASAP7 Synthesis QoR](docsasap7_synth_qor.png)

#### Post-Synthesis Timing

![ASAP7 Post-Synthesis Timing](docsasap7_post_synth_timing.png)

#### Post-Synthesis Area

![ASAP7 Post-Synthesis Area](docsasap7_post_synth_area.png)

#### Post-Synthesis Power

![ASAP7 Post-Synthesis Power](docsasap7_post_synth_power.png)

### Post-Route and Signoff Reports

#### Post-Route Area

![ASAP7 Post-Route Area](docsasap7_post_route_area.png)

#### Post-Route Power

![ASAP7 Post-Route Power](docsasap7_post_route_power.png)

#### Post-Route Timing

![ASAP7 Post-Route Timing](docsasap7_post_route_timing.png)

#### Parasitic Extraction

![ASAP7 Parasitic Extraction](docsasap7_pex.png)

#### Connectivity Verification

![ASAP7 Connectivity Verification](docsasap7_connectivity_verification.png)

---


## Project Origin and Attribution

This project uses the open-source **CVA6 RISC-V processor RTL**, originally developed and maintained by the OpenHW community.

The processor architecture, original RTL source files, and associated design configurations are based on the upstream [OpenHW CVA6 repository](https://github.com/openhwfoundation/cva6).

The primary contribution of this project is the ASIC implementation and experimental evaluation of the existing CVA6 RTL using Cadence EDA tools across two technology platforms: ASAP7 7nm and GPDK45 45nm.

The work includes RTL preparation, synthesis, timing analysis, technology library evaluation, physical design implementation, and PPA analysis. The synthesis experiments, implementation scripts, configuration adaptations, collected results, and associated analysis represent the work conducted as part of this project.

## References and Acknowledgements

- **CVA6 Documentation:** [Official CVA6 User Manual](https://docs.openhwgroup.org/projects/cva6-user-manual/)

The original CVA6 architecture and RTL are credited to their respective developers and contributors in the upstream repository. This project builds upon that open-source work for ASIC implementation and experimental analysis.