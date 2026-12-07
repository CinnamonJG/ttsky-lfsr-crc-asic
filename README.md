# Configurable LFSR and CRC Hardware Engine

## Project Overview

This project aims to design, verify, and harden a configurable Linear Feedback Shift Register (LFSR) and Cyclic Redundancy Check (CRC) hardware engine in Verilog using the Tiny Tapeout SKY130 RTL-to-GDSII flow.

The scope focuses on **RTL-to-GDSII physical design and verification**, with the objective of producing a synthesized, placed-and-routed GDSII layout that passes physical design sign-off checks. Physical chip fabrication and shuttle submission are outside the current project scope.

The project develops practical skills in digital RTL design, functional verification, static timing analysis, and open-source ASIC physical implementation.

## Development Tools

- **OS & Editor:** Fedora Linux, Visual Studio Code
- **HDL & Simulation:** Verilog, Icarus Verilog 13.0, GTKWave 3.3.128
- **Verification:** Python 3.13, cocotb 2.1.0
- **Version Control:** Git, GitHub
- **ASIC Flow:** Tiny Tapeout template, SkyWater SKY130 PDK, synthesis, placement and routing, STA, DRC, and LVS

## Development Roadmap

- [x] Configure local development environment
- [x] Verify Tiny Tapeout starter simulation
- [x] Implement 8-bit serial-in, parallel-out shift register
- [x] Verify shift register using waveform simulation
- [x] Implement fixed-tap 8-bit Fibonacci LFSR
- [x] Verify maximal-length 255-state sequence
- [ ] Implement parallel seed loading and shift enable
- [ ] Implement zero-seed protection and control priority
- [ ] Verify controllable LFSR operation
- [ ] Implement configurable feedback taps
- [ ] Implement CRC functionality
- [ ] Integrate with Tiny Tapeout top-level interface
- [ ] Complete automated cocotb verification
- [ ] Run RTL-to-GDSII physical implementation flow
- [ ] Verify static timing analysis (STA)
- [ ] Verify design rule checks (DRC)
- [ ] Verify layout versus schematic (LVS)
- [ ] Document final architecture and physical implementation results

## Current Implementation

### 8-Bit Shift Register

The module implements an 8-bit serial-in, parallel-out shift register using eight rising-edge-triggered D flip-flops with a synchronous active-low reset (`rst_n`). On each rising clock edge, data shifts toward the MSB while new serial data enters at the LSB.

#### Design Specifications

- 8-bit serial-in, parallel-out architecture
- Rising-edge-triggered clock
- Synchronous active-low reset
- Reset value: `0x00`
- Left-shifting operation
- Single-bit serial data input
- 8-bit parallel output

#### Source Files

- RTL: `src/shift_register.v`
- Testbench: `test/shift_register_tb.v`

#### Simulation Commands

```bash
iverilog -g2012 -Wall -s shift_register_tb -o /tmp/shift_sim src/shift_register.v test/shift_register_tb.v
vvp /tmp/shift_sim
gtkwave /tmp/shift_register.vcd
```

#### Simulation Results

![8-bit shift register simulation](docs/images/Shift_Register_Confirmation.png)

The simulation demonstrates correct synchronous reset and serial shifting of the input sequence `10110011`.

After eight data-shifting clock cycles, the register contains:

| Representation | Final Value |
|---|---|
| Binary | `10110011` |
| Hexadecimal | `0xB3` |
| Decimal | `179` |

---

### 8-Bit Fibonacci LFSR

The LFSR extends the original shift register by replacing the external serial input with an XOR feedback network. Selected register bits are combined to generate a feedback bit that is shifted into the LSB on each rising clock edge.

The resulting circuit generates a deterministic pseudo-random sequence without requiring an external serial data input.

#### Design Specifications

- 8-bit Fibonacci LFSR architecture
- Rising-edge-triggered clock
- Synchronous active-low reset
- Initial seed: `0x01`
- Feedback taps: bits 7, 5, 4, and 3
- Left-shifting operation
- Maximum sequence length: 255 clock cycles
- 8-bit parallel output

#### Feedback Logic

The feedback bit is calculated using the following XOR expression:

```verilog
assign feedback = q[7] ^ q[5] ^ q[4] ^ q[3];
```

On each rising clock edge, the register shifts toward the MSB and inserts the calculated feedback bit into the LSB:

```verilog
q <= {q[6:0], feedback};
```

An 8-bit register has 256 possible states. However, the all-zero state is a lock-up state because XOR feedback from an all-zero register produces another zero.

Therefore, the maximum sequence length is:

$$
2^8 - 1 = 255
$$

The LFSR is initialized to a nonzero seed to prevent this lock-up condition.

#### Source Files

- RTL: `src/lfsr.v`
- Testbench: `test/lfsr_tb.v`

#### Verification

A self-checking Verilog testbench uses a 256-bit state-tracking vector to record every state encountered during simulation.

The testbench verifies:

- Correct synchronous reset initialization
- Absence of unknown or high-impedance states
- Absence of the all-zero lock-up state
- No repeated states before cycle 255
- Successful traversal of all 255 nonzero states
- Return to the original seed after 255 clock cycles

The testbench records the initial seed, checks the following 254 states for uniqueness, and confirms that the 255th clock cycle returns the register to its initial seed.

#### Fault Detection

To validate the effectiveness of the testbench, the original XOR feedback network was temporarily replaced with a single feedback tap:

```verilog
assign feedback = q[7];
```

This modification produces an 8-cycle circular shift sequence rather than a maximal-length 255-cycle sequence.

The testbench successfully detected the premature state repetition, demonstrating that it can identify an incorrect LFSR implementation.

The original feedback equation was restored following this experiment.

#### Simulation Commands

```bash
iverilog -g2012 -Wall -s lfsr_tb -o /tmp/lfsr_sim src/lfsr.v test/lfsr_tb.v
vvp /tmp/lfsr_sim
gtkwave /tmp/lfsr.vcd
```

#### Simulation Results

The expected initial state sequence is:

| Clock Cycle | Binary State | Hexadecimal State |
|---:|---|---|
| Reset | `00000001` | `0x01` |
| 1 | `00000010` | `0x02` |
| 2 | `00000100` | `0x04` |
| 3 | `00001000` | `0x08` |
| 4 | `00010001` | `0x11` |
| 5 | `00100011` | `0x23` |
| 6 | `01000111` | `0x47` |
| 7 | `10001110` | `0x8E` |
| 8 | `00011100` | `0x1C` |
| ... | ... | ... |
| 255 | `00000001` | `0x01` |

**Automated Verification Result:**

```text
PASS: All 255 unique nonzero states verified
```

#### Simulation Waveforms

**Initial LFSR Sequence**

![Initial LFSR sequence](docs/images/LFSR_Initial_Sequence.png)

The waveform demonstrates XOR feedback and sequential state transitions following synchronous reset.

**Completion of the Maximal-Length Sequence**

![LFSR return to seed](docs/images/LFSR_Return_To_Seed.png)

The LFSR returns to its initial seed (`0x01`) after 255 clock cycles. The self-checking testbench independently confirms that all 255 nonzero states are visited without premature repetition.

---

## Project Status

Currently in RTL development. The standalone 8-bit shift register and fixed-tap Fibonacci LFSR have been implemented and functionally verified.

The LFSR has demonstrated a maximal-length sequence of 255 unique nonzero states using an automated self-checking Verilog testbench. Fault-injection testing has also demonstrated the testbench's ability to detect premature state repetition.

The next development milestone is implementing parallel seed loading, shift enable, zero-seed protection, and control priority logic.

The custom design has not yet been integrated into the Tiny Tapeout top-level module or undergone physical implementation.