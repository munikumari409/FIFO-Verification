
class fifo_cov extends uvm_subscriber #(fifo_tx);

  fifo_tx tx;

  `uvm_component_utils(fifo_cov)

  covergroup fifo_cg;

    cp_wr_en: coverpoint tx.wr_en {
      bins WRITES = {1'b1};
      bins NO_WRITES = {1'b0};
    }

    cp_rd_en: coverpoint tx.rd_en {
      bins READS = {1'b1};
      bins NO_READS = {1'b0};
    }

    cp_full: coverpoint tx.full {
      bins FIFO_FULL = {1'b1};
      bins FIFO_NOT_FULL = {1'b0};
    }

    cp_empty: coverpoint tx.empty {
      bins FIFO_EMPTY = {1'b1};
      bins FIFO_NOT_EMPTY = {1'b0};
    }

    cp_operation: cross cp_wr_en, cp_rd_en;

  endgroup

  function new(string name = "fifo_cov",
               uvm_component parent = null);
    super.new(name, parent);
    fifo_cg = new();
  endfunction

  // IMPORTANT: Argument name must be t
  function void write(fifo_tx t);
    if (t == null)
      return;

    tx = t;
    fifo_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("FIFO_COV",
      $sformatf("FIFO functional coverage = %0.2f%%",
                fifo_cg.get_coverage()),
      UVM_LOW)
  endfunction

endclass

