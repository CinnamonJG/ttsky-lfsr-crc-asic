# Configurable LFSR and CRC Hardware Engine

## Project Overview

This project aims to design, verify, and physically implement a configurable Linear Feedback Shift Register (LFSR) and Cyclic Redundancy Check (CRC) hardware engine using Verilog and the Tiny Tapeout SKY130 ASIC design flow.

The project is intended to develop practical experience in digital IC design, RTL development, hardware verification, and physical implementation.

## Development Tools

- Fedora Linux
- Visual Studio Code
- Verilog
- Icarus Verilog 13.0
- GTKWave 3.3.128
- Python 3.13
- cocotb 2.1.0
- Git and GitHub
- Tiny Tapeout / SKY130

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
- [ ] Integrate with Tiny Tapeout interface
- [ ] Complete automated cocotb verification
- [ ] Perform synthesis and physical implementation
- [ ] Verify timing, DRC, and LVS

## Current Implementation

### 8-Bit Shift Register

The shift register consists of eight rising-edge-triggered D flip-flops with a synchronous active-low reset. Data is shifted toward the most significant bit, with new serial data entering the least significant bit.

The module has been compiled using Icarus Verilog and functionally verified using a native Verilog testbench and GTKWave.

### Running the Shift Register Simulation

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