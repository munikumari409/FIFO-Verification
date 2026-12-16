
class fifo_sbd extends uvm_scoreboard;
    uvm_analysis_imp #(fifo_tx, fifo_sbd) ap_imp;

    int unsigned num_matches = 0;
    int unsigned miss_matches = 0;
    int unsigned accepted_writes = 0;
    int unsigned rejected_writes = 0;
    int unsigned accepted_reads = 0;
    int unsigned rejected_reads = 0;

    bit [`WIDTH-1:0] dataQ[$];
    bit [`WIDTH-1:0] exp_data;

    `uvm_component_utils(fifo_sbd)
    `NEW_CMP

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    function void write(fifo_tx tr);
        if (tr == null) begin
            `uvm_error("SBD", "Received null transaction")
            return;
        end

        if (tr.wr_en) begin
            if (!tr.full) begin
                dataQ.push_back(tr.wdata);
                accepted_writes++;
                `uvm_info("SBD",
                    $sformatf("WRITE accepted data=%0d queue=%0d",
                              tr.wdata, dataQ.size()), UVM_LOW)
            end else begin
                rejected_writes++;
                `uvm_info("SBD", "WRITE rejected: FIFO full", UVM_LOW)
            end
        end else if (tr.rd_en) begin
            if (!tr.empty) begin
                accepted_reads++;
                if (dataQ.size() == 0) begin
                    miss_matches++;
                    `uvm_error("SBD",
                        "DUT accepted a read but reference queue is empty")
                end else begin
                    exp_data = dataQ.pop_front();
                    if (exp_data === tr.rdata) begin
                        num_matches++;
                        `uvm_info("SBD",
                            $sformatf("MATCH expected=%0d actual=%0d",
                                      exp_data, tr.rdata), UVM_LOW)
                    end else begin
                        miss_matches++;
                        `uvm_error("SBD",
                            $sformatf("MISMATCH expected=%0d actual=%0d",
                                      exp_data, tr.rdata))
                    end
                end
            end else begin
                rejected_reads++;
                `uvm_info("SBD", "READ rejected: FIFO empty", UVM_LOW)
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SBD_SUMMARY",
            $sformatf({"accepted writes=%0d rejected writes=%0d; ",
                       "accepted reads=%0d rejected reads=%0d; ",
                       "matches=%0d mismatches=%0d pending=%0d"},
                      accepted_writes, rejected_writes,
                      accepted_reads, rejected_reads,
                      num_matches, miss_matches, dataQ.size()), UVM_NONE)
        if (miss_matches != 0)
            `uvm_error("SBD", "FIFO scoreboard reported data mismatches")
    endfunction
endclass
