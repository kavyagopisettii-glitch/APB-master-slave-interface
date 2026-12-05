`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.11.2026 14:29:22
// Design Name: 
// Module Name: apb_slave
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



module apb_slave (
    input wire PCLK,
    input wire PRESETn,

    input wire [7:0] PADDR,
    input wire PSEL,
    input wire PENABLE,
    input wire PWRITE,
    input wire [31:0] PWDATA,

    output reg [31:0] PRDATA,
    output wire PREADY,
    output wire PSLVERR
);

    reg [31:0] mem [0:3];

    reg [1:0] wait_count;

    wire valid_addr;

    // Valid register addresses: 00, 04, 08, 0C
    assign valid_addr =
        (PADDR[7:4] == 4'b0000) &&
        (PADDR[1:0] == 2'b00);

    // Generate two wait cycles
    assign PREADY = (wait_count == 2);

    // Invalid address response
    assign PSLVERR =
        PSEL && PENABLE && !valid_addr;

    // Wait state counter
    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn)
            wait_count <= 0;

        else if (PSEL && PENABLE) begin
            if (wait_count < 2)
                wait_count <= wait_count + 1'b1;
        end

        else
            wait_count <= 0;

    end

    // Write operation
    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin
            mem[0] <= 0;
            mem[1] <= 0;
            mem[2] <= 0;
            mem[3] <= 0;
        end

        else if (PSEL && PENABLE &&
                 PREADY && PWRITE && valid_addr) begin

            mem[PADDR[3:2]] <= PWDATA;

        end
    end

    // Read operation
    always @(*) begin

        PRDATA = 32'b0;

        if (PSEL && PENABLE && !PWRITE && valid_addr) begin

            case (PADDR[3:2])

                2'b00: PRDATA = mem[0];
                2'b01: PRDATA = mem[1];
                2'b10: PRDATA = mem[2];
                2'b11: PRDATA = mem[3];

                default: PRDATA = 0;

            endcase
        end
    end

endmodule

 