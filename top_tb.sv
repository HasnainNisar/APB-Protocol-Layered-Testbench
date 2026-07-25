
// =============================================================================
// top_tb.sv
// Top-Level Testbench
// Generates clock and reset, instantiates the interface and the DUT,
// creates the Environment, and runs the test.
// =============================================================================

`include "apb_environment.sv"

module top_tb;

    logic PCLK;
    logic PRESETn;

    // Instantiate the interface, connecting it to our clock and reset
    apb_if bus (.PCLK(PCLK), .PRESETn(PRESETn));

    // Instantiate the DUT (Slave), connecting it to the Slave modport
    apb_slave dut (.bus(bus.SLAVE));

    // ---- Clock generation: 10ns period (100 MHz) ----
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    // ---- Reset generation ----
    initial begin
        PRESETn = 0;
        repeat (3) @(posedge PCLK);
        PRESETn = 1;
    end

    // ---- Run the test ----
    apb_environment env;

    initial begin
        // Wait for reset to finish before starting the test
        wait (PRESETn == 1);
        @(posedge PCLK);

        // Create environment: pass Master view (for Driver) and Monitor view (for Monitor)
        env = new(bus.MASTER, bus.MONITOR, 20);   // 20 = number of transactions to generate

        env.run();

        $display("=====================================");
        $display("SIMULATION FINISHED");
        $display("=====================================");
        $finish;
    end

endmodule