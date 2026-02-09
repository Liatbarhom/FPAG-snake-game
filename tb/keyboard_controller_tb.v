`timescale 1 ns / 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: Ben Kishner, Liat Barhom
//
// Create Date: 18.05.2025 12:41:15
// Design Name: 
// Module Name: keyboard_controller_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//
// Dependencies: 
//
//////////////////////////////////////////////////////////////////////////////////

module keyboard_controller_tb;

    reg clk;
    reg reset;
    reg PS2Clk;
    reg PS2Data;
    wire [1:0] direction;

    wire [7:0] scancode;
    wire keyPressed;

    keyboard_controller uut (
        .clk(clk),
        .reset(reset),
        .PS2Clk(PS2Clk),
        .PS2Data(PS2Data),
        .direction(direction)
    );

    assign scancode = uut.scancode;
    assign keyPressed = uut.keyPressed;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    localparam KEY_UP    = 8'h75; // Numpad 8
    localparam KEY_DOWN  = 8'h73; // Numpad 5
    localparam KEY_LEFT  = 8'h6B; // Numpad 4
    localparam KEY_RIGHT = 8'h74; // Numpad 6

    task send_ps2_byte;
        input [7:0] data;
        integer i;
        reg parity;
        begin
            parity = ~(^data);

            // Start bit
            PS2Data = 0; #100000;
            toggle_clk_stable;

            // Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                PS2Data = data[i]; #100000;
                toggle_clk_stable;
            end

            // Parity
            PS2Data = parity; #100000;
            toggle_clk_stable;

            // Stop bit
            PS2Data = 1; #100000;
            toggle_clk_stable;

            // Wait between keys
            #200000;
        end
    endtask

    task toggle_clk_stable;
        begin
            PS2Clk = 0; #50000;
            PS2Clk = 1; #50000;
        end
    endtask

    initial begin
        reset = 0;
        PS2Data = 1;
        PS2Clk = 1;

        #100;
        reset = 1;
        #100;
        reset = 0;

        #500000;

        $display("Testing RIGHT key");
        send_ps2_byte(KEY_RIGHT); // 0x74
        #200000;

        $display("Testing DOWN key");
        send_ps2_byte(KEY_DOWN);  // 0x73
        #200000;

        $display("Testing LEFT key");
        send_ps2_byte(KEY_LEFT);  // 0x6B
        #200000;

        $display("Testing UP key");
        send_ps2_byte(KEY_UP);    // 0x75
        #200000;

        $display("Testing invalid turn: from UP to DOWN");
        send_ps2_byte(KEY_DOWN);  // should be ignored
        #200000;

        $display("Force LEFT, then test invalid RIGHT");
        send_ps2_byte(KEY_LEFT);  // 0x6B
        #200000;
        send_ps2_byte(KEY_RIGHT); // should be ignored
        #200000;

        $finish;
    end


endmodule


