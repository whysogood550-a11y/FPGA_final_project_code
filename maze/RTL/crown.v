`timescale 1ns/1ns

//crown with 24x24
module crown (
    input wire [4:0] cell_x,
    input wire [4:0] cell_y,
    output wire pixel_on,
    output reg [23:0] pixel_color
);
    reg [95:0] row_data;
    reg [3:0] color_index;

    //crown appearance
    //row pixel
    always @(*) begin
        case (cell_y)
        5'd1:  row_data = 96'h000000000001100000000000;
        5'd2:  row_data = 96'h000000000014410000000000;
        5'd3:  row_data = 96'h000000000014410000000000;
        5'd4:  row_data = 96'h000000000001100000000000;
        5'd5:  row_data = 96'h001100000001100000001100;
        5'd6:  row_data = 96'h014410000013310000014410;
        5'd7:  row_data = 96'h001100111013310111001100;
        5'd8:  row_data = 96'h001100111013310111001100;
        5'd9:  row_data = 96'h001101566142231555101100;
        5'd10: row_data = 96'h014415555122231555613310;
        5'd11: row_data = 96'h012221611222223115133310;
        5'd12: row_data = 96'h012221611222223115133310;
        5'd13: row_data = 96'h012222122221142331333310;
        5'd14: row_data = 96'h001122222217712223331100;
        5'd15: row_data = 96'h001124244217712442431100;
        5'd16: row_data = 96'h001124244217712442431100;
        5'd17: row_data = 96'h001122222221122222331100;
        5'd18: row_data = 96'h000012222222222223310000;
        5'd19: row_data = 96'h001111111111111111111100;
        5'd20: row_data = 96'h014422222222222333333310;
        5'd21: row_data = 96'h014422222222222333333310;
        5'd22: row_data = 96'h001111111111111111111100;
        default: row_data = 96'd0;
        endcase
    end

    //col pixel
    always @(*) begin
        case (cell_x)
        5'd0:  color_index = row_data[95:92];
        5'd1:  color_index = row_data[91:88];
        5'd2:  color_index = row_data[87:84];
        5'd3:  color_index = row_data[83:80];
        5'd4:  color_index = row_data[79:76];
        5'd5:  color_index = row_data[75:72];
        5'd6:  color_index = row_data[71:68];
        5'd7:  color_index = row_data[67:64];
        5'd8:  color_index = row_data[63:60];
        5'd9:  color_index = row_data[59:56];
        5'd10: color_index = row_data[55:52];
        5'd11: color_index = row_data[51:48];
        5'd12: color_index = row_data[47:44];
        5'd13: color_index = row_data[43:40];
        5'd14: color_index = row_data[39:36];
        5'd15: color_index = row_data[35:32];
        5'd16: color_index = row_data[31:28];
        5'd17: color_index = row_data[27:24];
        5'd18: color_index = row_data[23:20];
        5'd19: color_index = row_data[19:16];
        5'd20: color_index = row_data[15:12];
        5'd21: color_index = row_data[11:8];
        5'd22: color_index = row_data[7:4];
        5'd23: color_index = row_data[3:0];
        default: color_index = 4'd0;
        endcase
    end

    assign pixel_on = (color_index != 4'd0);

    //color look-up table
    always @(*) begin
        case (color_index)
        4'd1: pixel_color = 24'h12121A;
        4'd2: pixel_color = 24'hFFC940;
        4'd3: pixel_color = 24'hF59530;
        4'd4: pixel_color = 24'hFFEA82;
        4'd5: pixel_color = 24'hDC729A;
        4'd6: pixel_color = 24'h7A4262;
        4'd7: pixel_color = 24'h2A9ABC;
        default: pixel_color = 24'd0;
        endcase
    end

endmodule
