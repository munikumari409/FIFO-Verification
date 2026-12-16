
    
class fifo_mon extends uvm_monitor;
    uvm_analysis_port #(fifo_tx) mon_ap_h;
    virtual fifo_intrf vif;

    `uvm_component_utils(fifo_mon)
    `NEW_CMP

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_ap_h = new("mon_ap_h", this);
        if (!uvm_config_db#(virtual fifo_intrf)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "FIFO virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
        fork
            forever begin : WRITE_MONITOR
                fifo_tx tr;
                @(posedge vif.wr_clk);
                if (!vif.rst && vif.wr_en) begin
                    tr = fifo_tx::type_id::create("wr_tr", this);
                    tr.wr_en = 1'b1;
                    tr.rd_en = 1'b0;
                    tr.wdata = vif.wdata;
                    tr.full  = vif.full; // pre-edge status
                    mon_ap_h.write(tr);
                    `uvm_info("MON",
                        $sformatf("WRITE attempt data=%0d full=%0b",
                                  tr.wdata, tr.full), UVM_MEDIUM)
                end
            end

            forever begin : READ_MONITOR
                fifo_tx tr;
                @(posedge vif.rd_clk);
                if (!vif.rst && vif.rd_en) begin
                    tr = fifo_tx::type_id::create("rd_tr", this);
                    tr.wr_en = 1'b0;
                    tr.rd_en = 1'b1;
                    tr.empty = vif.empty; // pre-edge status
                    if (!tr.empty) begin
                        // rdata is registered by the DUT using a nonblocking assignment.
                        #1;
                        tr.rdata = vif.rdata;
                    end else begin
                        tr.rdata = '0;
                    end
                    mon_ap_h.write(tr);
                    `uvm_info("MON",
                        $sformatf("READ attempt data=%0d empty=%0b",
                                  tr.rdata, tr.empty), UVM_MEDIUM)
                end
            end
        join
    endtask
endclass
