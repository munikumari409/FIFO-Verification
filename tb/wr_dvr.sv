
class wr_dvr extends uvm_driver #(fifo_tx);

    virtual fifo_intrf vif;

    `uvm_component_utils(wr_dvr)
    `NEW_CMP

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual fifo_intrf)::get(this, "", "vif", vif))
            `uvm_fatal("WR_DRV", "Write virtual interface not found")
    endfunction

   task run_phase(uvm_phase phase);
    fifo_tx req;

    wait (vif.rst === 1'b0);
    vif.wr_dvr_cb.wr_en <= 1'b0;
    vif.wr_dvr_cb.wdata <= '0;

    forever begin
        seq_item_port.get_next_item(req);

        drive_tx(req);

        repeat (req.wr_dly)
            @(vif.wr_dvr_cb);

        seq_item_port.item_done();
    end
endtask
    task drive_tx(fifo_tx tr);

        @(vif.wr_dvr_cb);

        vif.wr_dvr_cb.wdata <= tr.wdata;
        vif.wr_dvr_cb.wr_en <= tr.wr_en;

        // DUT samples write request at the next rising edge
        @(vif.wr_dvr_cb);

        vif.wr_dvr_cb.wr_en <= 1'b0;
        vif.wr_dvr_cb.wdata <= '0;

    endtask

endclass

