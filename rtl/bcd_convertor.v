`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
//
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: bcd_converter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: FIXED Binary to BCD converter - supports 0-255 with proper 4-digit output
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module bcd_converter(
    input wire [7:0] binary_in,    // 8-bit binary input (0-255)
    output reg [15:0] bcd_out      // 16-bit BCD output: [15:12]=hundreds, [11:8]=tens, [7:4]=ones, [3:0]=unused
);

    // Enhanced BCD conversion for 0-255 range
    always @(*) begin
        if (binary_in >= 200) begin
            bcd_out[15:12] = 4'd2;                    // Hundreds digit = 2
            bcd_out[11:8] = (binary_in - 200) / 10;  // Tens digit
            bcd_out[7:4] = (binary_in - 200) % 10;   // Ones digit
            bcd_out[3:0] = 4'd0;                      // Unused
        end else if (binary_in >= 100) begin
            bcd_out[15:12] = 4'd1;                    // Hundreds digit = 1
            bcd_out[11:8] = (binary_in - 100) / 10;  // Tens digit
            bcd_out[7:4] = (binary_in - 100) % 10;   // Ones digit
            bcd_out[3:0] = 4'd0;                      // Unused
        end else begin
            bcd_out[15:12] = 4'd0;                    // Hundreds digit = 0
            bcd_out[11:8] = binary_in / 10;          // Tens digit
            bcd_out[7:4] = binary_in % 10;           // Ones digit
            bcd_out[3:0] = 4'd0;                      // Unused
        end
    end
    
endmodule
