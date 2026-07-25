// =============================================================================
// apb_slave.sv
// APB Slave Memory (Design Under Test)
// 256 locations, 32-bit wide. Synchronous read/write. Reset clears memory.
// =============================================================================

module apb_slave (
    apb_if.SLAVE bus
);

    // 256 memory locations, each 32 bits wide
    logic [31:0] mem [0:255];

    integer i;

    always_ff @(posedge bus.PCLK or negedge bus.PRESETn) begin
        if (!bus.PRESETn) begin
            // Reset: clear memory and outputs
            for (i = 0; i < 256; i = i + 1) begin
                mem[i] <= 32'h0;
            end
            bus.PRDATA <= 32'h0;
            bus.PREADY <= 1'b0;
        end
        else begin
            // Default: not ready unless we are in ACCESS phase
            bus.PREADY <= 1'b0;

            // ACCESS phase: PSEL=1 and PENABLE=1 means the transfer completes now
            if (bus.PSEL && bus.PENABLE) begin
                bus.PREADY <= 1'b1;

                if (bus.PWRITE) begin
                    // Write operation
                    mem[bus.PADDR] <= bus.PWDATA;
                end
                else begin
                    // Read operation
                    bus.PRDATA <= mem[bus.PADDR];
                end
            end
        end
    end

endmodule
