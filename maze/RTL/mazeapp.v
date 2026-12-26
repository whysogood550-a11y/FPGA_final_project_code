`timescale 1ns/1ns

//thief，crown，portal，stairs
module mazeapp (
    input wire [4:0] cell_x,
    input wire [4:0] cell_y,

    output wire thief_on,
    output wire [23:0] thief_color,
    output wire crown_on,
    output wire [23:0] crown_color,
    output wire portal_on,
    output wire [23:0] portal_color,
    output wire stair_on,
    output reg [23:0] stair_color
    );
    reg [4:0] stair_left;
    reg [4:0] stair_top;

    wire stair_dark;
    wire stair_light;

    thief thief_inst(
        .cell_x(cell_x),
        .cell_y(cell_y),
        .pixel_on(thief_on),
        .pixel_color(thief_color)
    );
    crown crown_inst(
        .cell_x(cell_x),
        .cell_y(cell_y),
        .pixel_on(crown_on),
        .pixel_color(crown_color)
    );
    portal portal_inst (
        .cell_x(cell_x),
        .cell_y(cell_y),
        .pixel_on(portal_on),
        .pixel_color(portal_color)
    );

    //stair left
    always @(*) begin
        if (cell_x >= 5'd17)
        stair_left = 5'd17;
        else if (cell_x >= 5'd12)
        stair_left = 5'd12;
        else if (cell_x >= 5'd7)
        stair_left = 5'd7;
        else
        stair_left = 5'd2;
    end
    
    //stair top
    always @(*) begin
        if (cell_x >= 5'd17)
        stair_top = 5'd2;
        else if (cell_x >= 5'd12)
        stair_top = 5'd7;
        else if (cell_x >= 5'd7)
        stair_top = 5'd12;
        else
        stair_top = 5'd17;
    end

    assign stair_on = cell_x >= 5'd2 && cell_x <= 5'd21 && cell_y >= stair_top && cell_y <= 5'd21;


    assign stair_dark = (cell_x == 5'd21) || (cell_y == 5'd21) || (cell_x == stair_left && cell_y < stair_top + 5'd5);

    assign stair_light = (cell_y == stair_top) || (cell_y == stair_top + 5'd1);
    
    //stair color
    always @(*) begin
        if (stair_dark)
        stair_color = 24'h523E30;
        else if (stair_light)
        stair_color = 24'hFFCD7A;
        else
        stair_color = 24'hC48E4A;
    end

endmodule
