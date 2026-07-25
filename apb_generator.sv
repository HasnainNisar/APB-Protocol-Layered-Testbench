// =============================================================================
// apb_generator.sv
// Generator
// Creates random apb_transaction objects and sends them to the Driver
// through a mailbox (a thread-safe queue used for communication between
// testbench components).
// =============================================================================
`include "apb_transaction.sv"

class apb_generator;

    // Mailbox used to send transactions to the Driver
    mailbox gen2drv;

    // How many transactions to generate
    int num_transactions;

    function new(mailbox gen2drv, int num_transactions);
        this.gen2drv          = gen2drv;
        this.num_transactions = num_transactions;
    endfunction

    task run();
        apb_transaction tr;

        for (int i = 0; i < num_transactions; i++) begin
            tr = new();

            tr.manual_randomize();

            tr.display("GENERATOR");

            // Send the transaction into the mailbox for the Driver to pick up
            gen2drv.put(tr);
        end

        $display("[GENERATOR] Done generating %0d transactions.", num_transactions);
    endtask

endclass