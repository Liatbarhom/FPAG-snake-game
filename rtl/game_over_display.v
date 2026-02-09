`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
//
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: game_over_display
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: FIXED Game Over Screen - Removed unnecessary score inputs
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module game_over_display(
    input wire clk,              // Pixel clock
    input wire reset,            // Reset signal
    input wire [10:0] x_coord,   // Current X coordinate
    input wire [10:0] y_coord,   // Current Y coordinate
    input wire [7:0] final_score, // Final score (keeping for compatibility)
    input wire [7:0] high_score,  // High score (keeping for compatibility)
    output reg [11:0] pixel_color // 12-bit color output
);

    // Colors - only what you requested
    localparam BLACK = 12'h000;
    localparam WHITE = 12'hFFF;
    localparam BLUE = 12'h00F;
    localparam YELLOW = 12'hFF0;
    
    // Game over box dimensions
    localparam BOX_LEFT = 150;
    localparam BOX_RIGHT = 650;
    localparam BOX_TOP = 100;
    localparam BOX_BOTTOM = 500;
    
    // Register inputs for timing
    reg [10:0] x_reg, y_reg;
    
    always @(posedge clk) begin
        if (reset) begin
            x_reg <= 0;
            y_reg <= 0;
        end else begin
            x_reg <= x_coord;
            y_reg <= y_coord;
        end
    end
    
    // Position calculations
    wire in_box = (x_reg >= BOX_LEFT) && (x_reg < BOX_RIGHT) && 
                  (y_reg >= BOX_TOP) && (y_reg < BOX_BOTTOM);
    
    // White frame only around the box
    wire box_border = in_box && 
                     ((x_reg < BOX_LEFT + 10) || (x_reg >= BOX_RIGHT - 10) ||
                      (y_reg < BOX_TOP + 10) || (y_reg >= BOX_BOTTOM - 10));
    
    // FIXED "GAME OVER" text - using clear block letters like the working version
    wire game_text_area = (x_reg >= 250) && (x_reg < 550) && 
                         (y_reg >= 200) && (y_reg < 280);
    
    // Create clear "GAME OVER" letters using simple rectangles
    wire g_letter = game_text_area && (x_reg >= 260) && (x_reg < 300) &&
                   (((y_reg >= 210) && (y_reg < 220)) || // Top
                    ((y_reg >= 240) && (y_reg < 250)) || // Middle
                    ((y_reg >= 260) && (y_reg < 270)) || // Bottom
                    ((x_reg >= 260) && (x_reg < 270)) || // Left side
                    ((x_reg >= 280) && (x_reg < 290) && (y_reg >= 240))); // Right bottom
    
    wire a_letter = game_text_area && (x_reg >= 310) && (x_reg < 350) &&
                   (((y_reg >= 210) && (y_reg < 220)) || // Top
                    ((y_reg >= 240) && (y_reg < 250)) || // Middle
                    ((x_reg >= 310) && (x_reg < 320)) || // Left side
                    ((x_reg >= 340) && (x_reg < 350))); // Right side
    
    wire m_letter = game_text_area && (x_reg >= 360) && (x_reg < 400) &&
                   (((x_reg >= 360) && (x_reg < 370)) || // Left side
                    ((x_reg >= 390) && (x_reg < 400)) || // Right side
                    ((x_reg >= 375) && (x_reg < 385) && (y_reg >= 210) && (y_reg < 230))); // Middle peak
    
    wire e_letter = game_text_area && (x_reg >= 410) && (x_reg < 450) &&
                   (((y_reg >= 210) && (y_reg < 220)) || // Top
                    ((y_reg >= 240) && (y_reg < 250)) || // Middle
                    ((y_reg >= 260) && (y_reg < 270)) || // Bottom
                    ((x_reg >= 410) && (x_reg < 420))); // Left side
    
    // "OVER" text below "GAME"
    wire over_text_area = (x_reg >= 250) && (x_reg < 550) && 
                         (y_reg >= 290) && (y_reg < 370);
    
    wire o_letter = over_text_area && (x_reg >= 260) && (x_reg < 300) &&
                   (((y_reg >= 300) && (y_reg < 310)) || // Top
                    ((y_reg >= 350) && (y_reg < 360)) || // Bottom
                    ((x_reg >= 260) && (x_reg < 270)) || // Left side
                    ((x_reg >= 290) && (x_reg < 300))); // Right side
    
    wire v_letter = over_text_area && (x_reg >= 310) && (x_reg < 350) &&
                   (((x_reg >= 310) && (x_reg < 320) && (y_reg < 340)) || // Left side
                    ((x_reg >= 340) && (x_reg < 350) && (y_reg < 340)) || // Right side
                    ((x_reg >= 325) && (x_reg < 335) && (y_reg >= 340))); // Bottom center
    
    wire e2_letter = over_text_area && (x_reg >= 360) && (x_reg < 400) &&
                    (((y_reg >= 300) && (y_reg < 310)) || // Top
                     ((y_reg >= 325) && (y_reg < 335)) || // Middle
                     ((y_reg >= 350) && (y_reg < 360)) || // Bottom
                     ((x_reg >= 360) && (x_reg < 370))); // Left side
    
    wire r_letter = over_text_area && (x_reg >= 410) && (x_reg < 450) &&
                   (((y_reg >= 300) && (y_reg < 310)) || // Top
                    ((y_reg >= 325) && (y_reg < 335)) || // Middle
                    ((x_reg >= 410) && (x_reg < 420)) || // Left side
                    ((x_reg >= 440) && (x_reg < 450) && (y_reg <= 325)) || // Right top
                    ((x_reg >= 430) && (x_reg < 450) && (y_reg >= 335))); // Right bottom diagonal
    
    wire game_over_text = g_letter || a_letter || m_letter || e_letter || 
                         o_letter || v_letter || e2_letter || r_letter;
    
    // Generate pixel color
    always @(posedge clk) begin
        if (reset) begin
            pixel_color <= BLACK;
        end else begin
            if (game_over_text) begin
                pixel_color <= YELLOW;         // Clear "GAME OVER" text in yellow
            end else if (box_border) begin
                pixel_color <= WHITE;          // White frame around box
            end else if (in_box) begin
                pixel_color <= BLUE;           // Blue background inside box
            end else begin
                pixel_color <= BLACK;         // Black outside box
            end
        end
    end
    
endmodule
