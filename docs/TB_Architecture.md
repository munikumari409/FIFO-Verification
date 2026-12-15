# Asynchronous FIFO – UVM Testbench Architecture

## 1. Introduction

This document describes the UVM testbench architecture used to verify the asynchronous FIFO design.

The DUT has independent write and read clock domains. The write agent drives transactions using `wr_clk`, and the read agent drives transactions using `rd_clk`. A monitor observes both sides of the interface and sends observed transactions to the scoreboard and coverage component.

## 2. Top-Level Architecture

```text
                         +----------------------+
                         |       top.sv         |
                         |                      |
                         |  wr_clk / rd_clk     |
                         |  reset               |
                         |  fifo_intrf (pif)    |
                         +----------+-----------+
                                    |
                         +----------v-----------+
                         |      Async FIFO      |
                         |         DUT          |
                         +----------------------+

                         +----------------------+
                         |      UVM Test        |
                         +----------+-----------+
                                    |
                         +----------v-----------+
                         |     FIFO Environment |
                         |       fifo_env       |
                         +----------+-----------+
                                    |
             +----------------------+----------------------+
             |                      |                      |
    +--------v---------+   +--------v---------+   +--------v---------+
    |   Write Agent    |   |    Read Agent    |   |   FIFO Monitor   |
    |    wr_agent      |   |     rd_agent     |   |    fifo_mon      |
    +--------+---------+   +--------+---------+   +--------+---------+
             |                      |                      |
      +------+-------+       +------+-------+              |
      |              |       |              |              |
+-----v-----+  +-----v-----+ +-----v-----+  +-----v-----+  |
| wr_sqr    |  | wr_dvr   | | rd_sqr    |  | rd_dvr   |  |
+-----+-----+  +-----+-----+ +-----+-----+  +-----+-----+  |
      |              |             |              |        |
      +--------------+             +--------------+        |
             |                            |                |
             +---------- drives pif -------+                |
                                                            |
                                         +------------------v------------------+
                                         |       Analysis Connections         |
                                         +------------------+------------------+
                                                            |
                                           +----------------+----------------+
                                           |                                 |
                                  +--------v--------+              +---------v--------+
                                  |   Scoreboard    |              |  Coverage Model  |
                                  |    fifo_sbd     |              |    fifo_cov      |
                                  +-----------------+              +------------------+
```

**Architecture note:** The monitor is shown as a logical environment component. In the implementation, it observes the shared virtual interface and publishes transactions through its analysis port. The scoreboard and coverage subscriber receive the monitor's observed transactions through analysis connections.

## 3. Testbench Components

| Component | File | Responsibility |
|---|---|---|
| Top module | `top.sv` | Generates clocks, drives reset, instantiates the interface and DUT, configures the virtual interface, and starts UVM |
| Interface | `fifo_intrf.sv` | Groups DUT signals and clocking blocks for the write and read clock domains |
| Transaction | `fifo_tx.sv` | Defines write/read enables, write/read data, and transaction delay fields |
| Write sequence | `seq_lib.sv` | Generates write transactions |
| Read sequence | `seq_lib.sv` | Generates read transactions |
| Write sequencer | `wr_sqr.sv` | Sends write sequence items to the write driver |
| Read sequencer | `rd_sqr.sv` | Sends read sequence items to the read driver |
| Write driver | `wr_dvr.sv` | Drives `wr_en` and `wdata` on the write interface |
| Read driver | `rd_dvr.sv` | Drives `rd_en` and samples `rdata` on the read interface |
| Write agent | `wr_agent.sv` | Groups the write sequencer and write driver |
| Read agent | `rd_agent.sv` | Groups the read sequencer and read driver |
| Monitor | `fifo_mon.sv` | Observes accepted write/read activity and publishes transactions |
| Scoreboard | `fifo_sbd.sv` | Maintains expected data in a queue and compares read data |
| Coverage | `fifo_cov.sv` | Collects functional coverage from observed transactions |
| Environment | `fifo_env.sv` | Instantiates agents, monitor, scoreboard, and coverage; connects analysis ports |
| Tests | `test_lib.sv` | Selects and runs the verification scenarios |
| Assertions | `fifo_assertions.sv` | Checks selected protocol and status properties |

## 4. Transaction Flow

### 4.1 Write transaction flow

1. The write sequence creates a `fifo_tx` item.
2. The write sequencer provides the item to `wr_dvr`.
3. The write driver drives `wr_en` and `wdata` using the write clock.
4. The DUT accepts the write when `wr_en` is asserted and `full` is low at the active write-clock edge.
5. The monitor observes the write-side signals.
6. The monitor publishes the observed transaction through its analysis port.
7. The scoreboard adds accepted write data to its expected-data queue.
8. The coverage component samples the observed transaction.

### 4.2 Read transaction flow

1. The read sequence creates a `fifo_tx` item.
2. The read sequencer provides the item to `rd_dvr`.
3. The read driver asserts `rd_en` using the read clock.
4. The DUT accepts the read when `rd_en` is asserted and `empty` is low at the active read-clock edge.
5. The DUT updates registered `rdata` according to the RTL read timing.
6. The monitor observes the read request and captures the read data after the DUT's registered output update.
7. The monitor publishes the observed transaction.
8. The scoreboard pops the expected data and compares it with the observed `rdata`.
9. The coverage component samples the read transaction.

## 5. Scoreboard Operation

The scoreboard uses a SystemVerilog queue as the reference model.

- On an accepted write, it pushes `wdata` into the queue.
- On an accepted read, it pops the oldest expected value.
- It compares the expected value against the observed `rdata`.
- It increments the match counter when the values are equal.
- It increments the mismatch counter and reports an error when the values differ.
- It does not add rejected writes or remove data for rejected reads.

The scoreboard therefore checks FIFO ordering and data integrity.

## 6. Clock-Domain Separation

The FIFO has two independent clock domains:

| Domain | Clock | Driver | Main controls |
|---|---|---|---|
| Write domain | `wr_clk` | `wr_dvr` | `wr_en`, `wdata` |
| Read domain | `rd_clk` | `rd_dvr` | `rd_en` |

The write driver must synchronize its stimulus to `wr_clk`. The read driver must synchronize its stimulus to `rd_clk`. The two drivers operate independently.

The monitor observes each side using its corresponding clock. The RTL is responsible for safely transferring FIFO pointer information between the clock domains.

## 7. Verification Tests

The test library includes these scenarios:

| Test | Purpose |
|---|---|
| `fifo_wr_rd_test` | Checks normal FIFO write and read operations |
| `fifo_overflow_test` | Fills the FIFO and attempts a write while full |
| `fifo_underflow_test` | Empties the FIFO and attempts a read while empty |
| `fifo_wr_rd_dly_test` | Exercises write and read transactions with configured delays |
| `fifo_simultaneous_test` | Runs write and read sequences concurrently |

## 8. Analysis Port Connections

The monitor publishes observed transactions using a UVM analysis port.

```text
                    fifo_mon
                       |
                  mon_ap_h
                       |
             +---------+---------+
             |                   |
        fifo_sbd.ap_imp     fifo_cov analysis
             |                   |
       Expected queue       Coverage sampling
       Data comparison
```

The environment is responsible for connecting the monitor analysis port to the scoreboard analysis implementation and coverage subscriber/export used in the project.

## 9. Simulation and Debugging

The testbench is simulated using QuestaSim 10.7c with UVM 1.2.

Typical debug signals include:

- `wr_clk`, `rd_clk`, and `rst`
- `wr_en`, `wdata`, and `full`
- `rd_en`, `rdata`, and `empty`
- `overflow` and `underflow`

The waveform is used to inspect clock-domain activity, handshake timing, FIFO status transitions, and read-data timing. UVM transcript messages from the monitor and scoreboard are used to trace transactions and identify data mismatches.

## 10. Project Directory Suggestion

A documentation folder can be added to the FIFO GitHub repository:

```text
FIFO-Verification/
|
+-- docs/
|   +-- TB_Architecture.md
|
+-- fifo.v
+-- fifo_intrf.sv
+-- fifo_tx.sv
+-- wr_dvr.sv
+-- rd_dvr.sv
+-- wr_sqr.sv
+-- rd_sqr.sv
+-- fifo_mon.sv
+-- fifo_sbd.sv
+-- fifo_cov.sv
+-- wr_agent.sv
+-- rd_agent.sv
+-- fifo_env.sv
+-- seq_lib.sv
+-- test_lib.sv
+-- top.sv
+-- run.do
+-- README.md
```

*The directory listing is a suggested documentation layout. Keep the filenames and component names aligned with the actual files in your repository.*

## 11. Summary

This UVM testbench separates stimulus generation, signal driving, observation, checking, and coverage collection into reusable components. Independent write and read agents support the asynchronous clock domains, while the monitor and scoreboard provide transaction-level checking of FIFO data ordering and integrity.
