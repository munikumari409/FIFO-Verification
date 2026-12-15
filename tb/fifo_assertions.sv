
module fifo_assertions (
    input logic       wr_clk,
    input logic       rd_clk,
    input logic       rst,

    input logic       wr_en,
    input logic       rd_en,

    input logic       full,
    input logic       empty,

    input logic       overflow,
    input logic       underflow
);

    // --------------------------------
    // 1. Overflow Assertion
    // --------------------------------
    // If write is attempted when FIFO is full,
    // overflow should be asserted.

    property p_overflow;
        @(posedge wr_clk)
        disable iff (rst)
        (wr_en && full) |=> overflow;
    endproperty

    assert property (p_overflow)
        else $error("FIFO ASSERTION FAILED: Overflow not detected");


    // --------------------------------
    // 2. Underflow Assertion
    // --------------------------------
    // If read is attempted when FIFO is empty,
    // underflow should be asserted.

    property p_underflow;
        @(posedge rd_clk)
        disable iff (rst)
        (rd_en && empty) |=> underflow;
    endproperty

    assert property (p_underflow)
        else $error("FIFO ASSERTION FAILED: Underflow not detected");


    // --------------------------------
    // 3. Full and Empty Check
    // --------------------------------
    // FIFO should not be full and empty
    // at the same time.

    property p_full_empty_wr;
        @(posedge wr_clk)
        disable iff (rst)
        !(full && empty);
    endproperty

    assert property (p_full_empty_wr)
        else $error("FIFO ASSERTION FAILED: Full and Empty both HIGH");


    property p_full_empty_rd;
        @(posedge rd_clk)
        disable iff (rst)
        !(full && empty);
    endproperty

    assert property (p_full_empty_rd)
        else $error("FIFO ASSERTION FAILED: Full and Empty both HIGH");


    // --------------------------------
    // 4. Overflow Sticky Check
    // --------------------------------
    // Once overflow becomes HIGH,
    // it should remain HIGH until reset.

    property p_overflow_sticky;
        @(posedge wr_clk)
        disable iff (rst)
        overflow |=> overflow;
    endproperty

    assert property (p_overflow_sticky)
        else $error("FIFO ASSERTION FAILED: Overflow flag cleared unexpectedly");


    // --------------------------------
    // 5. Underflow Sticky Check
    // --------------------------------
    // Once underflow becomes HIGH,
    // it should remain HIGH until reset.

    property p_underflow_sticky;
        @(posedge wr_clk)
        disable iff (rst)
        underflow |=> underflow;
    endproperty

    assert property (p_underflow_sticky)
        else $error("FIFO ASSERTION FAILED: Underflow flag cleared unexpectedly");


    // --------------------------------
    // 6. Reset Check
    // --------------------------------
    // After reset, error flags should be LOW.

    property p_reset_flags;
        @(posedge wr_clk)
        rst |=> (!overflow && !underflow);
    endproperty

    assert property (p_reset_flags)
        else $error("FIFO ASSERTION FAILED: Error flags not cleared after reset");


    // --------------------------------
    // 7. Write Operation Coverage
    // --------------------------------

    cover property (
        @(posedge wr_clk)
        disable iff (rst)
        wr_en && !full
    );


    // --------------------------------
    // 8. Read Operation Coverage
    // --------------------------------

    cover property (
        @(posedge rd_clk)
        disable iff (rst)
        rd_en && !empty
    );


    // --------------------------------
    // 9. Overflow Coverage
    // --------------------------------

    cover property (
        @(posedge wr_clk)
        disable iff (rst)
        wr_en && full
    );


    // --------------------------------
    // 10. Underflow Coverage
    // --------------------------------

    cover property (
        @(posedge rd_clk)
        disable iff (rst)
        rd_en && empty
    );

endmodule

