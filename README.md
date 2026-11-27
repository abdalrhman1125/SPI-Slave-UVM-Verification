# SPI Slave Verification Using UVM

A full **UVM** verification environment for an SPI slave design, written in SystemVerilog. The DUT is checked against a Verilog **golden model** by a scoreboard. The environment includes constrained-random sequences, functional coverage, and SystemVerilog Assertions (SVA).

## 🚀 Project Overview

The SPI slave takes serial commands on `MOSI` while `SS_n` is low and turns them into a 10-bit `rx_data` word with an `rx_valid` flag. For read commands, it shifts `tx_data` back out on `MISO`. The first 3 bits after `SS_n` falls select the operation:

| Command bits | Operation | `SS_n` low for |
|--------------|-----------|----------------|
| `000` | Write Address | 13 cycles |
| `001` | Write Data | 13 cycles |
| `110` | Read Address | 13 cycles |
| `111` | Read Data | 23 cycles (the slave also sends 8 bits back on `MISO`) |

DUT FSM states: `IDLE → CHK_CMD → WRITE / READ_ADD / READ_DATA → IDLE`

## 🏗️ UVM Environment Architecture

```
top
 ├── SLAVE (DUT)  ──bind──  SPI_sva (assertions)
 ├── SPII (golden reference model, SPI_GOLDEN.v)
 ├── SPI_if (interface)
 └── SPI_test
      ├── SPI_rst_seq / SPI_main_seq
      └── SPI_env
           ├── SPI_agent
           │    ├── SPI_sqr   (sequencer)
           │    ├── SPI_driv  (driver)
           │    └── SPI_monitor (monitor) ──analysis port──┐
           ├── SPI_sb   (scoreboard: DUT vs golden) ◄───┤
           └── SPI_cov  (functional coverage)       ◄───┘
```

| Component | File | Description |
|-----------|------|-------------|
| Interface | `if.sv` | Connects the DUT and golden-model signals to the testbench |
| Config | `config.sv` | Passes the virtual interface down through `uvm_config_db` |
| Sequence Item | `seq_item.sv` | Randomised transaction, with constraints and `pre/post_randomize` |
| Sequences | `rst_seq.sv`, `main_seq.sv` | Reset sequence, plus a main sequence of 1000 randomised transactions |
| Sequencer / Driver / Monitor | `sqr.sv`, `driv.sv`, `monitor.sv` | Standard UVM agent components |
| Agent / Env / Test | `agent.sv`, `env.sv`, `test.sv` | Environment structure and test flow |
| Scoreboard | `sb.sv` | Compares `rx_data`, `rx_valid`, and `MISO` with the golden model |
| Coverage | `coverage.sv` | Covergroup with coverpoints and cross coverage |
| Assertions | `sva.sv`, `SPI_slave.sv` | Protocol assertions, plus FSM assertions under `` `ifdef SIM `` |

## 🎲 Constraints

- `rst_n` is deasserted most of the time (98 % / 2 %).
- `SS_n` goes high for one cycle every **13 cycles**, or every **23 cycles** for Read Data.
- A randomised 11-bit `MOSI_BUS` array is driven bit by bit onto `MOSI`. Its first 3 bits are limited to the valid commands `000`, `001`, `110`, and `111`.
- `tx_valid` is high only during Read Data.
- `pre_randomize` and `post_randomize` handle the bit-by-bit driving and the transaction framing.

## 📊 Functional Coverage

- **cp1 — `rx_data[9:8]`:** every value, plus the transitions between them
- **cp2 — `SS_n`:** normal frame `1 → 0[*13] → 1` and extended frame `1 → 0[*23] → 1`
- **cp3 — `MOSI`:** the command patterns `000`, `001`, `110`, `111`
- **cp4 — cross of `SS_n` × `MOSI`:** only the legal combinations (irrelevant bins are excluded)

## ✅ Assertions

| Assertion | Check |
|-----------|-------|
| `sync_rst` | While reset is asserted, `MISO`, `rx_valid`, and `rx_data` are all low |
| `rx_valid_check1–4` | After each valid command (`000`/`001`/`110`/`111`), `rx_valid` rises exactly 10 cycles later and `SS_n` then closes the frame |
| `IDLE_CHKCMD` | `IDLE → CHK_CMD` |
| `CHK_CMDD` | `CHK_CMD → WRITE / READ_ADD / READ_DATA` |
| `WRITE_IDLE`, `READ_DATA_IDLE`, `READ_ADDRESS_IDLE` | Every operating state goes back to `IDLE` |

The FSM assertions are inside the DUT under `` `ifdef SIM ``. They are enabled with `+define+SIM` in the `vlog` command.

## 🧪 Results

**Scoreboard:** `CORRECT COUNT = 1002 || ERROR COUNT = 0`, with **0 UVM errors and 0 UVM fatals**.

<p align="center"><img src="docs/transcript.png" alt="Simulation transcript" width="800"/></p>

**Waveform:** the DUT outputs (`rx_data`, `rx_valid`, `MISO`) match the golden-model outputs (`*_ref`).

<p align="center"><img src="docs/waveform.png" alt="Waveform" width="900"/></p>

**Assertions:** all assertions finished with 0 failures.

<p align="center"><img src="docs/assertions.png" alt="Assertions" width="850"/></p>

**Code coverage** (full report in [`reports/code_coverage.txt`](reports/code_coverage.txt)):

| Metric | Coverage |
|--------|----------|
| FSM states | 100 % (5/5) |
| FSM transitions | 100 % (8/8) |
| Toggle | 100 % |
| Statement | 97.36 % |
| Branch | 92.50 % |

**Functional coverage:**

<p align="center"><img src="docs/functional_coverage.png" alt="Functional coverage" width="800"/></p>

## 📁 Repository Structure

```
├── rtl/
│   ├── SPI_slave.sv       # DUT (with FSM assertions under `ifdef SIM)
│   └── SPI_GOLDEN.v       # Golden reference model
├── uvm_tb/                # UVM testbench (interface, sequences, agent, env, scoreboard, coverage, SVA, top)
├── sim/
│   ├── run.do             # QuestaSim script
│   └── src_files.list     # Compile order
├── reports/
│   └── code_coverage.txt  # QuestaSim code coverage report
└── docs/                  # Result screenshots
```

## ▶️ How to Run

Run this from the `sim` folder in QuestaSim:

```tcl
do run.do
```

The script compiles everything with `+cover +define+SIM`, runs the UVM test, and saves the coverage database.

## 🛠️ Tools & Technologies

- **Languages:** SystemVerilog, Verilog
- **Methodology:** UVM 1.1d
- **Simulator:** QuestaSim
- **Verification:** constrained-random stimulus, functional coverage, SVA, and a golden-model scoreboard

## 👨‍💻 Author

**Abdalrhman Mohy**
