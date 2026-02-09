`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
//
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: snake_game
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: FIXED main snake game - CLEAN 4-digit score display (NO E1!)
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module snake_game(
    input wire clk,              // System clock (100MHz)
    input wire reset,            // Global reset button
    input wire btnC,             // Game reset button
    input wire PS2Clk,           // PS/2 clock
    input wire PS2Data,          // PS/2 data
    output wire [6:0] seg,       // 7-segment display segments
    output wire [3:0] an,        // 7-segment display anodes
    output wire dp,              // Decimal point
    output wire [3:0] vgaRed,    // VGA Red channel
    output wire [3:0] vgaGreen,  // VGA Green channel
    output wire [3:0] vgaBlue,   // VGA Blue channel
    output wire Hsync,           // Horizontal sync
    output wire Vsync            // Vertical sync
);

    // Internal signals
    wire [10:0] x_pos;           // Current X position (0-799)
    wire [10:0] y_pos;           // Current Y position (0-599)
    wire [11:0] pixel_color;     // 12-bit RGB color for VGA

    // Game state and control signals
    wire [1:0] direction;        // 0: up, 1: right, 2: down, 3: left
    
    // RESTORED maximum length to 100 for full growing functionality
    localparam MAX_LENGTH = 100;
    
    // Flattened snake position arrays
    wire [999:0] snake_x_flat;   // 100 positions * 10 bits = 1000 bits
    wire [999:0] snake_y_flat;
    
    wire [6:0] snake_length;     // Current snake length (max 100)
    wire [9:0] food_x;           // Food X position
    wire [9:0] food_y;           // Food Y position
    wire game_over;              // Game over flag
    wire [7:0] score;            // Game score
    wire [7:0] high_score;       // High score
    
    // IMPROVED button debouncing for stability
    reg [15:0] reset_counter = 0;
    reg reset_debounced = 0;
    
    always @(posedge clk) begin
        if (reset) begin
            if (reset_counter < 16'hFFFF) begin
                reset_counter <= reset_counter + 1;
            end else begin
                reset_debounced <= 1;
            end
        end else begin
            reset_counter <= 0;
            reset_debounced <= 0;
        end
    end
    
    // Button debouncing for btnC (game reset)
    reg [15:0] btnC_counter = 0;
    reg btnC_debounced = 0;
    
    always @(posedge clk) begin
        if (btnC) begin
            if (btnC_counter < 16'hFFFF) begin
                btnC_counter <= btnC_counter + 1;
            end else begin
                btnC_debounced <= 1;
            end
        end else begin
            btnC_counter <= 0;
            btnC_debounced <= 0;
        end
    end
    
    // Generate 50MHz pixel clock from 100MHz system clock
    reg pix_clk_div = 0;
    
    always @(posedge clk) begin
        pix_clk_div <= ~pix_clk_div;
    end
    
    // ADJUSTED game tick generation for better gameplay
    reg [24:0] game_tick_counter = 0;
    wire game_tick;
    
    always @(posedge clk) begin
        if (reset_debounced || btnC_debounced)
            game_tick_counter <= 0;
        else
            game_tick_counter <= game_tick_counter + 1;
    end
    
    // Generate game tick - FINAL speed setting
    assign game_tick = (game_tick_counter == 24'd2_000_000); // ~16-17 updates per second
    
    // Instantiate PS2 keyboard controller
    keyboard_controller kb_unit(
        .clk(clk),
        .reset(reset_debounced),
        .PS2Clk(PS2Clk),
        .PS2Data(PS2Data),
        .direction(direction)
    );
    
    // Instantiate snake game controller
    snake_controller game_unit(
        .clk(clk),
        .reset(reset_debounced || btnC_debounced),
        .game_tick(game_tick),
        .direction(direction),
        .snake_x_flat(snake_x_flat),
        .snake_y_flat(snake_y_flat),
        .snake_length(snake_length),
        .food_x(food_x),
        .food_y(food_y),
        .score(score),
        .high_score(high_score),
        .game_over(game_over)
    );
    
    // Instantiate VGA controller
    VGA_Interface vga_unit(
        .clk(pix_clk_div),
        .reset(reset_debounced),
        .pixel_color(pixel_color),
        .vgaRed(vgaRed),
        .vgaGreen(vgaGreen),
        .vgaBlue(vgaBlue),
        .Hsync(Hsync),
        .Vsync(Vsync),
        .XCoord(x_pos),
        .YCoord(y_pos)
    );
    
    // Instantiate enhanced graphics drawer
    snake_drawer drawer_unit(
        .clk(pix_clk_div),
        .reset(reset_debounced),
        .XCoord(x_pos),
        .YCoord(y_pos),
        .snake_x_array(snake_x_flat),
        .snake_y_array(snake_y_flat),
        .snake_length(snake_length),
        .food_x(food_x),
        .food_y(food_y),
        .game_over(game_over),
        .score(score),
        .high_score(high_score),
        .pixel_color(pixel_color)
    );
    
    // FIXED 7-segment display - CLEAN 4-digit score (NO E1!)
    wire [15:0] bcd_score;
    wire [15:0] bcd_high_score;
    
    // Instantiate BCD converters
    bcd_converter score_bcd(
        .binary_in(score),
        .bcd_out(bcd_score)
    );
    
    bcd_converter high_score_bcd(
        .binary_in(high_score),
        .bcd_out(bcd_high_score)
    );
    
    // FIXED: CLEAN 4-digit score display - NO MORE E1!
    reg [15:0] display_value;
    
    always @(posedge clk) begin
        if (reset_debounced) begin
            display_value <= 16'h0000;
        end else begin
            if (game_over) begin
                // Display high score when game is over (clean 4 digits: _ _ H S)
                // Format: 0 0 [high_tens] [high_ones]
                display_value <= {4'h0, 4'h0, bcd_high_score[11:8], bcd_high_score[7:4]};
            end else begin
                // Display current score during gameplay (clean 4 digits: _ _ S S)
                // Format: 0 0 [score_tens] [score_ones]  
                display_value <= {4'h0, 4'h0, bcd_score[11:8], bcd_score[7:4]};
            end
        end
    end
    
    // Use 7-segment display for score
    Seg_7_Display score_display(
        .x(display_value),
        .clk(clk),
        .clr(reset_debounced),
        .a_to_g(seg),
        .an(an),
        .dp(dp)
    );
    
endmodule
