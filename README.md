# Asynchronous FIFO Verification Using SystemVerilog and UVM

## Project Overview

This project focuses on the functional verification of an **Asynchronous FIFO (First-In, First-Out)** using SystemVerilog and Universal Verification Methodology (UVM).

An asynchronous FIFO is used to transfer data between two independent clock domains. The verification environment checks the functional correctness of FIFO read and write operations under different operating conditions.

A reusable UVM-based testbench is developed using sequences, sequencers, drivers, monitors, agents, scoreboard, and functional coverage.

The main objective is to verify FIFO functionality, data integrity, and correct handling of full, empty, overflow, underflow, simultaneous read/write, and delayed transaction scenarios.

## Key Features

- Verification of FIFO read and write operations.
- Independent write and read clock domains.
- FIFO full and empty condition checking.
- Overflow and underflow verification.
- Simultaneous read and write operation testing.
- Delayed read and write transaction testing.
- Reusable UVM-based verification environment.
- Scoreboard-based expected and actual data comparison.
- Functional coverage collection.
- Directed and constrained-random test scenarios.
- Simulation waveform analysis using QuestaSim.

## Verification Environment Architecture

The testbench follows a modular UVM architecture to improve reusability and maintainability.

### UVM Components

| Component | Description |
|---|---|
| Sequence | Generates read, write, and delayed transactions. |
| Sequencer | Controls transaction flow between sequences and drivers. |
| Driver | Drives transactions to the DUT through the virtual interface. |
| Monitor | Observes FIFO signals and collects transaction information. |
| Agent | Groups the sequencer, driver, and monitor. |
| Scoreboard | Compares expected FIFO data with actual read data. |
| Coverage | Tracks important FIFO operations and scenarios. |
| Environment | Integrates the UVM verification components. |
| Test | Executes different verification scenarios. |

### Verification Flow

1. Sequences generate read and write transactions.
2. Sequencers provide transactions to their respective drivers.
3. Drivers apply transactions to the FIFO through the virtual interface.
4. Monitors observe read and write operations in their respective clock domains.
5. The scoreboard maintains a reference queue of expected FIFO data.
6. Actual read data is compared with expected data.
7. Functional coverage records the exercised verification scenarios.

## Verification Scenarios

| Test Scenario | Verification Objective |
|---|---|
| Normal Write and Read | Verify normal FIFO data transfer and ordering. |
| Full Condition | Check FIFO behavior when it becomes full. |
| Empty Condition | Check FIFO behavior when it becomes empty. |
| Overflow | Verify behavior when a write is attempted while FIFO is full. |
| Underflow | Verify behavior when a read is attempted while FIFO is empty. |
| Simultaneous Read/Write | Verify concurrent read and write operations. |
| Delayed Read/Write | Verify transactions with randomized delays. |
| Scoreboard Checking | Verify expected and actual data integrity. |

## Scoreboard Verification

A reference queue is used in the scoreboard to verify FIFO data integrity.

- Accepted write data is stored in the expected-data queue.
- For each accepted read, expected data is retrieved from the queue.
- Expected data is compared with actual DUT read data.
- Data mismatches are reported.
- Accepted and rejected read/write operations are counted.
- Pending expected data is reported at the end of simulation.

This checking mechanism helps identify data corruption, missing transactions, and incorrect FIFO ordering.

## Functional Coverage

Functional coverage measures the verification scenarios exercised during simulation.

Coverage tracks important FIFO operations and conditions, including:

- Read and write operations.
- Full and empty conditions.
- Overflow and underflow conditions.
- Different read/write transaction scenarios.

## Simulation Results

The following results were observed during simulation using QuestaSim.

| Test Scenario | Accepted Writes | Accepted Reads | Matches | Mismatches | Pending |
|---|---:|---:|---:|---:|---:|
| Underflow Test | 16 | 16 | 16 | 0 | 0 |
| Simultaneous Read/Write Test | 16 | 8 | 8 | 0 | 8 |
| Delayed Read/Write Test | 16 | 16 | 16 | 0 | 0 |

### Functional Coverage Results

| Test Scenario | Coverage |
|---|---:|
| Underflow Test | 80% |
| Simultaneous Read/Write Test | 70% |
| Delayed Read/Write Test | 70% |

### Simulation Observations

- No scoreboard data mismatches were observed in the listed test runs.
- The simultaneous test intentionally performs 8 reads after 16 writes; therefore, 8 pending entries are expected.
- The delayed read/write test completed with all 16 expected reads matched.
- The listed simulations completed with zero UVM errors, warnings, and fatal messages.

## Simulation Waveforms

The `docs/` folder contains QuestaSim waveform screenshots demonstrating FIFO behavior across different test scenarios.

The waveforms display important signals from both clock domains, including:

- `wr_clk` and `rd_clk`
- `rst`
- `wr_en` and `rd_en`
- `wdata` and `rdata`
- `full` and `empty`
- `overflow` and `underflow`

### 1. Normal Write and Read Test

This waveform shows normal FIFO write and read operations, including write data, read data, and FIFO status signals.

![Normal Write and Read Test](docs/wr_rd_test.png)

### 2. Delayed Read and Write Test

This waveform demonstrates read and write transactions with randomized delays.

![Delayed Read and Write Test](docs/wr_rd_dly_test.png)

### 3. Simultaneous Read and Write Test

This waveform demonstrates concurrent read and write operations in separate clock domains.

![Simultaneous Read and Write Test](docs/simultaneous_test.png)

### 4. Underflow Test

This waveform shows read operations and FIFO status signals during the underflow test scenario.

![Underflow Test](docs/underflow_test.png)

### 5. Overflow Test

This waveform shows write operations and FIFO status signals during the overflow test scenario.

![Overflow Test](docs/overflow_test.png)

## Tools and Technologies

- **HDL:** Verilog HDL, SystemVerilog
- **Verification Methodology:** UVM 1.2
- **Simulation Tool:** QuestaSim / ModelSim
- **Verification Concepts:** Functional Verification, Constrained-Random Testing, Scoreboard, Functional Coverage
- **Version Control:** Git and GitHub

## Skills Demonstrated

- SystemVerilog and UVM testbench development.
- Functional verification of asynchronous FIFO designs.
- UVM sequences, sequencers, drivers, and monitors.
- Virtual interfaces and clocking blocks.
- Scoreboard and reference queue implementation.
- Functional coverage development.
- Directed and constrained-random verification.
- FIFO data integrity checking.
- Simulation and waveform debugging.

## Repository Structure

```text
FIFO-Verification/
│
├── docs/
│   ├── wr_rd_test.png
│   ├── wr_rd_dly_test.png
│   ├── simultaneous_test.png
│   ├── underflow_test.png
│   └── overflow_test.png
│
├── rtl/
│   └── FIFO design files
│
├── tb/
│   └── UVM testbench files
│
└── README.md
```

## Project Objective

The objective of this project is to develop a reusable UVM-based verification environment for an asynchronous FIFO and verify its functional correctness under different operating conditions.

This project demonstrates practical knowledge of SystemVerilog, UVM architecture, transaction-based verification, scoreboard development, functional coverage, and simulation waveform analysis.

## Author

**Gonumakula Munikumari**

GitHub: [munikumari409](https://github.com/munikumari409)

**Project Repository:** [FIFO Verification Using SystemVerilog and UVM](https://github.com/munikumari409/FIFO-Verification)
