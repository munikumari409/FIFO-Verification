# Asynchronous FIFO Verification Using SystemVerilog and UVM

## Project Overview

This project focuses on the functional verification of an **Asynchronous FIFO (First-In, First-Out)** using SystemVerilog and Universal Verification Methodology (UVM).

An asynchronous FIFO is used to transfer data between two independent clock domains. The verification environment checks the functional correctness of FIFO read and write operations under different operating conditions.

A reusable UVM-based testbench is developed using sequences, sequencers, drivers, monitors, agents, scoreboard, and functional coverage.

The main objective is to verify FIFO functionality, data integrity, and correct handling of full, empty, overflow, underflow, simultaneous read/write, and delayed transaction scenarios.

## Key Features

- Verification of FIFO read and write operations.
- Independent read and write clock domains.
- FIFO full and empty condition checking.
- Overflow and underflow verification.
- Simultaneous read and write operation testing.
- Delayed read and write transaction testing.
- Reusable UVM-based verification architecture.
- Scoreboard-based expected and actual data comparison.
- Functional coverage collection.
- SystemVerilog Assertions (SVA) coverage analysis.
- Directed and constrained-random test scenarios.
- Simulation waveform analysis using QuestaSim.

## Verification Environment Architecture

The testbench follows a modular UVM architecture to improve reusability and maintainability.

### UVM Components

| Component | Description |
|---|---|
| Sequence | Generates read, write, and delayed transactions. |
| Sequencer | Controls transaction flow between sequences and drivers. |
| Driver | Drives read and write transactions to the DUT through the virtual interface. |
| Monitor | Observes FIFO interface signals and collects transaction information. |
| Agent | Groups the sequencer, driver, and monitor. |
| Scoreboard | Compares expected FIFO data with actual DUT read data. |
| Coverage | Tracks important FIFO operations and verification scenarios. |
| Environment | Integrates the write agent, read agent, scoreboard, monitor, and coverage components. |
| Test | Executes different verification scenarios. |

### Verification Flow

1. Sequences generate read and write transactions.
2. Sequencers provide transactions to their respective drivers.
3. Drivers apply transactions to the FIFO through the virtual interface.
4. Monitors observe read and write operations in their respective clock domains.
5. The scoreboard maintains a reference queue of expected FIFO data.
6. Actual read data is compared with expected data.
7. Functional coverage records the exercised verification scenarios.
8. Assertions and coverage reports help analyze verification results.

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

Functional coverage is used to measure the verification scenarios exercised during simulation.

Coverage tracks important FIFO operations and conditions, including:

- Read and write operations.
- FIFO full and empty conditions.
- Overflow and underflow scenarios.
- Different read/write transaction scenarios.

## Simulation Results

The following results were observed during simulation using QuestaSim.

| Test Scenario | Accepted Writes | Accepted Reads | Rejected Writes | Rejected Reads | Matches | Mismatches | Pending | Coverage |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Normal Write/Read | 10 | 10 | 0 | 0 | 10 | 0 | 0 | 70% |
| Underflow | 16 | 16 | 0 | 1 | 16 | 0 | 0 | 80% |
| Simultaneous Read/Write | 16 | 8 | 0 | 0 | 8 | 0 | 8 | 70% |
| Delayed Read/Write | 16 | 16 | 0 | 0 | 16 | 0 | 0 | 70% |

### Simulation Observations

- Normal write/read test completed with 10 successful scoreboard matches.
- Underflow test exercised a read request while the FIFO was empty.
- Simultaneous test performed 16 writes and 8 reads. The 8 pending entries are expected because only 8 reads were requested.
- Delayed read/write test completed with all 16 expected reads matched.
- No scoreboard data mismatches were observed in the listed test runs.
- The reported simulations completed with zero UVM warnings, errors, and fatal messages.

## QuestaSim Coverage Report

A coverage report was generated using **QuestaSim 10.7c** to analyze the verification environment.

The report includes covergroup, directive, and assertion coverage.

### Coverage Summary

| Coverage Type | Bins | Hits | Misses | Coverage |
|---|---:|---:|---:|---:|
| Covergroups | 12 | 8 | 4 | 70.00% |
| Directives | 4 | 2 | 2 | 50.00% |
| Assertions | 7 | 3 | 4 | 42.85% |

### Coverage Report Test Summary

| Metric | Result |
|---|---:|
| Number of tests run | 1 |
| Passed | 1 |
| Warnings | 0 |
| Errors | 0 |
| Fatal errors | 0 |

### Coverage Analysis

- Covergroup coverage reached 70%.
- Directive coverage reached 50%.
- Assertion coverage reached 42.85%.
- The report contains uncovered bins that can be investigated through additional verification scenarios.

The QuestaSim report displays 56.52% and 54.28% in adjacent total-coverage summary fields. The coverage-type percentages above are reported separately to make the results clear.

### Coverage Report Screenshot

![QuestaSim Coverage Report](docs/coverage_report.png)

## Simulation Waveforms

The `docs/` folder contains QuestaSim waveform screenshots demonstrating FIFO behavior across different test scenarios.

The waveforms help analyze signal transitions, read/write operations, FIFO status flags, and activity in both clock domains.

Important interface signals include:

- `wr_clk` and `rd_clk`
- `rst`
- `wr_en` and `rd_en`
- `wdata` and `rdata`
- `full` and `empty`
- `overflow` and `underflow`

### 1. Normal Write and Read Test

Shows normal FIFO write and read transactions and verifies data transfer behavior.

![Normal Write and Read Test](docs/wr_rd_test.png)

### 2. Delayed Read and Write Test

Demonstrates read and write transactions with randomized delays.

![Delayed Read and Write Test](docs/wr_rd_dly_test.png)

### 3. Simultaneous Read and Write Test

Demonstrates concurrent read and write operations in separate clock domains.

![Simultaneous Read and Write Test](docs/simultaneous_test.png)

### 4. Underflow Test

Shows read operations and FIFO status signals during the underflow test scenario.

![Underflow Test](docs/underflow_test.png)

### 5. Overflow Test

Shows write operations and FIFO status signals during the overflow test scenario.

![Overflow Test](docs/overflow_test.png)

## Tools and Technologies

- **HDL:** Verilog HDL, SystemVerilog
- **Verification Methodology:** UVM 1.2
- **Simulation Tool:** QuestaSim 10.7c / ModelSim
- **Verification Concepts:** Functional Verification, Constrained-Random Testing, Scoreboard, Functional Coverage, Assertions
- **Version Control:** Git and GitHub

## Skills Demonstrated

- SystemVerilog and UVM testbench development.
- Functional verification of asynchronous FIFO designs.
- UVM sequences, sequencers, drivers, and monitors.
- Virtual interfaces and clocking blocks.
- Scoreboard and reference queue implementation.
- Functional coverage development.
- Assertion-based verification and coverage analysis.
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
│   ├── overflow_test.png
│   └── coverage_report.png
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

This project demonstrates practical knowledge of SystemVerilog, UVM architecture, transaction-based verification, scoreboard development, functional coverage, assertion coverage analysis, and simulation waveform debugging.

## Author

**Gonumakula Munikumari**

GitHub: [munikumari409](https://github.com/munikumari409)

**Project Repository:** [Asynchronous FIFO Verification Using SystemVerilog and UVM](https://github.com/munikumari409/FIFO-Verification)
