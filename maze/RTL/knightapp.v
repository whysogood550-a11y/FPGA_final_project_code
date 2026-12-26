`timescale 1ns/1ns

//knight with 24x24
module knightapp (
    input wire [4:0] cell_x,
    input wire [4:0] cell_y,
    output wire pixel_on,
    output reg [23:0] pixel_color
);
    reg [95:0] row_data;
    reg [3:0] color_index;

    //knight appearance
    //row pixel
    always @(*) begin
        case (cell_y)
        5'd0:  row_data = 96'h000000000000000044444000;
        5'd1:  row_data = 96'h000000000000444444444000;
        5'd2:  row_data = 96'h000000000000444444444000;
        5'd3:  row_data = 96'h000000000000444444444000;
        5'd4:  row_data = 96'h000000000000444444000000;
        5'd5:  row_data = 96'h000000011111111114000000;
        5'd6:  row_data = 96'h000001122222222251100000;
        5'd7:  row_data = 96'h000011233333322255110000;
        5'd8:  row_data = 96'h000012233333322255510000;
        5'd9:  row_data = 96'h000122233333322255551000;
        5'd10: row_data = 96'h000111111111111111111000;
        5'd11: row_data = 96'h001133333333333333331100;
        5'd12: row_data = 96'h001122122212221222121100;
        5'd13: row_data = 96'h001122122212221222121100;
        5'd14: row_data = 96'h001122122212221222121100;
        5'd15: row_data = 96'h001122122212221222121100;
        5'd16: row_data = 96'h000122122212221222121000;
        5'd17: row_data = 96'h000111111111111111111000;
        5'd18: row_data = 96'h000012222223322255510000;
        5'd19: row_data = 96'h000011222223322255110000;
        5'd20: row_data = 96'h000001122223322251100000;
        5'd21: row_data = 96'h000000011222222110000000;
        5'd22: row_data = 96'h000000000111111000000000;
        5'd23: row_data = 96'h000000000000000000000000;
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
        4'd1: pixel_color = 24'h222522;
        4'd2: pixel_color = 24'h8A8A8A;
        4'd3: pixel_color = 24'hD4DADC;
        4'd4: pixel_color = 24'hCC3232;
        4'd5: pixel_color = 24'h545554;
        default: pixel_color = 24'd0;
        endcase
    end

endmodule
