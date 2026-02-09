`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.05.2025 18:49:26
// Design Name: 
// Module Name: bcd_converter_tb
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


module bcd_converter_tb;

    // Inputs
    reg [7:0] binary_in;

    // Outputs
    wire [11:0] bcd_out;

    // Instantiate the Unit Under Test (UUT)
    bcd_converter uut (
        .binary_in(binary_in),
        .bcd_out(bcd_out)
    );

    initial begin

        // Test values 
        binary_in = 0;    #10;
        binary_in = 5;    #10;
        binary_in = 12;    #10;
        binary_in = 37;   #10;
        binary_in = 99;   #10;
        binary_in = 112;   #10;
        binary_in = 201;   #10;

        #10 $finish;
    end

endmodule
