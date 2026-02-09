`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: [Your Name]
//
// Create Date: 21.04.2025 12:41:15
// Design Name: 
// Module Name: snake_controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: FIXED Snake controller - collision detection for ALL 100 segments
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////


module snake_controller(
    input wire clk,                // System clock
    input wire reset,              // System reset
    input wire game_tick,          // Game update tick
    input wire [1:0] direction,    // Current direction: 0=UP, 1=RIGHT, 2=DOWN, 3=LEFT
    output wire [999:0] snake_x_flat, // Flattened X positions (100 positions ª 10 bits each)
    output wire [999:0] snake_y_flat, // Flattened Y positions (100 positions ª 10 bits each)
    output reg [6:0] snake_length,    // Snake length (max 100)
    output reg [9:0] food_x,       // Food X position
    output reg [9:0] food_y,       // Food Y position
    output reg [7:0] score,        // Game score
    output reg [7:0] high_score,   // High score storage
    output reg game_over           // Game over flag
);

    // Fixed grid size parameters
    localparam GRID_WIDTH = 80;    // 800 pixels / 10 pixel size
    localparam GRID_HEIGHT = 60;   // 600 pixels / 10 pixel size
    localparam MAX_LENGTH = 100;   // Maximum snake length
    
    // Direction parameters
    localparam UP = 2'b00;
    localparam RIGHT = 2'b01;
    localparam DOWN = 2'b10;
    localparam LEFT = 2'b11;
    
    // Snake segment positions
    reg [9:0] snake_x [0:MAX_LENGTH-1];
    reg [9:0] snake_y [0:MAX_LENGTH-1];
    
    // Generate flattened outputs
    genvar i;
    generate
        for (i = 0; i < MAX_LENGTH; i = i + 1) begin : gen_flatten
            assign snake_x_flat[i*10 +: 10] = snake_x[i];
            assign snake_y_flat[i*10 +: 10] = snake_y[i];
        end
    endgenerate
    
    // Random number generator for food placement
    reg [15:0] lfsr = 16'hACE1;
    wire lfsr_feedback = lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10];
    
    // Game state
    reg game_active = 1;
    reg food_eaten = 0;
    
    // FIXED: Direction handling - all in ONE always block to prevent multi-driven nets
    reg [1:0] current_direction;
    reg [1:0] next_direction;
    reg [1:0] last_direction;
    
    // Variables for movement  
    reg [9:0] next_head_x, next_head_y;
    
    // FIXED: Collision detection signals - all in ONE always block
    reg wall_collision, food_collision;
    reg self_collision_final;
    
    // Integer for loops
    integer k, j;
    
    // SINGLE MAIN ALWAYS BLOCK - prevents multi-driven net issues
    always @(posedge clk) begin
        if (reset) begin
            // Reset game state
            game_active <= 1;
            game_over <= 0;
            snake_length <= 1;
            score <= 0;
            food_eaten <= 0;
            
            // Reset direction handling
            current_direction <= RIGHT;
            next_direction <= RIGHT;
            last_direction <= RIGHT;
            
            // Initialize snake head position
            snake_x[0] <= GRID_WIDTH / 2;
            snake_y[0] <= GRID_HEIGHT / 2;
            
            // Initialize all other segments far off-screen
            for (k = 1; k < MAX_LENGTH; k = k + 1) begin
                snake_x[k] <= 10'd1000;
                snake_y[k] <= 10'd1000;
            end
            
            // Initial food position
            food_x <= 10;
            food_y <= 10;
            
            // Reset LFSR
            lfsr <= 16'hACE1;
            
            // Reset collision detection
            wall_collision <= 0;
            food_collision <= 0;
            self_collision_final <= 0;
            next_head_x <= GRID_WIDTH / 2;
            next_head_y <= GRID_HEIGHT / 2;
        end
        else begin
            // Update LFSR for random numbers
            lfsr <= {lfsr[14:0], lfsr_feedback};
            
            // FIXED: Immediate direction input handling - only accept valid moves (prevent 180-degree turn)
            // Allow direction change immediately, but use current_direction for movement validation
            case (direction)
                UP: if (current_direction != DOWN) next_direction <= UP;
                DOWN: if (current_direction != UP) next_direction <= DOWN;
                LEFT: if (current_direction != RIGHT) next_direction <= LEFT;
                RIGHT: if (current_direction != LEFT) next_direction <= RIGHT;
            endcase
            
            // Calculate next head position based on NEXT direction (immediate response)
            case (next_direction)
                UP: begin
                    next_head_x <= snake_x[0];
                    next_head_y <= snake_y[0] - 1;
                end
                DOWN: begin
                    next_head_x <= snake_x[0];
                    next_head_y <= snake_y[0] + 1;
                end
                LEFT: begin
                    next_head_x <= snake_x[0] - 1;
                    next_head_y <= snake_y[0];
                end
                RIGHT: begin
                    next_head_x <= snake_x[0] + 1;
                    next_head_y <= snake_y[0];
                end
            endcase
            
            // Calculate collision detection
            wall_collision <= (next_head_x >= GRID_WIDTH) || (next_head_y >= GRID_HEIGHT) || 
                             (next_head_x[9] == 1) || (next_head_y[9] == 1);
            food_collision <= (next_head_x == food_x) && (next_head_y == food_y);
            
            // Self-collision detection - check all body segments
            self_collision_final <= 0;
            for (j = 1; j < MAX_LENGTH; j = j + 1) begin
                if (j < snake_length) begin
                    if ((next_head_x == snake_x[j]) && (next_head_y == snake_y[j])) begin
                        self_collision_final <= 1;
                    end
                end
            end
            
            // Game logic - only update on game tick
            if (game_tick && game_active) begin
                // Update current direction from next direction (apply the change)
                current_direction <= next_direction;
                
                // Check for collisions
                if (wall_collision || self_collision_final) begin
                    game_active <= 0;
                    game_over <= 1;
                    if (score > high_score) begin
                        high_score <= score;
                    end
                end
                else begin
                    // Move snake segments
                    for (k = MAX_LENGTH-1; k > 0; k = k - 1) begin
                        if (k < snake_length) begin
                            snake_x[k] <= snake_x[k-1];
                            snake_y[k] <= snake_y[k-1];
                        end
                    end
                    
                    // Update head position
                    snake_x[0] <= next_head_x;
                    snake_y[0] <= next_head_y;
                    
                    // Handle food collision
                    if (food_collision && !food_eaten) begin
                        // Score always increases, even when snake stops growing at 100
                        score <= score + 1;
                        
                        // Increase snake length only if under maximum
                        if (snake_length < MAX_LENGTH) begin
                            snake_length <= snake_length + 1;
                        end
                        
                        // Generate new food position
                        food_x <= 5 + (lfsr[7:0] % (GRID_WIDTH - 10));
                        food_y <= 5 + (lfsr[15:8] % (GRID_HEIGHT - 10));
                        
                        food_eaten <= 1;
                    end else if (!food_collision) begin
                        food_eaten <= 0;
                    end
                end
            end
        end
    end
    
    // Initialize high score
    initial begin
        high_score = 0;
    end
    
endmodule
