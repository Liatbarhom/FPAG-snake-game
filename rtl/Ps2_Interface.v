`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: Ben Kishner, Liat Barhom
// 
// Create Date: 21.04.2025 12:41:24
// Design Name: 
// Module Name: Ps2_Interface
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Ps2_Interface (
    input RST,
    input PS2_CLK,
    input PS2_Data,
    output reg [7:0] scancode,
    output reg keyPressed
);

    reg [3:0] current_state, next_state;
    reg [7:0] B;
    reg skip_next;

    parameter Start = 1, SB0 = 2, SB1 = 3, SB2 = 4, SB3 = 5;
    parameter SB4 = 6, SB5 = 7, SB6 = 8, SB7 = 9, Parity = 10, Stop = 11;

    wire PS2C = PS2_CLK;
    wire PS2D = PS2_Data;

    // FSM transition
    always @(negedge PS2C or negedge RST) begin
        if (!RST)
            current_state <= Start;
        else
            current_state <= next_state;
    end

    always @(*) begin
        case (current_state)
            Start:  next_state = SB0;
            SB0:    next_state = SB1;
            SB1:    next_state = SB2;
            SB2:    next_state = SB3;
            SB3:    next_state = SB4;
            SB4:    next_state = SB5;
            SB5:    next_state = SB6;
            SB6:    next_state = SB7;
            SB7:    next_state = Parity;
            Parity: next_state = Stop;
            Stop:   next_state = Start;
            default:next_state = Start;
        endcase
    end

    always @(negedge PS2C or negedge RST) begin
        if (!RST) begin
            B <= 8'h00;
            scancode <= 8'h00;
            keyPressed <= 0;
            skip_next <= 0;
        end else begin
            case (current_state)
                Start: keyPressed <= 0;

                SB0:   B[0] <= PS2D;
                SB1:   B[1] <= PS2D;
                SB2:   B[2] <= PS2D;
                SB3:   B[3] <= PS2D;
                SB4:   B[4] <= PS2D;
                SB5:   B[5] <= PS2D;
                SB6:   B[6] <= PS2D;
                SB7:   B[7] <= PS2D;

                Parity: begin
                    if (B == 8'hF0) begin
                        skip_next <= 1; 
                    end else if (B == 8'hE0) begin//ignore E0
                    end else if (skip_next) begin
                        skip_next <= 0; 
                    end else begin
                        scancode <= B;
                        keyPressed <= 1;
                    end
                end
    

                Stop: keyPressed <= 0;
            endcase
        end
    end

endmodule