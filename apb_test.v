`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.11.2026 14:33:42
// Design Name: 
// Module Name: apb_test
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


module apb_test;

    reg PCLK;
    reg PRESETn;

    reg start;
    reg wr;
    reg [7:0] addr;
    reg [31:0] wdata;

    wire [31:0] rdata;
    wire done;
    wire error;
    wire busy;

    apb_top dut (

        .PCLK(PCLK),
        .PRESETn(PRESETn),

        .start(start),
        .wr(wr),
        .addr(addr),
        .wdata(wdata),

        .rdata(rdata),
        .done(done),
        .error(error),
        .busy(busy)
    );

   
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

   
    task apb_transaction;

        input write;
        input [7:0] address;
        input [31:0] data;
        input [31:0] expected_data;
        input expected_error;

        begin

            @(negedge PCLK);

            wr = write;
            addr = address;
            wdata = data;
            start = 1;

            @(negedge PCLK);
            start = 0;

            wait(done == 1);

            if (error !== expected_error) begin
                $display("FAIL: Error mismatch at address %h", address);
                $finish;
            end

            if (!write && !expected_error) begin

                if (rdata === expected_data)
                    $display("PASS: Read address=%h data=%h",
                             address, rdata);

                else begin
                    $display("FAIL: Address=%h Expected=%h Actual=%h",
                             address, expected_data, rdata);
                    $finish;
                end
            end

            else if (write && !expected_error)
                $display("PASS: Write address=%h data=%h",
                         address, data);

            else
                $display("PASS: Invalid address error detected");

            @(negedge PCLK);

        end

    endtask

   
    initial begin

        PRESETn = 0;
        start = 0;
        wr = 0;
        addr = 0;
        wdata = 0;

        #20;
        PRESETn = 1;

        $display("--------------------------------");
        $display("APB MASTER SLAVE VERIFICATION");
        $display("--------------------------------");

      
        apb_transaction(1, 8'h00,
                        32'h12345678, 0, 0);

        
        apb_transaction(0, 8'h00,
                        0, 32'h12345678, 0);

    
        apb_transaction(1, 8'h04,
                        32'hAABBCCDD, 0, 0);

        
        apb_transaction(0, 8'h04,
                        0, 32'hAABBCCDD, 0);

        
        apb_transaction(0, 8'h10,
                        0, 0, 1);

        $display("--------------------------------");
        $display("ALL TESTS COMPLETED");
        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule
