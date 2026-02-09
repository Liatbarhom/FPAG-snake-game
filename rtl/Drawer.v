`timescale 1ns / 1ps

module Drawer(
    input clk,                // Pixel clock
    input reset,              // Reset signal
    input [10:0] XCoord,      // Current X coordinate
    input [10:0] YCoord,      // Current Y coordinate
    input btnL, btnR, btnU, btnD, // Control buttons
    input [15:0] sw,          // Switches for color control
    output reg [11:0] pixel_color // 12-bit color output (4R, 4G, 4B)
);

    // Rectangle parameters - all in the same clock domain
    reg [10:0] rect_x = 390;      // Rectangle left position
    reg [10:0] rect_y = 290;      // Rectangle top position
    reg [10:0] rect_width = 8;   // Rectangle width
    reg [10:0] rect_height = 8;  // Rectangle height
    reg [11:0] rect_color = 12'hF00; // Rectangle color (4R, 4G, 4B)

    // Store previous button states to detect rising edges
    reg btnL_prev = 0;
    reg btnR_prev = 0;
    reg btnU_prev = 0;
    reg btnD_prev = 0;
    
    // Button debounce counter
    reg [19:0] debounce_counter = 0;
    
    // Update rectangle position based on button presses
    always @(posedge clk) begin
        if (reset) begin
            rect_x <= 390;
            rect_y <= 290;
            rect_width <= 8;
            rect_height <= 8;
            rect_color <= 12'hF00;
            btnL_prev <= 0;
            btnR_prev <= 0;
            btnU_prev <= 0;
            btnD_prev <= 0;
            debounce_counter <= 0;
        end else begin
            // Increment debounce counter
            debounce_counter <= debounce_counter + 1;
            
            // Update button states every ~5ms for debouncing
            if (debounce_counter == 0) begin
                // Store previous button states
                btnL_prev <= btnL;
                btnR_prev <= btnR;
                btnU_prev <= btnU;
                btnD_prev <= btnD;
                
                // Rising edge detection (button just pressed)
                // Expand left (decrease x, increase width) on button press
                if (btnL && !btnL_prev && rect_x > 0) begin
                    if (rect_x >= 8) begin
                        rect_x <= rect_x - 8;
                        rect_width <= rect_width + 8;
                    end else begin
                        rect_x <= 0;
                        rect_width <= rect_width + rect_x;
                    end
                end
                
                // Expand right (increase width only) on button press
                if (btnR && !btnR_prev && rect_x + rect_width < 800) begin
                    if (rect_x + rect_width + 8 <= 800) begin
                        rect_width <= rect_width + 8;
                    end else begin
                        rect_width <= 800 - rect_x;
                    end
                end
                
                // Expand up (decrease y, increase height) on button press
                if (btnU && !btnU_prev && rect_y > 0) begin
                    if (rect_y >= 8) begin
                        rect_y <= rect_y - 8;
                        rect_height <= rect_height + 8;
                    end else begin
                        rect_y <= 0;
                        rect_height <= rect_height + rect_y;
                    end
                end
                
                // Expand down (increase height only) on button press
                if (btnD && !btnD_prev && rect_y + rect_height < 600) begin
                    if (rect_y + rect_height + 8 <= 600) begin
                        rect_height <= rect_height + 8;
                    end else begin
                        rect_height <= 600 - rect_y;
                    end
                end
                
                // Set color directly from switches
                rect_color <= {sw[11:8], sw[7:4], sw[3:0]};
            end
        end
    end

    // Generate pixel color based on current coordinates
    always @(posedge clk) begin
        if (reset) begin
            pixel_color <= 12'h000;
        end else begin
            if (XCoord >= rect_x && XCoord < rect_x + rect_width &&
                YCoord >= rect_y && YCoord < rect_y + rect_height) begin
                // Inside rectangle - use the color from switches
                pixel_color <= rect_color;
            end else begin
                // Background color (black)
                pixel_color <= 12'h000;
            end
        end
    end

endmodule