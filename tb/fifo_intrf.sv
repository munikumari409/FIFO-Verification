
	  
`ifndef FIFO_INTRF_SV
`define FIFO_INTRF_SV

interface fifo_intrf(input logic wr_clk, input logic rd_clk, input logic rst);

    logic wr_en;
    logic [`WIDTH-1:0] wdata;
    logic full, overflow;

    logic rd_en;
    logic [`WIDTH-1:0] rdata;
    logic empty, underflow;

    // Write driver clocking block
    clocking wr_dvr_cb @(posedge wr_clk);
        default input #1step output #1ns;
        input full, overflow;
        output wr_en, wdata;
    endclocking

    // Read driver clocking block
    clocking rd_dvr_cb @(posedge rd_clk);
        default input #1step output #1ns;
        input empty, underflow, rdata;
        output rd_en;
    endclocking

    // Write monitor clocking block
    clocking wr_mon_cb @(posedge wr_clk);
        default input #1step;
        input wr_en, wdata, full, overflow;
    endclocking

    // Read monitor clocking block
    clocking rd_mon_cb @(posedge rd_clk);
        default input #1step;
        input rd_en, empty, underflow;
        input #1ns rdata;
    endclocking

endinterface

`endif

