
module fifo_assertions (
    input logic wr_clk,
    input logic rd_clk,
    input logic rst,
    input logic wr_en,
    input logic rd_en,
    input logic full,
    input logic empty,
    input logic overflow,
    input logic underflow
);

    property p_overflow;
        @(posedge wr_clk) disable iff (rst)
        (wr_en && full) |=> overflow;
    endproperty
    assert property (p_overflow)
        else $error("FIFO ASSERTION FAILED: overflow not detected");

    property p_underflow;
        @(posedge rd_clk) disable iff (rst)
        (rd_en && empty) |=> underflow;
    endproperty
    assert property (p_underflow)
        else $error("FIFO ASSERTION FAILED: underflow not detected");

    property p_overflow_sticky;
        @(posedge wr_clk) disable iff (rst)
        overflow |=> overflow;
    endproperty
    assert property (p_overflow_sticky)
        else $error("FIFO ASSERTION FAILED: overflow was not sticky");

    property p_underflow_sticky;
        @(posedge rd_clk) disable iff (rst)
        underflow |=> underflow;
    endproperty
    assert property (p_underflow_sticky)
        else $error("FIFO ASSERTION FAILED: underflow was not sticky");

    property p_overflow_reset;
        @(posedge wr_clk)
        rst |=> !overflow;
    endproperty
    assert property (p_overflow_reset)
        else $error("FIFO ASSERTION FAILED: overflow did not clear on reset");

    property p_underflow_reset;
        @(posedge rd_clk)
        rst |=> !underflow;
    endproperty
    assert property (p_underflow_reset)
        else $error("FIFO ASSERTION FAILED: underflow did not clear on reset");

    cover property (@(posedge wr_clk) disable iff (rst) wr_en && !full);
    cover property (@(posedge rd_clk) disable iff (rst) rd_en && !empty);
    cover property (@(posedge wr_clk) disable iff (rst) wr_en && full);
    cover property (@(posedge rd_clk) disable iff (rst) rd_en && empty);

endmodule
