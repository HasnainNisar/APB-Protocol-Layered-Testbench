// =============================================================================
// apb_scoreboard.sv
// Scoreboard
// Keeps a reference copy of memory. For every WRITE, it updates its own
// copy. For every READ, it compares the DUT's returned data against its
// own copy and reports PASS/FAIL.
// =============================================================================

`include "apb_transaction.sv"

class apb_scoreboard;

    mailbox mon2scb;

    // Reference model of the memory ? same size as the DUT's memory
    logic [31:0] ref_mem [0:255];

    int pass_count;
    int fail_count;

    function new(mailbox mon2scb);
        this.mon2scb   = mon2scb;
        this.pass_count = 0;
        this.fail_count = 0;

        // Initialize reference memory to 0, same as DUT after reset
        for (int i = 0; i < 256; i++) begin
            ref_mem[i] = 32'h0;
        end
    endfunction

    task run();
        apb_transaction tr;

        forever begin
            mon2scb.get(tr);

            if (tr.write) begin
                // Update our reference copy to match what was written
                ref_mem[tr.addr] = tr.wdata;
                $display("[SCOREBOARD] WRITE addr=%0d data=%0h (reference updated)",
                           tr.addr, tr.wdata);
            end
            else begin
                // Check the read data against our reference copy
                if (tr.rdata === ref_mem[tr.addr]) begin
                    pass_count++;
                    $display("[SCOREBOARD] READ addr=%0d data=%0h -- PASS",
                               tr.addr, tr.rdata);
                end
                else begin
                    fail_count++;
                    $display("[SCOREBOARD] READ addr=%0d expected=%0h got=%0h -- FAIL",
                               tr.addr, ref_mem[tr.addr], tr.rdata);
                end
            end
        end
    endtask

    function void report();
        $display("=====================================");
        $display("SCOREBOARD FINAL REPORT: PASS=%0d  FAIL=%0d", pass_count, fail_count);
        $display("=====================================");
    endfunction

endclass