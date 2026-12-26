`timescale 1ns/1ns

// VGA 640x480@60Hz (Lab 3)
module vga (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] pix_data,

    output wire        hsync,
    output wire        vsync,
    output wire [15:0] rgb,
    output wire        rgb_valid,
    output wire        pix_data_req,
    output wire [9:0]  pix_x,
    output wire [9:0]  pix_y
);
    parameter H_SYNC  = 10'd96;
    parameter H_BACK  = 10'd40;
    parameter H_LEFT  = 10'd8;
    parameter H_VALID = 10'd640;
    parameter H_TOTAL = 10'd800;

    parameter V_SYNC  = 10'd2;
    parameter V_BACK  = 10'd25;
    parameter V_TOP   = 10'd8;
    parameter V_VALID = 10'd480;
    parameter V_TOTAL = 10'd525;

    reg [9:0] cnt_h;
    reg [9:0] cnt_v;

    //0 ~ 799
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt_h <= 10'd0;
        else if (cnt_h == H_TOTAL - 1'd1)
            cnt_h <= 10'd0;
        else
            cnt_h <= cnt_h + 1'd1;
    end

    assign hsync = (cnt_h <= H_SYNC - 1'd1) ? 1'b1 : 1'b0;

    //1 row，cnt_v plus 1
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt_v <= 10'd0;
        else if ((cnt_v == V_TOTAL - 1'd1) && (cnt_h == H_TOTAL - 1'd1))
            cnt_v <= 10'd0;
        else if (cnt_h == H_TOTAL - 1'd1)
            cnt_v <= cnt_v + 1'd1;
        else
            cnt_v <= cnt_v;
    end
    //new
    assign vsync = (cnt_v <= V_SYNC - 1'd1) ? 1'b1 : 1'b0;

    //if valid
    assign rgb_valid =
        ((cnt_h >= H_SYNC + H_BACK + H_LEFT)
        && (cnt_h < H_SYNC + H_BACK + H_LEFT + H_VALID)
        && (cnt_v >= V_SYNC + V_BACK + V_TOP)
        && (cnt_v < V_SYNC + V_BACK + V_TOP + V_VALID))
        ? 1'b1 : 1'b0;

    assign pix_data_req =
        ((cnt_h >= H_SYNC + H_BACK + H_LEFT - 1'b1)
        && (cnt_h < H_SYNC + H_BACK + H_LEFT + H_VALID - 1'b1)
        && (cnt_v >= V_SYNC + V_BACK + V_TOP)
        && (cnt_v < V_SYNC + V_BACK + V_TOP + V_VALID))
        ? 1'b1 : 1'b0;

    //x and y
    assign pix_x = (pix_data_req == 1'b1)
        ? (cnt_h - (H_SYNC + H_BACK + H_LEFT - 1'b1)) : 10'h3ff;
    assign pix_y = (pix_data_req == 1'b1)
        ? (cnt_v - (V_SYNC + V_BACK + V_TOP)) : 10'h3ff;

    assign rgb = (rgb_valid == 1'b1) ? pix_data : 16'b0;

endmodule
