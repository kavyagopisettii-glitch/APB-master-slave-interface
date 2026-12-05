`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.11.2026 14:31:18
// Design Name: 
// Module Name: apb_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module apb_top(
    input wire PCLK,
    input wire PRESETn,

    input wire start,
    input wire wr,
    input wire [7:0] addr,
    input wire [31:0] wdata,

    output wire [31:0] rdata,
    output wire done,
    output wire error,
    output wire busy
);

    wire [7:0] PADDR;
    wire PSEL;
    wire PENABLE;
    wire PWRITE;
    wire [31:0] PWDATA;

    wire [31:0] PRDATA;
    wire PREADY;
    wire PSLVERR;

    // APB Master
    apb_master master_inst (

        .PCLK(PCLK),
        .PRESETn(PRESETn),

        .start(start),
        .wr(wr),
        .addr(addr),
        .wdata(wdata),

        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),

        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),

        .rdata(rdata),
        .done(done),
        .error(error),
        .busy(busy)
    );

    // APB Slave
    apb_slave slave_inst (

        .PCLK(PCLK),
        .PRESETn(PRESETn),

        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),

        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

endmodule
