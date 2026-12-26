`timescale 1ns/1ns

module tb_map;

    reg level_two = 1'b0;
    reg [3:0] col = 4'd0;
    reg [3:0] row = 4'd0;
    wire wall;
    wire is_portal;
    wire [3:0] dest_col;
    wire [3:0] dest_row;

    map dut (
        .level_two(level_two),
        .col(col),
        .row(row),
        .wall(wall),
        .is_portal(is_portal),
        .portal_to_col(dest_col),
        .portal_to_row(dest_row)
    );

    initial begin
        $dumpfile("tb_map.vcd");
        $dumpvars(0, tb_map);

        // level 1: wall (0,0), start (1,1), portal (3,5)&(7,7), exit (12,12)
        level_two = 1'b0;
        col = 4'd0;  row = 4'd0;  #40;
        col = 4'd1;  row = 4'd1;  #40;
        col = 4'd3;  row = 4'd5;  #40;
        col = 4'd7;  row = 4'd7;  #40;
        col = 4'd12; row = 4'd12; #40;

        // level 2: start (1,1), no portal, exit (14,14)
        level_two = 1'b1;
        col = 4'd1;  row = 4'd1;  #40;
        col = 4'd3;  row = 4'd5;  #40;
        col = 4'd7;  row = 4'd7;  #40;
        col = 4'd14; row = 4'd14; #40;

        #40 $finish;
    end

endmodule
