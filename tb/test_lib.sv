
class fifo_base_test extends uvm_test;
    fifo_env env;

    `uvm_component_utils(fifo_base_test)
    `NEW_CMP

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = fifo_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction
endclass


class fifo_wr_rd_test extends fifo_base_test;

  `uvm_component_utils(fifo_wr_rd_test)
  `NEW_CMP

  task run_phase(uvm_phase phase);

    fifo_wr_seq wr_seq;
    fifo_rd_seq rd_seq;

    phase.raise_objection(this);

    wr_seq = fifo_wr_seq::type_id::create("wr_seq");
    rd_seq = fifo_rd_seq::type_id::create("rd_seq");

    // Write 10 transactions
    wr_seq.wr_count = 10;
    wr_seq.start(env.w_agent.sqr);

    `uvm_info("TEST", "10 WRITE transactions completed", UVM_MEDIUM)

    // Allow write pointer synchronization
    #50;

    // Read 10 transactions
    rd_seq.rd_count = 10;
    rd_seq.start(env.r_agent.sqr);

    `uvm_info("TEST", "10 READ transactions completed", UVM_MEDIUM)

    // Allow final monitor and scoreboard updates
    #30;

    phase.drop_objection(this);

  endtask

endclass


class fifo_simultaneous_test extends fifo_base_test;
    `uvm_component_utils(fifo_simultaneous_test)
    `NEW_CMP

    task run_phase(uvm_phase phase);
        fifo_wr_seq wr_seq1, wr_seq2;
        fifo_rd_seq rd_seq;

        phase.raise_objection(this);

        wr_seq1 = fifo_wr_seq::type_id::create("wr_seq1");
        wr_seq2 = fifo_wr_seq::type_id::create("wr_seq2");
        rd_seq  = fifo_rd_seq::type_id::create("rd_seq");

        // First phase: write 8 transactions
        wr_seq1.wr_count = 8;
        wr_seq1.start(env.w_agent.sqr);

        // Second phase: perform 8 writes and 8 reads concurrently
        wr_seq2.wr_count = 8;
        rd_seq.rd_count  = 8;

        fork
            wr_seq2.start(env.w_agent.sqr);
            rd_seq.start(env.r_agent.sqr);
        join

        // Allow final monitor and scoreboard updates to complete
        #20;

        phase.drop_objection(this);
    endtask
endclass

class fifo_underflow_test extends fifo_base_test;
    `uvm_component_utils(fifo_underflow_test)
    `NEW_CMP

    task run_phase(uvm_phase phase);
        fifo_wr_seq wr_seq;
        fifo_rd_seq rd_seq;
        phase.raise_objection(this);

        wr_seq = fifo_wr_seq::type_id::create("wr_seq");
        rd_seq = fifo_rd_seq::type_id::create("rd_seq");

        wr_seq.wr_count = `FIFO_SIZE;
        wr_seq.start(env.w_agent.sqr);

        rd_seq.rd_count = `FIFO_SIZE + 1;
        rd_seq.start(env.r_agent.sqr);

        phase.drop_objection(this);
    endtask
endclass

class fifo_overflow_test extends fifo_base_test;
    `uvm_component_utils(fifo_overflow_test)
    `NEW_CMP

    task run_phase(uvm_phase phase);
        fifo_wr_seq wr_seq;
        fifo_rd_seq rd_seq;
        phase.raise_objection(this);

        wr_seq = fifo_wr_seq::type_id::create("wr_seq");
        rd_seq = fifo_rd_seq::type_id::create("rd_seq");

        wr_seq.wr_count = `FIFO_SIZE + 1;
        wr_seq.start(env.w_agent.sqr);

        rd_seq.rd_count = `FIFO_SIZE;
        rd_seq.start(env.r_agent.sqr);

        phase.drop_objection(this);
    endtask
endclass


class fifo_wr_rd_dly_test extends fifo_base_test;
    `uvm_component_utils(fifo_wr_rd_dly_test)
    `NEW_CMP

    task run_phase(uvm_phase phase);
        fifo_wr_dly_seq wr_seq;
        fifo_rd_dly_seq rd_seq;

        phase.raise_objection(this);

        wr_seq = fifo_wr_dly_seq::type_id::create("wr_seq");
        rd_seq = fifo_rd_dly_seq::type_id::create("rd_seq");

        // Write 16 transactions with random delays
        wr_seq.wr_count = `FIFO_SIZE;
        wr_seq.start(env.w_agent.sqr);

        // Read 16 transactions with random delays
        rd_seq.rd_count = `FIFO_SIZE;
        rd_seq.start(env.r_agent.sqr);

        phase.drop_objection(this);
    endtask
endclass

