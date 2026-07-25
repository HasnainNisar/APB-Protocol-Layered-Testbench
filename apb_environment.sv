// =============================================================================
// apb_environment.sv
// Environment
// Creates and connects all testbench components together:
// Generator -> (mailbox) -> Driver -> DUT -> Monitor -> (mailbox) -> Scoreboard
// =============================================================================
`include "apb_transaction.sv"
`include "apb_generator.sv"
`include "apb_driver.sv"
`include "apb_monitor.sv"
`include "apb_scoreboard.sv"

class apb_environment;

    apb_generator  gen;
    apb_driver     drv;
    apb_monitor    mon;
    apb_scoreboard scb;

    mailbox gen2drv;
    mailbox mon2scb;

    virtual apb_if.MASTER  mvif;
    virtual apb_if.MONITOR monvif;

    int num_transactions;

    function new(virtual apb_if.MASTER mvif, virtual apb_if.MONITOR monvif, int num_transactions);
        this.mvif             = mvif;
        this.monvif           = monvif;
        this.num_transactions = num_transactions;

        // Mailboxes for communication between components
        gen2drv = new();
        mon2scb = new();

        // Build all components, wiring them together
        gen = new(gen2drv, num_transactions);
        drv = new(mvif, gen2drv);
        mon = new(monvif, mon2scb);
        scb = new(mon2scb);
    endfunction

    task run();
        // Driver, Monitor, Scoreboard run forever in parallel background threads
        fork
            drv.run();
            mon.run();
            scb.run();
        join_none

        // Generator runs and finishes after producing num_transactions
        gen.run();

        // Wait long enough for ALL transactions to finish processing.
        // Each transaction takes 3 clock cycles in the Driver (setup + access + idle),
        // so we scale the wait with num_transactions, plus extra margin.
     repeat (num_transactions * 5 + 10) @(posedge mvif.PCLK);

        scb.report();
    endtask

endclass
