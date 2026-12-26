`timescale 1ns/1ns

//portal with 24x24
module portal (
    input wire [4:0] cell_x,
    input wire [4:0] cell_y,
    output wire pixel_on,
    output reg [23:0] pixel_color
);
    reg [47:0] row_data;
    reg [1:0] color_index;

    //portal appearance
    //row pixel
    always @(*) begin
        case (cell_y)
        5'd1:  row_data = 48'b000000000000000001010101010101010000000000000000;
        5'd2:  row_data = 48'b000000000000010101010101010101010101000000000000;
        5'd3:  row_data = 48'b000000000001010101101010101010101001010000000000;
        5'd4:  row_data = 48'b000000000101011010101010101010101010100100000000;
        5'd5:  row_data = 48'b000000010101101010101001010101011010101001000000;
        5'd6:  row_data = 48'b000001010101101010010101010101010101011010010000;
        5'd7:  row_data = 48'b000001010110100101010101010110101010010110010000;
        5'd8:  row_data = 48'b000101010110100101010101010101010110101001100100;
        5'd9:  row_data = 48'b000110010110010101010101010101011001101001010100;
        5'd10: row_data = 48'b000110010110010101010101010101010110011010010100;
        5'd11: row_data = 48'b000110010110010101010101010101010110100110010100;
        5'd12: row_data = 48'b000110010110010101010101010101010101100110100100;
        5'd13: row_data = 48'b000110100110010101010101010101010101100110100100;
        5'd14: row_data = 48'b000101100101100101010101010101010101100110010100;
        5'd15: row_data = 48'b000101101001011001010101010101010110100110010100;
        5'd16: row_data = 48'b000001101010010101010101010101011010010110010000;
        5'd17: row_data = 48'b000001011010101001010101010101101010011010010000;
        5'd18: row_data = 48'b000000010110101010101010101010101001011001000000;
        5'd19: row_data = 48'b000000000101101010101010101010010110100100000000;
        5'd20: row_data = 48'b000000000001010101011010010101011010010000000000;
        5'd21: row_data = 48'b000000000000010101010101011010100101000000000000;
        5'd22: row_data = 48'b000000000000000001010101010101010000000000000000;
        default: row_data = 48'd0;
        endcase
    end

    //col pixel
    always @(*) begin
        case (cell_x)
        5'd0:  color_index = row_data[47:46];
        5'd1:  color_index = row_data[45:44];
        5'd2:  color_index = row_data[43:42];
        5'd3:  color_index = row_data[41:40];
        5'd4:  color_index = row_data[39:38];
        5'd5:  color_index = row_data[37:36];
        5'd6:  color_index = row_data[35:34];
        5'd7:  color_index = row_data[33:32];
        5'd8:  color_index = row_data[31:30];
        5'd9:  color_index = row_data[29:28];
        5'd10: color_index = row_data[27:26];
        5'd11: color_index = row_data[25:24];
        5'd12: color_index = row_data[23:22];
        5'd13: color_index = row_data[21:20];
        5'd14: color_index = row_data[19:18];
        5'd15: color_index = row_data[17:16];
        5'd16: color_index = row_data[15:14];
        5'd17: color_index = row_data[13:12];
        5'd18: color_index = row_data[11:10];
        5'd19: color_index = row_data[9:8];
        5'd20: color_index = row_data[7:6];
        5'd21: color_index = row_data[5:4];
        5'd22: color_index = row_data[3:2];
        5'd23: color_index = row_data[1:0];
        default: color_index = 2'd0;
        endcase
    end

    assign pixel_on = (color_index != 2'd0);

    //color look-up table
    always @(*) begin
        case (color_index)
        2'd1: pixel_color = 24'h0A0E44;
        2'd2: pixel_color = 24'h226EFF;
        default: pixel_color = 24'd0;
        endcase
    end

endmodule
