class fifo_sbd extends uvm_scoreboard;

  uvm_analysis_imp #(fifo_tx, fifo_sbd) ap_imp;

  int num_matches = 0;
  int miss_matches = 0;

  bit [`WIDTH-1:0] dataQ[$];
  bit [`WIDTH-1:0] exp_data;

  `uvm_component_utils(fifo_sbd)
  `NEW_CMP

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap_imp = new("ap_imp", this);
  endfunction

  function void write(fifo_tx t);

    // WRITE transaction
    if (t.wr_en) begin

      if (!t.full) begin
        dataQ.push_back(t.wdata);

        `uvm_info("SBD",
          $sformatf("WRITE ACCEPTED data=%0d queue_size=%0d",
          t.wdata, dataQ.size()), UVM_LOW)
      end
      else begin
        `uvm_info("SBD",
          "WRITE REJECTED: FIFO FULL", UVM_LOW)
      end

    end

    // READ transaction
    else if (t.rd_en) begin

      if (!t.empty) begin

        if (dataQ.size() > 0) begin

          exp_data = dataQ.pop_front();

          if (exp_data == t.rdata) begin
            num_matches++;

            `uvm_info("SBD",
              $sformatf("MATCH exp=%0d got=%0d",
              exp_data, t.rdata), UVM_LOW)
          end
          else begin
            miss_matches++;

            `uvm_error("SBD",
              $sformatf("MISMATCH exp=%0d got=%0d",
              exp_data, t.rdata))
          end

        end
        else begin
          `uvm_error("SBD",
            "READ ACCEPTED but expected queue is empty")
        end

      end
      else begin
        `uvm_info("SBD",
          "READ REJECTED: FIFO EMPTY", UVM_LOW)
      end

    end

  endfunction

endclass

