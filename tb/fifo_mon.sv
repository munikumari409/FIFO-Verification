class fifo_mon extends uvm_monitor;

  uvm_analysis_port #(fifo_tx) mon_ap_h;
  virtual fifo_intrf vif;

  `uvm_component_utils(fifo_mon)
  `NEW_CMP

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    mon_ap_h = new("mon_ap_h", this);

    if (!uvm_config_db#(virtual fifo_intrf)::get(
        this, "", "vif", vif))
      `uvm_fatal("VIF", "Interface not found")
  endfunction


  task run_phase(uvm_phase phase);

    fifo_tx wr_tx;
    fifo_tx rd_tx;

    wait(vif.rst == 0);

    fork

      // WRITE MONITOR
      forever begin

        @(posedge vif.wr_clk);

        if (vif.wr_en) begin

          wr_tx = fifo_tx::type_id::create("wr_tx");

          wr_tx.wr_en = 1;
          wr_tx.rd_en = 0;

          wr_tx.wdata = vif.wdata;
          wr_tx.full  = vif.full;

          mon_ap_h.write(wr_tx);

          `uvm_info("MON",
            $sformatf(
              "WRITE observed data=%0d full=%0b",
              wr_tx.wdata, wr_tx.full
            ), UVM_MEDIUM)

        end
      end


      // READ MONITOR
      forever begin

        @(posedge vif.rd_clk);

        if (vif.rd_en) begin

          rd_tx = fifo_tx::type_id::create("rd_tx");

          rd_tx.wr_en = 0;
          rd_tx.rd_en = 1;

          // Capture empty before DUT updates
          rd_tx.empty = vif.empty;

          if (!rd_tx.empty) begin

            // Wait for registered read data
            #2;

            rd_tx.rdata = vif.rdata;

          end
          else begin
            rd_tx.rdata = 0;
          end

          mon_ap_h.write(rd_tx);

          `uvm_info("MON",
            $sformatf(
              "READ observed data=%0d empty=%0b",
              rd_tx.rdata, rd_tx.empty
            ), UVM_MEDIUM)

        end
      end

    join

  endtask

endclass

