`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
// 
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: snake_drawer
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: FINAL snake drawer - supports full 100 segment snake
//              ONLY CHANGE: Snake is now blue instead of green
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module snake_drawer(
    input wire clk,                      // Pixel clock
    input wire reset,                    // Reset signal
    input wire [10:0] XCoord,            // Current X coordinate
    input wire [10:0] YCoord,            // Current Y coordinate
    input wire [999:0] snake_x_array,    // Snake X positions (100 positions ª 10 bits each)
    input wire [999:0] snake_y_array,    // Snake Y positions (100 positions ª 10 bits each)
    input wire [6:0] snake_length,       // Current snake length
    input wire [9:0] food_x,             // Food X position
    input wire [9:0] food_y,             // Food Y position
    input wire game_over,                // Game over flag
    input wire [7:0] score,              // Current score
    input wire [7:0] high_score,         // High score
    output reg [11:0] pixel_color        // 12-bit color output (4R, 4G, 4B)
);

    // Game parameters
    localparam SCREEN_WIDTH = 800;
    localparam SCREEN_HEIGHT = 600;
    
    // RGB Color values - ONLY CHANGE: Blue snake instead of green
    
    localparam BLACK = 12'h000;
    localparam WHITE = 12'hFFF;
    localparam RED = 12'hF00;
    localparam DARK_BLUE = 12'h00A;     
    localparam LIGHT_BLUE = 12'h00F;    
    localparam LIGHT_GREEN = 12'h0C0;
    localparam DARK_GREEN = 12'h0A0;
    
    // Pipeline stage 1: Input registration
    reg [10:0] x_reg1, y_reg1;
    reg [9:0] food_x_reg1, food_y_reg1;
    reg game_over_reg1;
    reg [7:0] score_reg1, high_score_reg1;
    reg [6:0] snake_length_reg1;
    
    always @(posedge clk) begin
        if (reset) begin
            x_reg1 <= 0; y_reg1 <= 0; food_x_reg1 <= 0; food_y_reg1 <= 0;
            game_over_reg1 <= 0; score_reg1 <= 0; high_score_reg1 <= 0; snake_length_reg1 <= 0;
        end else begin
            x_reg1 <= XCoord; y_reg1 <= YCoord; food_x_reg1 <= food_x; food_y_reg1 <= food_y;
            game_over_reg1 <= game_over; score_reg1 <= score; high_score_reg1 <= high_score;
            snake_length_reg1 <= snake_length;
        end
    end
    
    // Pipeline stage 2: Position calculation
    reg [9:0] grid_x_reg2, grid_y_reg2;
    reg border_reg2, food_reg2;
    reg game_over_reg2;
    reg [7:0] score_reg2, high_score_reg2;
    
    always @(posedge clk) begin
        if (reset) begin
            grid_x_reg2 <= 0; grid_y_reg2 <= 0; border_reg2 <= 0; food_reg2 <= 0;
            game_over_reg2 <= 0; score_reg2 <= 0; high_score_reg2 <= 0;
        end else begin
            grid_x_reg2 <= x_reg1 / 10;
            grid_y_reg2 <= y_reg1 / 10;
            border_reg2 <= (x_reg1 < 2) || (x_reg1 > SCREEN_WIDTH - 2) ||
                          (y_reg1 < 2) || (y_reg1 > SCREEN_HEIGHT - 2);
            food_reg2 <= (x_reg1/10 == food_x_reg1) && (y_reg1/10 == food_y_reg1);
            game_over_reg2 <= game_over_reg1;
            score_reg2 <= score_reg1;
            high_score_reg2 <= high_score_reg1;
        end
    end
    
    // Pipeline stage 3: Snake detection - EFFICIENT approach for all 100 segments
    reg snake_reg3, head_reg3;
    reg game_over_reg3;
    reg [7:0] score_reg3, high_score_reg3;
    reg border_reg3, food_reg3;
    reg [10:0] x_reg3, y_reg3;
    
    // Use a more efficient approach - check segments in batches
    reg [6:0] seg_check; // Counter for segment checking
    reg snake_found;
    
    always @(posedge clk) begin
        if (reset) begin
            snake_reg3 <= 0; head_reg3 <= 0; game_over_reg3 <= 0; score_reg3 <= 0;
            high_score_reg3 <= 0; border_reg3 <= 0; food_reg3 <= 0; x_reg3 <= 0; y_reg3 <= 0;
        end else begin
            // EFFICIENT: Check all segments using a different approach
            snake_found = 0;
            
            // Group 1: Segments 0-19 (most common)
            for (seg_check = 0; seg_check < 20; seg_check = seg_check + 1) begin
                if (seg_check < snake_length_reg1) begin
                    if (grid_x_reg2 == snake_x_array[seg_check*10 +: 10] && 
                        grid_y_reg2 == snake_y_array[seg_check*10 +: 10] &&
                        snake_x_array[seg_check*10 +: 10] < 100 && 
                        snake_y_array[seg_check*10 +: 10] < 100) begin
                        snake_found = 1;
                    end
                end
            end
            
            // Group 2: Segments 20-39 (if snake is longer)
            if (!snake_found && snake_length_reg1 > 20) begin
                for (seg_check = 20; seg_check < 40; seg_check = seg_check + 1) begin
                    if (seg_check < snake_length_reg1) begin
                        if (grid_x_reg2 == snake_x_array[seg_check*10 +: 10] && 
                            grid_y_reg2 == snake_y_array[seg_check*10 +: 10] &&
                            snake_x_array[seg_check*10 +: 10] < 100 && 
                            snake_y_array[seg_check*10 +: 10] < 100) begin
                            snake_found = 1;
                        end
                    end
                end
            end
            
            // Group 3: Segments 40-59 (for very long snakes)
            if (!snake_found && snake_length_reg1 > 40) begin
                for (seg_check = 40; seg_check < 60; seg_check = seg_check + 1) begin
                    if (seg_check < snake_length_reg1) begin
                        if (grid_x_reg2 == snake_x_array[seg_check*10 +: 10] && 
                            grid_y_reg2 == snake_y_array[seg_check*10 +: 10] &&
                            snake_x_array[seg_check*10 +: 10] < 100 && 
                            snake_y_array[seg_check*10 +: 10] < 100) begin
                            snake_found = 1;
                        end
                    end
                end
            end
            
            // Group 4: Segments 60-79 (for extremely long snakes)
            if (!snake_found && snake_length_reg1 > 60) begin
                for (seg_check = 60; seg_check < 80; seg_check = seg_check + 1) begin
                    if (seg_check < snake_length_reg1) begin
                        if (grid_x_reg2 == snake_x_array[seg_check*10 +: 10] && 
                            grid_y_reg2 == snake_y_array[seg_check*10 +: 10] &&
                            snake_x_array[seg_check*10 +: 10] < 100 && 
                            snake_y_array[seg_check*10 +: 10] < 100) begin
                            snake_found = 1;
                        end
                    end
                end
            end
            
            // Group 5: Segments 80-99 (for maximum length snakes)
            if (!snake_found && snake_length_reg1 > 80) begin
                for (seg_check = 80; seg_check < 100; seg_check = seg_check + 1) begin
                    if (seg_check < snake_length_reg1) begin
                        if (grid_x_reg2 == snake_x_array[seg_check*10 +: 10] && 
                            grid_y_reg2 == snake_y_array[seg_check*10 +: 10] &&
                            snake_x_array[seg_check*10 +: 10] < 100 && 
                            snake_y_array[seg_check*10 +: 10] < 100) begin
                            snake_found = 1;
                        end
                    end
                end
            end
            
            snake_reg3 <= snake_found;
            
            // Head detection (always segment 0)
            head_reg3 <= (snake_length_reg1 >= 1) && (grid_x_reg2 == snake_x_array[9:0]) && 
                        (grid_y_reg2 == snake_y_array[9:0]) && (snake_x_array[9:0] < 100);
            
            // Pass through other signals
            game_over_reg3 <= game_over_reg2; score_reg3 <= score_reg2; high_score_reg3 <= high_score_reg2;
            border_reg3 <= border_reg2; food_reg3 <= food_reg2; x_reg3 <= x_reg1; y_reg3 <= y_reg1;
        end
    end
    
    // Game over display color
    wire [11:0] game_over_color;
    
    // Instantiate game over display (keeping original interface)
    game_over_display game_over_module(
        .clk(clk), .reset(reset), .x_coord(x_reg3), .y_coord(y_reg3),
        .final_score(score_reg3), .high_score(high_score_reg3), .pixel_color(game_over_color)
    );
    
    // Final color output - ONLY CHANGE: Blue snake colors
    always @(posedge clk) begin
        if (reset) begin
            pixel_color <= BLACK;
        end else begin
            if (game_over_reg3) begin
                pixel_color <= game_over_color;
            end else begin
                if (border_reg3) pixel_color <= WHITE;
                else if (head_reg3) pixel_color <= LIGHT_BLUE;    // Blue snake head
                else if (snake_reg3) pixel_color <= DARK_BLUE;    // Blue snake body
                else if (food_reg3) pixel_color <= RED;
                else pixel_color <= (((x_reg3/20) % 2) ^ ((y_reg3/20) % 2)) ? LIGHT_GREEN : DARK_GREEN;
            end
        end
    end
    
endmodule
