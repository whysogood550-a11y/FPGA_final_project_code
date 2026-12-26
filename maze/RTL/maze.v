`timescale 1ns/1ns

// top module
module maze (
    input wire sys_clk,   //50MHz
    input wire sys_rst_n,
    input wire B2,        //up
    input wire B3,        //down
    input wire B4,        //left
    input wire B5,        //right

    output wire hsync,
    output wire vsync,
    output wire [15:0] rgb,
    output wire led1,
    output wire led2,
    output wire led3,
    output wire led4,
    output wire led5
);

    reg vga_clk;

    wire [3:0] press;
    wire [2:0] state;
    wire level_two;
    wire reveal_map;
    wire [3:0] knight_col;
    wire [3:0] knight_row;
    wire fire_on;
    wire [3:0] player_col;
    wire [3:0] player_row;
    wire [5:0] time_left;
    wire [9:0] pix_x;
    wire [9:0] pix_y;
    wire pix_data_req;
    wire rgb_valid;
    wire [15:0] pix_data;

    //50-25MHz
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            vga_clk <= 1'b0;
        else
            vga_clk <= ~vga_clk;
    end

    //button debounce
    key key_up_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .key_n(B2),
        .press(press[0])
    );
    key key_down_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .key_n(B3),
        .press(press[1])
    );
    key key_left_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .key_n(B4),
        .press(press[2])
    );
    key key_right_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .key_n(B5),
        .press(press[3])
    );



    //game logic
    game game_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .press(press),
        .state(state),
        .level_two(level_two),
        .reveal_map(reveal_map),
        .knight_col(knight_col),
        .knight_row(knight_row),
        .fire_on(fire_on),
        .player_col(player_col),
        .player_row(player_row),
        .time_left(time_left)
    );

    //vga control
    vga vga_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .pix_data(pix_data),
        .hsync(hsync),
        .vsync(vsync),
        .rgb(rgb),
        .rgb_valid(rgb_valid),
        .pix_data_req(pix_data_req),
        .pix_x(pix_x),
        .pix_y(pix_y)
    );



    reg [2:0] display_state;
    reg display_level_two;
    reg display_reveal_map;
    reg [5:0] display_time_left;
    reg [3:0] display_col;
    reg [3:0] display_row;
    reg [3:0] display_knight_col;
    reg [3:0] display_knight_row;
    reg display_fire_on;

    wire frame_done;


    assign frame_done = pix_data_req && (pix_x == 10'd639) && (pix_y == 10'd479);
    always @(posedge vga_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            display_state <= 3'd0;
            display_time_left <= 6'd30;
            display_col <= 4'd1;
            display_row <= 4'd1;
            display_level_two <= 1'b0;
            display_reveal_map <= 1'b0;
            display_knight_col <= 4'd13;
            display_knight_row <= 4'd1;
            display_fire_on <= 1'b0;
        end
        else if (frame_done) begin
            display_state <= state;
            display_time_left <= time_left;
            display_col <= player_col;
            display_row <= player_row;
            display_level_two <= level_two;
            display_reveal_map <= reveal_map;
            display_knight_col <= knight_col;
            display_knight_row <= knight_row;
            display_fire_on <= fire_on;
        end
    end

    //draw every pixel
    draw draw_inst (
        .clk(vga_clk),
        .rst_n(sys_rst_n),
        .pix_data_req(pix_data_req),
        .pix_x(pix_x),
        .pix_y(pix_y),
        .state(display_state),
        .level_two(display_level_two),
        .reveal_map(display_reveal_map),
        .knight_col(display_knight_col),
        .knight_row(display_knight_row),
        .fire_on(display_fire_on),
        .player_col(display_col),
        .player_row(display_row),
        .time_left(display_time_left),
        .pix_data(pix_data)
    );

    //led
    assign led1 = ~(state == 3'd0);
    assign led2 = ~(state == 3'd1);
    assign led3 = ~(state == 3'd2);
    assign led4 = ~(state == 3'd3);
    assign led5 = ~(state == 3'd1 && time_left <= 6'd10);
endmodule
