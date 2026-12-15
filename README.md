# Asynchronous FIFO Verification Using SystemVerilog and UVM

## Project Overview

This project focuses on the functional verification of an Asynchronous FIFO (First-In, First-Out) using SystemVerilog and UVM (Universal Verification Methodology).

The verification environment is designed to validate FIFO read and write operations under different operating conditions, including normal transactions, full and empty states, overflow, underflow, and simultaneous read/write operations.

A UVM-based testbench is developed with reusable verification components, a scoreboard for data integrity checking, functional coverage, and SystemVerilog Assertions (SVA) to improve verification quality and detect design issues.

## Key Features

- Verification of FIFO read and write operations.
- Checking FIFO full and empty conditions.
- Overflow and underflow condition verification.
- Simultaneous read and write operation testing.
- Read and write operations with different clock domains.
- UVM-based reusable testbench architecture.
- Scoreboard-based expected and actual data comparison.
- Functional coverage to measure verification scenarios.
- SystemVerilog Assertions (SVA) for protocol and FIFO condition checking.
- Directed and constrained-random test scenarios.

## Verification Components

- **Sequences:** Generate read, write, and delayed transactions.
- **Sequencers:** Control transaction flow to the drivers.
- **Drivers:** Apply read and write transactions to the DUT.
- **Monitor:** Observes DUT signals and collects transaction information.
- **Scoreboard:** Compares expected FIFO data with actual read data.
- **Coverage:** Tracks important read and write scenarios.
- **Environment:** Integrates the UVM verification components.
- **Test:** Executes different verification scenarios.

## Verification Scenarios

1. Normal FIFO write and read operations.
2. FIFO full condition.
3. FIFO empty condition.
4. Overflow condition.
5. Underflow condition.
6. Simultaneous read and write operations.
7. Delayed read and write operations.
8. Data integrity checking through the scoreboard.

## Tools and Technologies

- SystemVerilog
- Universal Verification Methodology (UVM)
- QuestaSim / ModelSim
- Verilog HDL
- SystemVerilog Assertions (SVA)

## Skills Demonstrated

- UVM testbench development
- Functional verification
- Constrained-random verification
- Scoreboard development
- Functional coverage
- Assertion-based verification
- Simulation and waveform debugging

## Project Objective

The objective of this project is to develop a reusable UVM-based verification environment and verify the functional correctness of an asynchronous FIFO across different operating conditions.
