`timescale 1ns / 1ps
// Snake Game Testbench
// Tel Aviv University
// Engineers: [Your Name]

module snake_game_tb;

    // Testbench signals
    reg clk;
    reg reset;
    reg btnC;
    reg PS2Clk;
    reg PS2Data;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;
    wire [3:0] vgaRed;
    wire [3:0] vgaGreen;
    wire [3:0] vgaBlue;
    wire Hsync;
    wire Vsync;
    
    // Instantiate the Unit Under Test (UUT)
    snake_game uut (
        .clk(clk),
        .reset(reset),
        .btnC(btnC),
        .PS2Clk(PS2Clk),
        .PS2Data(PS2Data),
        .seg(seg),
        .an(an),
        .dp(dp),
        .vgaRed(vgaRed),
        .vgaGreen(vgaGreen),
        .vgaBlue(vgaBlue),
        .Hsync(Hsync),
        .Vsync(Vsync)
    );
    
    // Clock generation (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns period (100MHz)
    end
    
    // PS/2 Clock generation (10KHz)
    initial begin
        PS2Clk = 1;
        repeat(10) #50000 PS2Clk = ~PS2Clk; // 100us period (10KHz)
    end
    
    // Simulation parameters
    localparam KEY_RIGHT = 8'h74; // numpad 6
    localparam KEY_DOWN = 8'h72;  // numpad 5
    localparam KEY_LEFT = 8'h6B;  // numpad 4
    localparam KEY_UP = 8'h75;    // numpad 8
    
    // PS/2 keyboard data transmission task
    task send_ps2_byte;
        input [7:0] data;
        integer i;
        reg parity;
        begin
            // Calculate odd parity bit
            parity = ~(^data);
            
            // Start bit (always 0)
            PS2Data = 0;
            #50000;
            PS2Clk = 0;
            #50000;
            PS2Clk = 1;
            
            // Send 8 data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                PS2Data = data[i];
                #50000;
                PS2Clk = 0;
                #50000;
                PS2Clk = 1;
            end
            
            // Send parity bit
            PS2Data = parity;
            #50000;
            PS2Clk = 0;
            #50000;
            PS2Clk = 1;
            
            // Send stop bit (always 1)
            PS2Data = 1;
            #50000;
            PS2Clk = 0;
            #50000;
            PS2Clk = 1;
            
            // Inter-frame delay
            #100000;
        end
    endtask
    
    // Test sequence
    initial begin
        // Initialize Inputs
        reset = 0;
        btnC = 0;
        PS2Data = 1;
        
        // No reset initially - game should auto-start
        #100;
        
        // Wait for VGA initialization and game auto-start
        #2000000;
        
        // Send keyboard inputs to control the snake
        
        // Go right (default direction)
        #5000000;
        
        // Go down
        send_ps2_byte(KEY_DOWN);
        #5000000;
        
        // Go left
        send_ps2_byte(KEY_LEFT);
        #5000000;
        
        // Go up
        send_ps2_byte(KEY_UP);
        #5000000;
        
        // Reset game
        btnC = 1;
        #1000000;
        btnC = 0;
        #1000000;
        
        // Move again after reset
        send_ps2_byte(KEY_RIGHT);
        #5000000;
        
        // End simulation
        $finish;
    end
    
    // Monitor signals
    initial begin
        $monitor("Time=%0t, reset=%b, btnC=%b, Direction=%b, Hsync=%b, Vsync=%b, game_over=%b, score=%d", 
                 $time, reset, btnC, uut.direction, Hsync, Vsync, uut.game_unit.game_over, uut.game_unit.score);
    end
    
endmodule