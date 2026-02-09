`timescale 1ns / 1ps
// Snake Drawer Testbench
// Tel Aviv University

module snake_drawer_tb;

    // Testbench signals
    reg clk;
    reg reset;
    reg [10:0] XCoord;
    reg [10:0] YCoord;
    reg [1000-1:0] snake_x_array; // Flattened array for 100 positions (10 bits each)
    reg [1000-1:0] snake_y_array; // Flattened array for 100 positions (10 bits each)
    reg [6:0] snake_length;
    reg [9:0] food_x;
    reg [9:0] food_y;
    reg game_over;
    reg [7:0] score;             // Score input for game over screen
    wire [11:0] pixel_color;
    
    // Instantiate the Unit Under Test (UUT)
    snake_drawer uut (
        .clk(clk),
        .reset(reset),
        .XCoord(XCoord),
        .YCoord(YCoord),
        .snake_x_array(snake_x_array),
        .snake_y_array(snake_y_array),
        .snake_length(snake_length),
        .food_x(food_x),
        .food_y(food_y),
        .game_over(game_over),
        .score(score),           // Added score input
        .pixel_color(pixel_color)
    );
    
    // Helper functions to update the snake positions in flattened array
    task set_snake_x;
        input integer index;
        input [9:0] value;
        begin
            snake_x_array[index*10 +: 10] = value;
        end
    endtask
    
    task set_snake_y;
        input integer index;
        input [9:0] value;
        begin
            snake_y_array[index*10 +: 10] = value;
        end
    endtask
    
    // Clock generation (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns period (100MHz)
    end
    
    // Test sequence
    initial begin
        // Initialize
        reset = 1;
        XCoord = 0;
        YCoord = 0;
        snake_length = 3;
        game_over = 0;
        score = 5;               // Set a test score
        snake_x_array = 0;       // Initialize all bits to 0
        snake_y_array = 0;       // Initialize all bits to 0
        
        // Initialize snake position using our helper tasks
        set_snake_x(0, 40); set_snake_y(0, 30); // Head
        set_snake_x(1, 39); set_snake_y(1, 30); // Body
        set_snake_x(2, 38); set_snake_y(2, 30); // Tail
        
        // Initialize food position
        food_x = 45;
        food_y = 30;
        
        // Release reset
        #100;
        reset = 0;
        
        // Test pixel drawing at different coordinates
        
        // Test background pixel
        XCoord = 100; YCoord = 100;
        #100;
        $display("Background pixel at (%d,%d): %h", XCoord, YCoord, pixel_color);
        
        // Test snake head pixel 
        XCoord = 40*10 + 5; YCoord = 30*10 + 5; // Center of snake head grid cell
        #100;
        $display("Snake head pixel at grid (%d,%d): %h", XCoord/10, YCoord/10, pixel_color);
        
        // Test snake body pixel - should now be PURPLE
        XCoord = 39*10 + 5; YCoord = 30*10 + 5; // Center of snake body grid cell
        #100;
        $display("Snake body pixel at grid (%d,%d): %h", XCoord/10, YCoord/10, pixel_color);
        
        // Test food pixel - should now be BLUE
        XCoord = 45*10 + 5; YCoord = 30*10 + 5; // Center of food grid cell
        #100;
        $display("Food pixel at grid (%d,%d): %h", XCoord/10, YCoord/10, pixel_color);
        
        // Test border pixel
        XCoord = 1; YCoord = 100;
        #100;
        $display("Border pixel at (%d,%d): %h", XCoord, YCoord, pixel_color);
        
        // Test game over screen
        game_over = 1;
        
        // Test various parts of the game over screen
        // Test "GAME OVER" text areaî
        XCoord = 400; YCoord = 300;
        #100;
        $display("Game over screen center pixel at (%d,%d): %h", XCoord, YCoord, pixel_color);
        
        // Test score display area
        XCoord = 400; YCoord = 340;
        #100;
        $display("Score display area pixel at (%d,%d): %h", XCoord, YCoord, pixel_color);
        
        // End simulation
        $finish;
    end
    
    // Monitor signals
    initial begin
        $monitor("Time=%0t, reset=%b, XCoord=%d, YCoord=%d, pixel_color=%h, game_over=%b, score=%d",
                 $time, reset, XCoord, YCoord, pixel_color, game_over, score);
    end

endmodule