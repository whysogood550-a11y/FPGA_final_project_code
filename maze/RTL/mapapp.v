`timescale 1ns/1ns

// wall and road color
module mapapp (
    input wire level_two,
    input wire [4:0] cell_x,
    input wire [4:0] cell_y,
    input wire wall,
    input wire wall_up,
    input wire wall_down,
    input wire wall_left,
    input wire wall_right,

    output reg [23:0] tile_color
    );

    wire [23:0] floor_color;
    wire [23:0] floor_dark;
    wire [23:0] wall_base;
    wire [23:0] wall_line;
    wire [23:0] wall_light;
    wire [23:0] wall_top;
    wire [23:0] wall_dark;
    wire [4:0] brick_split_x;
    wire brick_line;
    wire top_edge, top_light, left_light, right_shadow, bottom_shadow;
    wire floor_shadow;

    reg [23:0] brick_color;
    reg [23:0] road_color;

    //maps to which level
    assign floor_color = level_two ? 24'h828A8C : 24'hEED6B4;
    assign floor_dark = level_two ? 24'h626A6C : 24'hCCB99A;
    assign wall_base = level_two ? 24'hBCBCBC : 24'hA45E48;
    assign wall_line = level_two ? 24'h626E6C : 24'h8A4E3A;
    assign wall_light = level_two ? 24'hCCD2D5 : 24'hBC7552;
    assign wall_top = level_two ? 24'hDCE2E5 : 24'hD5956A;
    assign wall_dark = level_two ? 24'h525E5A : 24'h623E30;

    //wall appearance by judge
    assign brick_split_x = (cell_y < 5'd12) ? 5'd12 : 5'd6;
    assign brick_line = (cell_y == 5'd0) || (cell_y == 5'd12) || (cell_x == brick_split_x);
    assign top_edge = !wall_up && (cell_y < 5'd2);
    assign top_light = !wall_up && (cell_y == 5'd2);
    assign left_light = !wall_left && (cell_x == 5'd0) && (cell_y >= 5'd2);
    assign right_shadow = !wall_right && (cell_x >= 5'd22) && (cell_y >= 5'd1);
    assign bottom_shadow = !wall_down && (cell_y >= 5'd20);

    //road shadow
    assign floor_shadow = (wall_up && cell_y < 5'd2) || (wall_left && cell_x == 5'd0);

    //wall pixel color
    always @(*) begin
        brick_color = wall_base;
        if (brick_line)
            brick_color = wall_line;
        if (top_edge)
            brick_color = wall_top;
        if (top_light || left_light)
            brick_color = wall_light;
        if (right_shadow || bottom_shadow)
            brick_color = wall_dark;
    end

    //road color
    always @(*) begin
        road_color = floor_color;
        if (floor_shadow)
            road_color = floor_dark;
    end

    //wall or road
    always @(*) begin
        if (wall)
            tile_color = brick_color;
        else
            tile_color = road_color;
    end

endmodule
