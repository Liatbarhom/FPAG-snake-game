`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
//
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: keyboard_controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Keyboard controller with CORRECT scan codes from image
//              4 = Left, 6 = Right, 8 = Up, 5 = Down
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module keyboard_controller(
    input wire clk,           // System clock
    input wire reset,         // System reset
    input wire PS2Clk,        // PS/2 clock
    input wire PS2Data,       // PS/2 data
    output reg [1:0] direction // Current snake direction: 0=UP, 1=RIGHT, 2=DOWN, 3=LEFT
);

    // Direction parameters - use 2-bit encoding
    parameter UP = 2'b00;
    parameter RIGHT = 2'b01;
    parameter DOWN = 2'b10;
    parameter LEFT = 2'b11;
    
    // Keyboard scan codes - CORRECTED based on your testing
    parameter KEY_UP = 8'h75;    // numpad 8 (scan code 75)
    parameter KEY_DOWN = 8'h73;  // numpad 5 (scan code 73 - FIXED)
    parameter KEY_LEFT = 8'h6B;  // numpad 4 (scan code 6B) 
    parameter KEY_RIGHT = 8'h74; // numpad 6 (scan code 74)
    
    // PS/2 interface signals
    wire [7:0] scancode;
    wire keyPressed;
    
    // Instantiate PS/2 Interface module with active-low reset
    Ps2_Interface ps2_unit(
        .RST(~reset),
        .PS2_CLK(PS2Clk),
        .PS2_Data(PS2Data),
        .scancode(scancode),
        .keyPressed(keyPressed)
    );
    
    // Store current direction to prevent 180-degree turns
    reg [1:0] current_direction;
    
    // Process keyboard input
    always @(posedge clk) begin
        if (reset) begin
            direction <= RIGHT;        // Initial direction (start moving right)
            current_direction <= RIGHT;
        end
        else if (keyPressed) begin
            case (scancode)
                KEY_UP: begin  // Numpad 8 - Move Up
                    if (current_direction != DOWN) begin  // Prevent 180-degree turn
                        direction <= UP;
                        current_direction <= UP;
                    end
                end
                
                KEY_DOWN: begin  // Numpad 5 - Move Down (FIXED scan code)
                    if (current_direction != UP) begin
                        direction <= DOWN;
                        current_direction <= DOWN;
                    end
                end
                
                KEY_LEFT: begin  // Numpad 4 - Move Left
                    if (current_direction != RIGHT) begin
                        direction <= LEFT;
                        current_direction <= LEFT;
                    end
                end
                
                KEY_RIGHT: begin  // Numpad 6 - Move Right
                    if (current_direction != LEFT) begin
                        direction <= RIGHT;
                        current_direction <= RIGHT;
                    end
                end
                
                default: begin
                    // No change for other keys
                end
            endcase
        end
    end
    
endmodule
