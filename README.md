# Sequential Logic Digital Timer (Discrete CMOS & SystemVerilog RTL)

![PCB Verification](https://github.com/ngvkhoa/sequential-logic-timer-and-rtl/actions/workflows/pcb_check.yml/badge.svg)

A dual-implementation digital countdown and count-up timer (0000–9999 seconds) built both as a **pure discrete CMOS hardware circuit** (CD40110BE, CD4011, NE556) and a **synthesizable SystemVerilog RTL model** for FPGA/ASIC verification.
![PCB Completed](images/completed_pcb.jpg)
---

## 1. Discrete CMOS Hardware Implementation

### PCB Layout & 3D Visualization
| 2D PCB Layout | 3D Rendered Board |
| :---: | :---: |
| ![PCB Layout](images/pcb_2D.png) | ![PCB 3D Visualization](images/pcb_3D.png) |

### Key Hardware Architecture

```text
               +--------------------------------------------------------+
               |                  NE556 DUAL TIMER                      |
               |                                                        |
               |   Timer A (1Hz Astable)    Timer B (~20Hz Astable)     |
               |   [68kΩ + 4.7µF]           [100kΩ Pot + 1kΩ + 10µF]    |
               +-------------+---------------------------+--------------+
                             |                           |
                             | 1Hz Clock                 | Setup Clock
                             v                           v
                      +-----------------------------------------+
[SET Button]   -----> |                                         |
[START Button] -----> |      CONTROL & DEBOUNCE LOGIC (CD4011)  |
[RESET Button] -----> |    RC Filters + SR Latch Multiplexing   |
                      +-------------+-------------------+-------+
                                    |                   |
                        Clock Down  |                   | Clock Up
                                    v                   v
                      +-----------------------------------------+
                      |       4-DIGIT COUNTING STAGE            |
                      |          (4x CD40110BE)                 |
                      |   Cascaded Decade Up/Down Counters      |
                      +--------------------+--------------------+
                                           | 7-Segment Drive
                                           v
                      +-----------------------------------------+
                      |       4x 7-SEGMENT CC DISPLAYS          |
                      +-----------------------------------------+

```

* **Dual-Rate Clock Generation (NE556):** Timer A ($68\,\text{k}\Omega$, $4.7\,\mu\text{F}$) generates a **1 Hz** real-time countdown clock; Timer B ($100\,\text{k}\Omega$ pot, $1\,\text{k}\Omega$, $10\,\mu\text{F}$) provides an adjustable **~1–20 Hz** preset clock.
* **Control & Debouncing (CD4011):** Passive RC low-pass filters paired with NAND buffers eliminate switch bounce, while cross-coupled NAND gates form an SR latch to route clock pulses between `SET` and `RUN` phases.
* **Cascaded Counting & Display (4x CD40110BE):** Four cascaded decade up/down counters with integrated latches and 7-segment decoders drive Common-Cathode displays directly via `Carry`/`Borrow` ripple pins.

---

## 2. SystemVerilog RTL Implementation & Verification

![Waveform](images/rtl_waveform.png)

To translate the discrete asynchronous design into a modern FPGA/ASIC-ready digital architecture, the timer core (`sec_timer_bin.sv`) is implemented as a **fully synchronous sequential circuit** using **D Flip-Flops** under a single system clock domain (`clk`).

### RTL Design Highlights

* **Single-Clock Domain & Clock Enable (`tick_gen`):** Instead of using ripple clocks (which cause clock skew and timing violations on FPGAs), two synchronous frequency dividers generate single-cycle enable pulses (`tick_20hz` for fast presetting and `tick_1hz` for countdown).
* **14-Bit Synchronous Up/Down Counter:** A 14-bit D-FF register (`count_bin[13:0]`) counts up to `9999` when `mode = 0` (`btn_inc = 1`) and counts down to `0000` when `mode = 1` (`run_pause = 1`), asserting `time_up` and locking at zero upon completion.

### Behavioral Simulation (Xilinx Vivado)

*(Simulated with `CLK_FREQ = 100` for rapid waveform verification: 5 clock cycles = 20 Hz tick, 100 clock cycles = 1 Hz tick)*

* **`0–330 ns` (`mode = 0`, `btn_inc = 1`):** Fast count-up at 20 Hz increments `count_bin` from `0000` to `0004`.
* **`330–2100 ns` (`mode = 1`, `run_pause = 1`):** Switches to 1 Hz countdown mode, decrementing `0004` $\rightarrow$ `0003` $\rightarrow$ `0002`.
* **`2100–3600 ns` (`run_pause = 0`):** Pauses execution; the D-FF register holds `0002` cleanly across clock edges.
* **`3600–5000 ns` (`run_pause = 1`):** Resumes countdown (`0002` $\rightarrow$ `0001` $\rightarrow$ `0000`), automatically halting at `0000` with `time_up` asserted high.

---

## 3. Bill of Materials (Discrete PCB)

| Component | Part / Value | Qty | Package | Functional Description |
| --- | --- | --- | --- | --- |
| **Counter & Driver** | CD40110BE | 4 | DIP-16 | Decade Up/Down Counter with 7-Segment Decoder |
| **Dual Timer** | NE556 | 1 | DIP-14 | Dual clock generator (1Hz run & variable set clock) |
| **NAND Logic** | CD4011BE | 1 | DIP-14 | Debounce buffers & SR latch routing logic |
| **Numeric Display** | 7-Segment (CC) | 4 | 0.56" Standard | Common-Cathode display units |
| **Tactile Switch** | SPST Momentary | 3 | 6x6mm Through-Hole | `SET`, `START`, and `RESET` user inputs |
| **Timing Resistors** | 68 kΩ / 1 kΩ | 1 ea | Axial Metal Film | 1Hz & high-frequency baseline setting resistors |
| **Trimmer Pot** | 100 kΩ | 1 | 3296W Cermet | Setup clock speed adjustment |
| **Pull-Down Resistors** | 10 kΩ, 0.25W | 9 | Axial Metal Film | Input line stabilization for CMOS gates |
| **Capacitors** | 4.7 µF / 10 µF / 100 nF | 1 / 2 / 6 | Radial / Ceramic | Timing tanks & IC power-rail decoupling |

---

## Author

**Nguyen Van Khoa**

*Feel free to open an Issue in this repository for technical inquiries, RTL walkthroughs, or PCB design queries.*