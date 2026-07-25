`ifndef APB_TRANSACTION_SV
`define APB_TRANSACTION_SV

// =============================================================================
// apb_transaction.sv
// Transaction Class
// Represents ONE APB transfer (either a read or a write).
// The Generator creates random objects of this class and sends them
// to the Driver, which then drives them onto the actual bus signals.
// =============================================================================
class apb_transaction;
    // Randomizable fields ? the Generator will fill these with random values
    rand bit [7:0]  addr;
    rand bit [31:0] wdata;
    rand bit        write;   // 1 = write operation, 0 = read operation

    // Filled in AFTER the transfer completes (by Driver or Monitor)
    bit [31:0] rdata;

    // Keep the address range small on purpose (0-15) so that read-after-write
    // checks in the Scoreboard are easy to verify by hand while debugging.
    constraint addr_range_c {
        addr inside {[0:15]};
    }

    // Manual randomization using $urandom ? works without a license,
    // unlike the built-in randomize() which needs Questasim.
    function void manual_randomize();
        addr  = $urandom_range(0, 15);
        wdata = $urandom;
        write = $urandom_range(0, 1);
    endfunction

    // Simple function to print a transaction ? very useful for debugging
    function void display(string tag = "");
        $display("[%s] write=%0b addr=%0d wdata=%0h rdata=%0h",
                   tag, write, addr, wdata, rdata);
    endfunction
endclass

`endif
