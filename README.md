# Configurable LFSR and CRC Hardware Engine

## Project Overview
This project designs, verifies, and hardens a configurable Linear Feedback Shift Register (LFSR) and Cyclic Redundancy Check (CRC) hardware engine in Verilog using the Tiny Tapeout SKY130 RTL-to-GDSII flow.

The scope focuses on **RTL-to-GDSII physical design and verification**—producing a synthesized, placed-and-routed GDSII layout that passes sign-off checks rather than fabricating a physical chip or submitting to a shuttle run. It is built to develop practical skills in digital RTL design, simulation/verification, and open-source ASIC physical implementation.

## Development Tools
- **OS & Editor:** Fedora Linux, Visual Studio Code
- **HDL & Simulation:** Verilog, Icarus Verilog 13.0, GTKWave 3.3.128
- **Verification:** Python 3.13, cocotb 2.1.0
- **Version Control & ASIC Flow:** Git, GitHub, Tiny Tapeout template, SkyWater SKY130 PDK (synthesis, place & route, DRC/LVS)

## Development Roadmap
- [x] Configure local development environment
- [x] Verify Tiny Tapeout starter simulation
- [x] Implement 8-bit serial-in, parallel-out shift register
- [x] Verify shift register using waveform simulation
- [ ] Implement fixed-tap 8-bit LFSR
- [ ] Implement seed loading and shift enable
- [ ] Verify maximal-length 255-state sequence
- [ ] Implement configurable feedback taps
- [ ] Implement CRC functionality
- [ ] Integrate with Tiny Tapeout top-level interface
- [ ] Complete automated cocotb verification
- [ ] Run RTL-to-GDSII flow to generate GDSII layout
- [ ] Verify timing (STA), DRC, and LVS sign-off checks

## Current Implementation

### 8-Bit Shift Register
The module implements an 8-bit serial-in, parallel-out shift register using eight rising-edge-triggered D flip-flops with a synchronous active-low reset (`rst_n`). On each active clock edge, data shifts toward the MSB while new serial data enters at the LSB.

Compiled with Icarus Verilog and verified with a native Verilog testbench and GTKWave:

```bash
iverilog -g2012 -Wall -s shift_register_tb -o /tmp/shift_sim src/shift_register.v test/shift_register_tb.v
vvp /tmp/shift_sim
gtkwave /tmp/shift_register.vcd
```

### Simulation Results

![8-bit shift register simulation](docs/images/Shift_Register_Confirmation.png)

The simulation demonstrates correct synchronous reset and
serial shifting of the input sequence 10110011.

## Project Status

Currently in RTL development. The standalone shift register has been implemented and verified. LFSR feedback logic is the next development milestone. The custom design has not yet been integrated into the Tiny Tapeout top-level module.
