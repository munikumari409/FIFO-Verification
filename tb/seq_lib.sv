
class fifo_base_seq extends uvm_sequence #(fifo_tx);
    fifo_tx req;
    `uvm_object_utils(fifo_base_seq)
    `NEW_OBJ
endclass

class fifo_wr_seq extends fifo_base_seq;
    rand int unsigned wr_count;
    `uvm_object_utils(fifo_wr_seq)
    `NEW_OBJ

    task body();
        repeat (wr_count) begin
            `uvm_do_with(req, {
                req.wr_en == 1;
                req.rd_en == 0;
                req.rd_dly == 0;
            })
        end
    endtask
endclass

class fifo_rd_seq extends fifo_base_seq;
    rand int unsigned rd_count;
    `uvm_object_utils(fifo_rd_seq)
    `NEW_OBJ

    task body();
        repeat (rd_count) begin
            `uvm_do_with(req, {
                req.rd_en == 1;
                req.wr_en == 0;
                req.wr_dly == 0;
            })
        end
    endtask
endclass

class fifo_wr_dly_seq extends fifo_base_seq;
    rand int unsigned wr_count;
    `uvm_object_utils(fifo_wr_dly_seq)
    `NEW_OBJ

    task body();
        repeat (wr_count) begin
            `uvm_do_with(req, {
                req.wr_en == 1;
                req.rd_en == 0;
                req.wr_dly inside {[1:15]};
            })
        end
    endtask
endclass

class fifo_rd_dly_seq extends fifo_base_seq;
    rand int unsigned rd_count;
    `uvm_object_utils(fifo_rd_dly_seq)
    `NEW_OBJ

    task body();
        repeat (rd_count) begin
            `uvm_do_with(req, {
                req.rd_en == 1;
                req.wr_en == 0;
                req.rd_dly inside {[1:15]};
            })
        end
    endtask
endclass
