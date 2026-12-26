`timescale 1ns/1ns

module tb_draw;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg pix_data_req = 1'b0;
    reg [9:0] pix_x = 10'd0;
    reg [9:0] pix_y = 10'd0;
    reg [2:0] state = 3'd0;
    reg level_two = 1'b0;
    reg reveal_map = 1'b0;
    reg [3:0] player_col = 4'd1;
    reg [3:0] player_row = 4'd1;
    reg [5:0] time_left = 6'd30;
    reg [3:0] knight_col = 4'd13;
    reg [3:0] knight_row = 4'd7;
    reg fire_on = 1'b0;
    wire [15:0] pix_data;

    always #20 clk = ~clk;

    draw dut (
        .clk(clk),
        .rst_n(rst_n),
        .pix_data_req(pix_data_req),
        .pix_x(pix_x),
        .pix_y(pix_y),
        .state(state),
        .level_two(level_two),
        .reveal_map(reveal_map),
        .player_col(player_col),
        .player_row(player_row),
        .time_left(time_left),
        .knight_col(knight_col),
        .knight_row(knight_row),
        .fire_on(fire_on),
        .pix_data(pix_data)
    );

    initial begin
        $dumpfile("tb_draw.vcd");
        $dumpvars(0, tb_draw);

        #100 rst_n = 1'b1;
        pix_data_req = 1'b1;

        // start page
        pix_x = 10'd280; pix_y = 10'd148; #80;

        // level 1: player, portal, stair, time bar
        state = 3'd1;
        pix_x = 10'd60;  pix_y = 10'd108; #80; // player (1,1)
        pix_x = 10'd108; pix_y = 10'd204; #80; // portal (3,5)
        pix_x = 10'd324; pix_y = 10'd372; #80; // exit (12,12)
        pix_x = 10'd450; pix_y = 10'd170; #80; // time bar

        // fog intro page
        state = 3'd4;
        pix_x = 10'd240; pix_y = 10'd148; #80;

        // level 2: fog, show map, knight, fire, crown
        state = 3'd1;
        level_two = 1'b1;
        time_left = 6'd60;
        pix_x = 10'd372; pix_y = 10'd420; #80; // in fog
        reveal_map = 1'b1;
        fire_on = 1'b1;
        pix_x = 10'd348; pix_y = 10'd252; #80; // knight (13,7)
        pix_x = 10'd228; pix_y = 10'd204; #80; // fire (8,5)
        pix_x = 10'd372; pix_y = 10'd420; #80; // crown (14,14)

        // win and lose
        state = 3'd2;
        pix_x = 10'd240; pix_y = 10'd148; #80;
        state = 3'd3;
        pix_x = 10'd240; pix_y = 10'd148; #80;

        pix_data_req = 1'b0;
        #80 $finish;
    end

endmodule
