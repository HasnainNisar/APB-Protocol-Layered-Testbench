// =============================================================================
// apb_monitor.sv
// Monitor
// Passively watches the APB bus (never drives anything) and captures
// completed transactions, sending them to the Scoreboard for checking.
// =============================================================================

`include "apb_transaction.sv"

class apb_monitor;

    virtual apb_if.MONITOR vif;
    mailbox mon2scb;

    function new(virtual apb_if.MONITOR vif, mailbox mon2scb);
        this.vif     = vif;
        this.mon2scb = mon2scb;
    endfunction

    
             task run();
        apb_transaction tr;

        forever begin
            @(negedge vif.PCLK);

            if (vif.PSEL && vif.PENABLE) begin
                tr = new();
                tr.write = vif.PWRITE;
                tr.addr  = vif.PADDR;

                if (vif.PWRITE) begin
                    tr.wdata = vif.PWDATA;
                    tr.display("MONITOR");
                    mon2scb.put(tr);
                end
                else begin
                    // Wait one more cycle for the registered read data
                    // to become valid, same reason as in the Driver.
                    @(negedge vif.PCLK);
                    tr.rdata = vif.PRDATA;
                    tr.display("MONITOR");
                    mon2scb.put(tr);
                end
            end
        end
    endtask

endclass
