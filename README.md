# 2D Mesh Self-Timed Ring using CARRY4

This repository contains a high-performance implementation of a **2D Mesh of Self-Timed Rings (STRs)** optimized specifically for Xilinx FPGAs using the **CARRY4** primitive. This architecture is designed for applications in hardware security (PUFs/TRNGs), spatial voltage/temperature sensing, and asynchronous logic research.

## 🚀 Overview

A **Self-Timed Ring (STR)** is an asynchronous oscillator where the frequency is governed by the propagation delay of its internal elements. By leveraging the **Xilinx CARRY4** primitive—typically used for high-speed arithmetic—this project achieves:
* **Sub-nanosecond delay resolution.**
* **Ultra-high oscillation frequencies** by utilizing the dedicated fast-carry lookahead paths.
* **Spatial Granularity:** A 2D grid allows for localized monitoring of silicon variations across the FPGA fabric.

## ✨ Key Features

* **CARRY4 Optimization:** Hard-coded primitives ensure minimal routing jitter and maximum performance.
* **Scalable 2D Topology:** Configurable $M \times N$ mesh dimensions to cover specific regions of the FPGA.
* **Manual Placement Support:** Includes templates for `LOC` and `BEL` constraints to ensure the mesh is physically mapped to a symmetric grid on the chip.
* **Measurement Logic:** Integrated counters to sample the frequency of each node for data analysis.

## 🛠 Prerequisites

* **Hardware:** Xilinx 7-Series (Artix, Kintex, Virtex), UltraScale, or UltraScale+ FPGAs.
* **Software:** Xilinx Vivado Design Suite (2020.1 or later recommended).
* **Language:** Verilog HDL.

## 📁 Repository Structure

```text
├── src/
│   ├── rtl/
│   │   ├── str_node.v       # Single STR node utilizing the CARRY4 block
│   │   ├── mesh_top.v       # Top-level module instantiating the 2D grid
│   │   └── freq_counter.v   # Logic for measuring ring oscillations
│   └── constraints/
│       └── physical_constraints.xdc  # Templates for floorplanning the mesh
├── scripts/
│   └── gen_mesh_xdc.py      # Python script to automate XDC placement generation
├── sim/
│   └── mesh_tb.v            # Testbench for functional simulation
└── README.md
