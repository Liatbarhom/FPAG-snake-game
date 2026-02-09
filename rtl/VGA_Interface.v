`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: Ben Kishner, Liat Barhom
// 
// Create Date: 07.05.2025 12:41:24
// Design Name: 
// Module Name: VGA_Interface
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

module VGA_Interface(
    input clk,              // 50MHz pixel clock
    input reset,            
    input [11:0] pixel_color, // 12-bit color input (4R, 4G, 4B)
    output reg [3:0] vgaRed,   
    output reg [3:0] vgaGreen, 
    output reg [3:0] vgaBlue,  
    output reg Hsync,          
    output reg Vsync,          
    output reg [10:0] XCoord,  // Current X 
    output reg [10:0] YCoord   // Current Y 
);

    parameter H_VISIBLE = 800;     // Visible area
    parameter H_FRONT_PORCH = 56;  // Front porch
    parameter H_SYNC_PULSE = 120;  // Sync pulse
    parameter H_BACK_PORCH = 64;   // Back porch
    parameter H_TOTAL = 1040;      

   
    parameter V_VISIBLE = 600;     // Visible area
    parameter V_FRONT_PORCH = 37;  // Front porch
    parameter V_SYNC_PULSE = 6;    // Sync pulse
    parameter V_BACK_PORCH = 23;   // Back porch
    parameter V_TOTAL = 666;       

    reg [10:0] hcount = 0;
    reg [10:0] vcount = 0;

    reg visible = 0; // visible flag region
    
    always @(posedge clk) begin
        if (reset) begin
            hcount <= 0;
            vcount <= 0;
            Hsync <= 1'b1;
            Vsync <= 1'b1;
            vgaRed <= 4'b0000;
            vgaGreen <= 4'b0000;
            vgaBlue <= 4'b0000;
            XCoord <= 0;
            YCoord <= 0;
            visible <= 0;
        end else begin
            // First, update the internal counters
            if (hcount == H_TOTAL - 1) begin
                hcount <= 0;
                if (vcount == V_TOTAL - 1) begin
                    vcount <= 0;
                end else begin
                    vcount <= vcount + 1;
                end
            end else begin
                hcount <= hcount + 1;
            end
            
            XCoord <= hcount;
            YCoord <= vcount;
            visible <= (hcount < H_VISIBLE && vcount < V_VISIBLE);
            
            if (hcount >= H_VISIBLE + H_FRONT_PORCH && 
                hcount < H_VISIBLE + H_FRONT_PORCH + H_SYNC_PULSE) begin
                Hsync <= 1'b0; 
            end else begin
                Hsync <= 1'b1;
            end
            if (vcount >= V_VISIBLE + V_FRONT_PORCH && 
                vcount < V_VISIBLE + V_FRONT_PORCH + V_SYNC_PULSE) begin
                Vsync <= 1'b0; 
            end else begin
                Vsync <= 1'b1;
            end
           
            if (visible) begin
                vgaRed <= pixel_color[11:8];
                vgaGreen <= pixel_color[7:4];
                vgaBlue <= pixel_color[3:0];
            end else begin
                vgaRed <= 4'b0000;
                vgaGreen <= 4'b0000;
                vgaBlue <= 4'b0000;
            end
        end
    end

endmodule