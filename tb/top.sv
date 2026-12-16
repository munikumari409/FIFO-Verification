

`timescale 1ns/1ps

`include "uvm_macros.svh"
import uvm_pkg::*;

`include "fifo_cmn.sv"
`include "fifo.v"
`include "fifo_intrf.sv"
`include "fifo_tx.sv"
`include "wr_sqr.sv"
`include "rd_sqr.sv"
`include "wr_dvr.sv"
`include "rd_dvr.sv"
`include "wr_agent.sv"
`include "rd_agent.sv"
`include "fifo_mon.sv"
`include "fifo_sbd.sv"
`include "fifo_cov.sv"
`include "fifo_env.sv"
`include "seq_lib.sv"
`include "test_lib.sv"
`include "fifo_assertions.sv"

module top;
    bit wr_clk = 1'b0;
    bit rd_clk = 1'b0;
    bit rst;

    always #5 wr_clk = ~wr_clk; // 100 MHz
    always #7 rd_clk = ~rd_clk; // asynchronous 71.4 MHz

    fifo_intrf pif(wr_clk, rd_clk, rst);

    async_fifo dut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(pif.wr_en),
        .rd_en(pif.rd_en),
        .wdata(pif.wdata),
        .rdata(pif.rdata),
        .full(pif.full),
        .overflow(pif.overflow),
        .empty(pif.empty),
        .underflow(pif.underflow)
    );

    fifo_assertions u_fifo_assertions (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(pif.wr_en),
        .rd_en(pif.rd_en),
        .full(pif.full),
        .empty(pif.empty),
        .overflow(pif.overflow),
        .underflow(pif.underflow)
    );

    initial begin
        rst = 1'b1;
        pif.wr_en = 1'b0;
        pif.rd_en = 1'b0;
        pif.wdata = '0;
        repeat (5) @(posedge wr_clk);
        repeat (5) @(posedge rd_clk);
        #1 rst = 1'b0;
    end

    initial begin
        uvm_config_db#(virtual fifo_intrf)::set(null, "*", "vif", pif);
        run_test();
    end

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, top);
    end
endmodule
