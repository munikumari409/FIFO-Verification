


  

class rd_dvr extends uvm_driver #(fifo_tx);
    virtual fifo_intrf vif;

    `uvm_component_utils(rd_dvr)
    `NEW_CMP

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fifo_intrf)::get(this, "", "vif", vif))
            `uvm_fatal("RD_DRV", "Read virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
    fifo_tx req;

    wait (vif.rst === 1'b0);
    vif.rd_dvr_cb.rd_en <= 1'b0;

    forever begin
        seq_item_port.get_next_item(req);

        drive_tx(req);

        repeat (req.rd_dly)
            @(vif.rd_dvr_cb);

        seq_item_port.item_done();
    end
endtask
task drive_tx(fifo_tx tr);
        @(vif.rd_dvr_cb);
        vif.rd_dvr_cb.rd_en <= tr.rd_en;

        // One read request is sampled at the following rising edge.
        // Deassert at that same clocking event, not one edge later.
        @(vif.rd_dvr_cb);
        vif.rd_dvr_cb.rd_en <= 1'b0;
    endtask
endclass
