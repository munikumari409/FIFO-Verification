


  
class rd_dvr extends uvm_driver #(fifo_tx);

  fifo_tx req;
  virtual fifo_intrf vif;

  `uvm_component_utils(rd_dvr)
  `NEW_CMP


  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual fifo_intrf)::get(
        this, "", "vif", vif))
      `uvm_fatal("RD_DRV", "Read virtual interface not found")

  endfunction


  task run_phase(uvm_phase phase);

    // Wait until reset is released
    wait(vif.rst == 0);

    // Initialize read enable
    vif.rd_en = 0;

    forever begin

      // Get transaction from sequencer
      seq_item_port.get_next_item(req);

      // Drive read transaction
      drive_tx(req);

      // Complete transaction
      seq_item_port.item_done();

      // Apply read delay
      repeat(req.rd_dly)
        @(vif.rd_dvr_cb);

    end

  endtask


  task drive_tx(fifo_tx tx);

    // Drive read enable at negative edge
    @(vif.rd_dvr_cb);

    vif.rd_en = tx.rd_en;

    // DUT samples read enable at positive edge
    @(vif.rd_dvr_cb);

    // Wait for registered read data
    #2;

    if (tx.rd_en && !vif.empty)
      tx.rdata = vif.rdata;
    else
      tx.rdata = 0;

    `uvm_info("RD_DRV",
      $sformatf(
        "rd_en=%0b rdata=%0d empty=%0b",
        tx.rd_en, tx.rdata, vif.empty
      ),
      UVM_MEDIUM
    )

    // Deassert read enable at negative edge
    @(vif.rd_dvr_cb);

    vif.rd_en = 0;

  endtask

endclass

