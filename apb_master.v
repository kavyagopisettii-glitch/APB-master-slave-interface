`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.11.2026 14:23:39
// Design Name: 
// Module Name: apb_master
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


module apb_master(
    input wire PCLK,
    input wire PRESETn,

    input wire start,
    input wire wr,
    input wire [7:0] addr,
    input wire [31:0] wdata,

    input wire [31:0] PRDATA,
    input wire PREADY,
    input wire PSLVERR,

    output reg [7:0] PADDR,
    output reg PSEL,
    output reg PENABLE,
    output reg PWRITE,
    output reg [31:0] PWDATA,

    output reg [31:0] rdata,
    output reg done,
    output reg error,
    output wire busy
);

    localparam IDLE   = 2'b00;
    localparam SETUP  = 2'b01;
    localparam ACCESS = 2'b10;

    reg [1:0] state;

    assign busy = (state != IDLE);

    // State transition and transaction control
    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin
            state   <= IDLE;
            PADDR   <= 0;
            PWDATA  <= 0;
            PWRITE  <= 0;
            rdata   <= 0;
            done    <= 0;
            error   <= 0;
        end

        else begin

            done <= 1'b0;

            case (state)

                IDLE: begin
                    if (start) begin

                        PADDR  <= addr;
                        PWDATA <= wdata;
                        PWRITE <= wr;

                        error <= 1'b0;
                        state <= SETUP;
                    end
                end

                SETUP: begin
                    state <= ACCESS;
                end

                ACCESS: begin

                    if (PREADY) begin

                        if (!PWRITE)
                            rdata <= PRDATA;

                        error <= PSLVERR;
                        done <= 1'b1;

                        state <= IDLE;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

    // APB control signals
    always @(*) begin

        PSEL = 1'b0;
        PENABLE = 1'b0;

        case (state)

            IDLE: begin
                PSEL = 1'b0;
                PENABLE = 1'b0;
            end

            SETUP: begin
                PSEL = 1'b1;
                PENABLE = 1'b0;
            end

            ACCESS: begin
                PSEL = 1'b1;
                PENABLE = 1'b1;
            end

            default: begin
                PSEL = 1'b0;
                PENABLE = 1'b0;
            end

        endcase
    end

endmodule

