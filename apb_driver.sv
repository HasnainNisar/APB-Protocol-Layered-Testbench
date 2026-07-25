// =============================================================================
// apb_driver.sv
// Driver
// Picks up transactions from the Generator (via mailbox) and drives them
// onto the actual APB interface signals, following the Setup -> Access
// two-phase protocol shown in the lab manual.
// =============================================================================

`include "apb_transaction.sv"

class apb_driver;

    virtual apb_if.MASTER vif;
    mailbox gen2drv;

    function new(virtual apb_if.MASTER vif, mailbox gen2drv);
        this.vif     = vif;
        this.gen2drv = gen2drv;
    endfunction

    task run();
        apb_transaction tr;

        // Start with the bus idle
        vif.PSEL    = 0;
        vif.PENABLE = 0;

        forever begin
            gen2drv.get(tr);

            @(posedge vif.PCLK);

            // ---- Cycle T1: SETUP phase ----
            vif.PSEL    = 1;
            vif.PENABLE = 0;
            vif.PWRITE  = tr.write;
            vif.PADDR   = tr.addr;
            if (tr.write) begin
                vif.PWDATA = tr.wdata;
            end

            @(posedge vif.PCLK);

            // ---- Cycle T2: ACCESS phase ----
            vif.PENABLE = 1;

            @(posedge vif.PCLK);

            // Our slave registers its output with 1 cycle of delay,
            // so wait a little longer before reading ? otherwise we'd
            // read stale (old) data.
            @(negedge vif.PCLK);

            if (!tr.write) begin
                tr.rdata = vif.PRDATA;
            end
            tr.display("DRIVER");

            // ---- Return to IDLE before the next transaction ----
            vif.PSEL    = 0;
            vif.PENABLE = 0;
        end
    endtask

endclass
