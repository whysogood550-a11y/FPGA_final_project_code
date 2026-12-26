`timescale 1ns/1ns

//Moore state machine
module game (
    input wire clk,
    input wire rst_n,
    input wire [3:0] press,
    output wire [2:0] state,
    output reg [3:0] player_col,
    output reg [3:0] player_row,
    output reg [5:0] time_left,
    output reg level_two,
    output wire reveal_map,
    output wire [3:0] knight_col,
    output wire [3:0] knight_row,
    output wire fire_on
);
    parameter clk_freq = 6700000;
    parameter time_ground = 6'd30;
    parameter time_dungeon = 6'd60;
    localparam clk_per_ms = clk_freq / 1000;

    localparam START = 3'd0;
    localparam PLAY = 3'd1;
    localparam WIN = 3'd2;
    localparam LOSE = 3'd3;
    localparam FOG_INTRO = 3'd4;

    reg [2:0] st_next;
    reg [2:0] st_cur;
    reg [3:0] next_col;
    reg [3:0] next_row;
    reg [3:0] step_dir;
    reg [3:0] move_col;
    reg [3:0] move_row;
    reg [23:0] ms_cnt;
    reg [9:0] sec_cnt;
    reg [2:0] reveal_seconds;

    wire is_wall;
    wire is_portal;
    wire [3:0] portal_to_col;
    wire [3:0] portal_to_row;
    wire any_press;
    wire can_move;
    wire reach_exit;
    wire ms_full;
    wire sec_full;
    wire half_sec_full;
    wire time_up;
    wire fog_active;
    wire [3:0] map_last;
    wire [3:0] exit_cell;

    wire hazard_active;
    wire [3:0] knight_row_next;
    wire fire_nexton;
    wire hit_hazard;

    reg hit_knight;
    reg hit_fire;

    assign state = st_cur;

    //ground exit at (12,12), dungeon exit at (14,14)
    assign map_last = level_two ? 4'd15 : 4'd13;
    assign exit_cell = level_two ? 4'd14 : 4'd12;

    //check wall and portal
    map map_inst (
        .level_two(level_two),
        .col(next_col),
        .row(next_row),
        .wall(is_wall),
        .is_portal(is_portal),
        .portal_to_col(portal_to_col),
        .portal_to_row(portal_to_row)
        );

    //B2 up, B3 down, B4 left, B5 right
    always @(*) begin
        case (press)
            4'b0001:
                step_dir = (player_row > 4'd0) ? press : 4'b0000;
            4'b0010:
                step_dir = (player_row < map_last) ? press : 4'b0000;
            4'b0100:
                step_dir = (player_col > 4'd0) ? press : 4'b0000;
            4'b1000:
                step_dir = (player_col < map_last) ? press : 4'b0000;
            default: step_dir = 4'b0000;
        endcase
    end

    //next col
    always @(*) begin
        if (step_dir == 4'b0100)
            next_col = player_col - 1'b1;
        else if (step_dir == 4'b1000)
            next_col = player_col + 1'b1;
        else
            next_col = player_col;
    end

    //next row
    always @(*) begin
        if (step_dir == 4'b0001)
            next_row = player_row - 1'b1;
        else if (step_dir == 4'b0010)
            next_row = player_row + 1'b1;
        else
            next_row = player_row;
    end

    assign any_press = (press != 4'b0000);
    assign can_move = (step_dir != 4'b0000) && (!is_wall) && (time_left > 6'd0);
    assign reach_exit = can_move && (next_col == exit_cell) && (next_row == exit_cell);

    //get portal，jump col
    always @(*) begin
        if (st_cur == PLAY && can_move) begin
            if (is_portal)
                move_col = portal_to_col;
            else
                move_col = next_col;
        end
        else
            move_col = player_col;
        end

    //jump row
    always @(*) begin
        if (st_cur == PLAY && can_move) begin
            if (is_portal)
                move_row = portal_to_row;
            else
                move_row = next_row;
        end
        else
            move_row = player_row;
    end

    assign ms_full = (st_cur == PLAY) && (time_left > 6'd0) && (ms_cnt == clk_per_ms - 1);
    assign sec_full = ms_full && (sec_cnt == 10'd999);
    assign half_sec_full = ms_full && ((sec_cnt == 10'd499) || (sec_cnt == 10'd999));
    assign time_up = (sec_full && (time_left == 6'd1)) || (time_left == 6'd0);
    assign fog_active = (st_cur == PLAY) && level_two;
    assign reveal_map = fog_active && (reveal_seconds == 3'd5);
    assign hazard_active = fog_active && (time_left > 6'd0);

    //knight and fire in dungeon
    knight knight_inst (
        .clk(clk),
        .rst_n(rst_n),
        .active(hazard_active),
        .half_sec_tick(half_sec_full),
        .knight_col(knight_col),
        .knight_row(knight_row),
        .row_next(knight_row_next)
    );

    fire fire_inst (
        .clk(clk),
        .rst_n(rst_n),
        .active(hazard_active),
        .sec_tick(sec_full),
        .fire_on(fire_on),
        .fire_nexton(fire_nexton)
    );

    //hit knight
    always @(*) begin
        if (!hazard_active)
            hit_knight = 1'b0;
        else if (player_col == knight_col && player_row == knight_row)
            hit_knight = 1'b1;
        else if (move_col == knight_col && move_row == knight_row_next)
            hit_knight = 1'b1;
        else if (player_col == knight_col && player_row == knight_row_next &&
                 move_col == knight_col && move_row == knight_row)
            hit_knight = 1'b1;
        else
            hit_knight = 1'b0;
    end

    //hit fire(row 5 col 7~9)
    always @(*) begin
        if (!hazard_active)
            hit_fire = 1'b0;
        else if (fire_on && player_row == 4'd5 && player_col >= 4'd7 && player_col <= 4'd9)
            hit_fire = 1'b1;
        else if ((fire_on || fire_nexton) && move_row == 4'd5 && move_col >= 4'd7 && move_col <= 4'd9)
            hit_fire = 1'b1;
        else
            hit_fire = 1'b0;
    end

    assign hit_hazard = hit_knight || hit_fire;

    //current state
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            st_cur <= START;
        else
            st_cur <= st_next;
    end

    //next state
    always @(*) begin
        st_next = st_cur;
        case (st_cur)
        START, FOG_INTRO, WIN, LOSE: begin
            if (any_press)
                st_next = PLAY;
        end
        PLAY: begin
            if (hit_hazard)
                st_next = LOSE;
            else if (reach_exit && !level_two)
                st_next = FOG_INTRO;
            else if (reach_exit)
                st_next = WIN;
            else if (time_up)
                st_next = LOSE;
        end
        default: st_next = START;
        endcase
    end

    //dungeonflag
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            level_two <= 1'b0;
        else if (st_cur == FOG_INTRO && any_press)
            level_two <= 1'b1;
        else if (st_cur == WIN && any_press)
            level_two <= 1'b0;
        else
            level_two <= level_two;
    end

    //thief col reg
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            player_col <= 4'd1;
        else if (st_cur != PLAY && any_press)
            player_col <= 4'd1;
        else if (st_cur == PLAY && can_move)
            player_col <= move_col;
        else
            player_col <= player_col;
    end

    //theif row reg
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            player_row <= 4'd1;
        else if (st_cur != PLAY && any_press)
            player_row <= 4'd1;
        else if (st_cur == PLAY && can_move)
            player_row <= move_row;
        else
            player_row <= player_row;
    end

    //circles per ms
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            ms_cnt <= 24'd0;
        else if (st_cur != PLAY || time_left == 6'd0)
            ms_cnt <= 24'd0;
        else if (ms_full)
            ms_cnt <= 24'd0;
        else
            ms_cnt <= ms_cnt + 1'b1;
    end

    //1000ms-1s
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sec_cnt <= 10'd0;
        else if (st_cur != PLAY || time_left == 6'd0)
            sec_cnt <= 10'd0;
        else if (sec_full)
            sec_cnt <= 10'd0;
        else if (ms_full)
            sec_cnt <= sec_cnt + 1'b1;
        else
            sec_cnt <= sec_cnt;
    end

    //5s show all map
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            reveal_seconds <= 3'd0;
        else if (!fog_active)
            reveal_seconds <= 3'd0;
        else if (sec_full) begin
            if (reveal_map)
                reveal_seconds <= 3'd1;
            else
                reveal_seconds <= reveal_seconds + 1'b1;
        end
        else
            reveal_seconds <= reveal_seconds;
    end

    //per second reduce 1
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            time_left <= time_ground;
        else if (st_cur != PLAY && any_press) begin
            if (st_cur == FOG_INTRO || (st_cur == LOSE && level_two))
                time_left <= time_dungeon;
            else
                time_left <= time_ground;
        end
        else if (sec_full)
            time_left <= time_left - 1'b1;
        else
            time_left <= time_left;
    end

endmodule
