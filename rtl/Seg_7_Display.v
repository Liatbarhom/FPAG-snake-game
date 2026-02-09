`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
// 
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: Seg_7_Display
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module Seg_7_Display(
    input [15:0] x,      // 16-bit input value to display
    input clk,           // Clock signal
    input clr,           // Clear/reset signal
    output reg [6:0] a_to_g,  // 7-segment display segments
    output reg [3:0] an,      // 7-segment display anodes
    output reg dp            // Decimal point
);

    // Internal signals
    reg [1:0] s;              // 2-bit counter for selecting display digit
    reg [3:0] digit;          // Current digit to display
    reg [19:0] clkdiv;        // Clock divider for display refresh
    
    // Clock divider logic
    always @(posedge clk or posedge clr) begin
        if (clr)
            clkdiv <= 0;
        else
            clkdiv <= clkdiv + 1;
    end
    
    // Use MSBs of clock divider for digit selection
    always @* begin
        s = clkdiv[19:18];
    end
    
    // Digit selection logic
    always @* begin
        case(s)
            0: digit = x[3:0];    // Least significant digit
            1: digit = x[7:4];    // Second digit
            2: digit = x[11:8];   // Third digit
            3: digit = x[15:12];  // Most significant digit
            default: digit = 4'h0;
        endcase
    end
    
    // Anode control logic - active LOW
    always @* begin
        an = 4'b1111;  // All anodes off by default
        an[s] = 0;     // Enable just one anode at a time
    end
    
    // Decimal point control - active LOW
    always @* begin
        dp = 1'b1;     // Decimal point off by default
    end
    
    // 7-segment display decoder - CORRECTED VALUES FOR BASYS3 (COMMON ANODE - ACTIVE LOW)
    always @* begin
        case(digit)
            4'h0: a_to_g = 7'b1000000;  // "0" - gfedcba segments (active LOW)
            4'h1: a_to_g = 7'b1111001;  // "1"
            4'h2: a_to_g = 7'b0100100;  // "2"
            4'h3: a_to_g = 7'b0110000;  // "3"
            4'h4: a_to_g = 7'b0011001;  // "4"
            4'h5: a_to_g = 7'b0010010;  // "5"
            4'h6: a_to_g = 7'b0000010;  // "6"
            4'h7: a_to_g = 7'b1111000;  // "7"
            4'h8: a_to_g = 7'b0000000;  // "8"
            4'h9: a_to_g = 7'b0010000;  // "9"
            4'hA: a_to_g = 7'b0001000;  // "A"
            4'hB: a_to_g = 7'b0000011;  // "b"
            4'hC: a_to_g = 7'b1000110;  // "C"
            4'hD: a_to_g = 7'b0100001;  // "d"
            4'hE: a_to_g = 7'b0000110;  // "E"
            4'hF: a_to_g = 7'b0001110;  // "F"
            default: a_to_g = 7'b1111111;
        endcase
    end
    
endmodule