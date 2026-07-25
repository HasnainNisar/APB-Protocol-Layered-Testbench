// =============================================================================
// apb_if.sv
// APB (Advanced Peripheral Bus) Interface
// Groups all APB signals together and provides separate "views" (modports)
// for the Master side and the Slave side of the bus.
// =============================================================================

interface apb_if (input logic PCLK, input logic PRESETn);

    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [7:0]  PADDR;
    logic [31:0] PWDATA;
    logic [31:0] PRDATA;
    logic        PREADY;

    // Master modport: driver will use this view.
    // Master drives PSEL, PENABLE, PWRITE, PADDR, PWDATA
    // Master reads back PRDATA, PREADY
    modport MASTER (
        input  PCLK,
        input  PRESETn,
        output PSEL,
        output PENABLE,
        output PWRITE,
        output PADDR,
        output PWDATA,
        input  PRDATA,
        input  PREADY
    );

    // Slave modport: DUT will use this view.
    // Slave reads PSEL, PENABLE, PWRITE, PADDR, PWDATA
    // Slave drives PRDATA, PREADY
    modport SLAVE (
        input  PCLK,
        input  PRESETn,
        input  PSEL,
        input  PENABLE,
        input  PWRITE,
        input  PADDR,
        input  PWDATA,
        output PRDATA,
        output PREADY
    );

    // Monitor modport: monitor only watches, never drives anything.
    modport MONITOR (
        input PCLK,
        input PRESETn,
        input PSEL,
        input PENABLE,
        input PWRITE,
        input PADDR,
        input PWDATA,
        input PRDATA,
        input PREADY
    );

endinterface
