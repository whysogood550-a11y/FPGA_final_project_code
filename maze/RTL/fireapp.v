`timescale 1ns/1ns

module fireapp (
    input wire [4:0] cell_x,
    input wire [4:0] cell_y,
    input wire [1:0] flame_part, // 0 left, 1 mid, 2 right

    output wire source_on,
    output reg [23:0] source_color,
    output wire flame_on,
    output reg [23:0] flame_color
);
    reg [143:0] row_data;
    reg [47:0] part_data;
    reg [1:0] color_index;

    wire source_body;
    wire source_hole;
    wire source_edge;

    // fire source at wall (10,5)
    assign source_body = (cell_x <= 5'd16) && (cell_y >= 5'd5) && (cell_y <= 5'd19);
    assign source_hole = (cell_x <= 5'd6) && (cell_y >= 5'd8) && (cell_y <= 5'd16);
    assign source_edge = (cell_y == 5'd5) || (cell_x == 5'd16);
    assign source_on = source_body;

    //fire color by judge 
    always @(*) begin
        if (source_hole)
            source_color = 24'h222522;
        else if (source_edge)
            source_color = 24'hD4DADC;
        else
            source_color = 24'h545554;
    end

    //fire appearance
    //row pixel
    always @(*) begin
        case (cell_y)
        5'd4, 5'd20:  row_data = 144'h000000000000000000000000000055000000;
        5'd5, 5'd19:  row_data = 144'h000000000000000000000055005555550000;
        5'd6, 5'd18:  row_data = 144'h0000000000000000005500555555AA555500;
        5'd7, 5'd17:  row_data = 144'h0000000000005500555555AA55AAAAAA5555;
        5'd8, 5'd16:  row_data = 144'h000000000055555555AA55AAAAAAFFAAAA55;
        5'd9, 5'd15:  row_data = 144'h000000550055AA55AAAAAAFFAAFFFFFFAAAA;
        5'd10, 5'd14: row_data = 144'h0000555555AAAAAAAAFFAAFFFFFFFFFFFFAA;
        5'd11, 5'd13: row_data = 144'h005555AA55AAAAAAFFFFFFFFFFFFFFFFFFFF;
        5'd12:        row_data = 144'h555555AAAAAAAAFFFFFFFFFFFFFFFFFFFFFF;
        default:      row_data = 144'd0;
        endcase
    end

    //3 cells
    always @(*) begin
        case (flame_part)
        2'd0: part_data = row_data[143:96];
        2'd1: part_data = row_data[95:48];
        2'd2: part_data = row_data[47:0];
        default: part_data = 48'd0;
        endcase
    end

    //col pixel
    always @(*) begin
        case (cell_x)

        5'd0:  color_index = part_data[47:46];
        5'd1:  color_index = part_data[45:44];
        5'd2:  color_index = part_data[43:42];
        5'd3:  color_index = part_data[41:40];
        5'd4:  color_index = part_data[39:38];
        5'd5:  color_index = part_data[37:36];
        5'd6:  color_index = part_data[35:34];
        5'd7:  color_index = part_data[33:32];
        5'd8:  color_index = part_data[31:30];
        5'd9:  color_index = part_data[29:28];
        5'd10: color_index = part_data[27:26];
        5'd11: color_index = part_data[25:24];
        5'd12: color_index = part_data[23:22];
        5'd13: color_index = part_data[21:20];
        5'd14: color_index = part_data[19:18];
        5'd15: color_index = part_data[17:16];
        5'd16: color_index = part_data[15:14];
        5'd17: color_index = part_data[13:12];
        5'd18: color_index = part_data[11:10];
        5'd19: color_index = part_data[9:8];
        5'd20: color_index = part_data[7:6];
        5'd21: color_index = part_data[5:4];
        5'd22: color_index = part_data[3:2];
        5'd23: color_index = part_data[1:0];
        default: color_index = 2'd0;
        endcase
        end

    assign flame_on = (color_index != 2'd0);

    //color look-up table
    always @(*) begin
        case (color_index)

        2'd1: flame_color = 24'hFF3A20;
        2'd2: flame_color = 24'hFF8D20;
        2'd3: flame_color = 24'hFFFF40;
        default: flame_color = 24'd0;
        endcase
        end

endmodule
