`timescale 1ns/1ns

//draw screen pixel color
module draw (
    input wire clk,
    input wire rst_n,
    input wire pix_data_req,
    input wire [9:0] pix_x,
    input wire [9:0] pix_y,
    input wire [2:0] state,
    input wire level_two,
    input wire reveal_map,
    input wire [3:0] player_col,
    input wire [3:0] player_row,
    input wire [5:0] time_left,
    input wire [3:0] knight_col,
    input wire [3:0] knight_row,
    input wire fire_on,

    output reg [15:0] pix_data
    );
    localparam START = 3'd0;
    localparam PLAY = 3'd1;
    localparam WIN = 3'd2;
    localparam LOSE = 3'd3;
    localparam FOG_INTRO = 3'd4;
    localparam [9:0] MAP_LEFT = 10'd24;
    localparam [9:0] MAP_TOP = 10'd72;
    localparam [9:0] CELL_SIZE = 10'd24;
    localparam [23:0] FOG_COLOR = 24'h686868;

    wire play_on, in_map, is_exit, is_player, is_portal, wall;
    wire cell_visible, fog_on;
    wire [9:0] map_x, map_y, map_side;
    wire [3:0] map_last, exit_cell;
    wire [3:0] col, row;
    wire [4:0] cell_x, cell_y;
    wire [3:0] up_row, down_row, left_col, right_col;
    wire up_wall_raw, down_wall_raw, left_wall_raw, right_wall_raw;
    wire wall_up, wall_down, wall_left, wall_right;
    wire [23:0] tile_color, thief_color, crown_color, portal_color, stair_color;
    wire thief_on, crown_on, portal_on, stair_on;
    wire goal_icon_area, goal_on;
    wire [4:0] goal_x, goal_y;
    wire goal_crown_on, goal_stair_on;
    wire [23:0] goal_crown_color, goal_stair_color, goal_color;
    wire [23:0] panel_color, normal_text_color, sub_text_color, gold_color, timer_color;
    wire text_on, title_on, time_on, sub_text_on, gold_on;
    wire [15:0] rgb565;
    wire is_knight, is_fire_src, is_flame;
    wire knight_pixel_on, src_pixel_on, flame_pixel_on;
    wire [23:0] knight_color, src_color, flame_color;
    wire [1:0] flame_part;

    reg [23:0] map_color, font_color, rgb888;
    reg [23:0] door_color;

    wire start_on, dark_wood, door_seam;
    wire handle_y, left_handle, right_handle;

    //start page wood door
    assign start_on = (state == START);
    assign dark_wood = pix_x[6];
    assign door_seam = (pix_x == 10'd319) || (pix_x == 10'd320);

    //door handle
    assign handle_y = (pix_y >= 10'd246) && (pix_y < 10'd266);
    assign left_handle = handle_y && (pix_x >= 10'd266) && (pix_x < 10'd286);
    assign right_handle = handle_y && (pix_x >= 10'd354) && (pix_x < 10'd374);

    always @(*) begin
        if (left_handle || right_handle)
            door_color = 24'hF5D530;
        else if (door_seam)
            door_color = 24'h6A3A30;
        else if (dark_wood)
            door_color = 24'h9A5E48;
        else
            door_color = 24'hA45E48;
        end

    // map col row and offset in cell
    assign play_on = (state == PLAY);
    assign map_side = level_two ? 10'd384 : 10'd336;
    assign map_last = level_two ? 4'd15 : 4'd13;
    assign exit_cell = level_two ? 4'd14 : 4'd12;
    assign in_map = pix_x >= MAP_LEFT && pix_x < MAP_LEFT + map_side && pix_y >= MAP_TOP  && pix_y < MAP_TOP  + map_side;
    assign map_x = in_map ? (pix_x - MAP_LEFT) : 10'd0;
    assign map_y = in_map ? (pix_y - MAP_TOP)  : 10'd0;
    assign col = map_x / CELL_SIZE;
    assign row = map_y / CELL_SIZE;
    assign cell_x = map_x % CELL_SIZE;
    assign cell_y = map_y % CELL_SIZE;
    assign is_exit = (col == exit_cell && row == exit_cell);

    map map_inst (
        .level_two(level_two),
        .col(col),
        .row(row),
        .wall(wall),
        .is_portal(is_portal),
        .portal_to_col(),
        .portal_to_row()
    );

    //check 4 side wall for shadow
    assign up_row = row - 4'd1;
    assign down_row = row + 4'd1;
    assign left_col = col - 4'd1;
    assign right_col = col + 4'd1;

    map upper_tile (
        .level_two(level_two),
        .col(col),
        .row(up_row),
        .wall(up_wall_raw),
        .is_portal(),
        .portal_to_col(),
        .portal_to_row()
    );
    map lower_tile (
        .level_two(level_two),
        .col(col),
        .row(down_row),
        .wall(down_wall_raw),
        .is_portal(),
        .portal_to_col(),
        .portal_to_row()
    );
    map left_tile (
        .level_two(level_two),
        .col(left_col),
        .row(row),
        .wall(left_wall_raw),
        .is_portal(),
        .portal_to_col(),
        .portal_to_row()
    );
    map right_tile (
        .level_two(level_two),
        .col(right_col),
        .row(row),
        .wall(right_wall_raw),
        .is_portal(),
        .portal_to_col(),
        .portal_to_row()
    );

    assign wall_up = (row != 4'd0) && up_wall_raw;
    assign wall_down = (row != map_last) && down_wall_raw;
    assign wall_left = (col != 4'd0) && left_wall_raw;
    assign wall_right = (col != map_last) && right_wall_raw;

    //dungeon fog mask
    fog fog_inst (
        .col(col),
        .row(row),
        .player_col(player_col),
        .player_row(player_row),
        .cell_visible(cell_visible)
    );

    assign fog_on = level_two && !reveal_map && !cell_visible;

    assign is_player = (col == player_col && row == player_row);

    //knight and fire position
    assign is_knight = level_two && (col == knight_col) && (row == knight_row);
    assign is_fire_src = level_two && (col == 4'd10) && (row == 4'd5);
    assign is_flame = level_two && fire_on && (row == 4'd5) && (col >= 4'd7) && (col <= 4'd9);
    assign flame_part = is_flame ? (col - 4'd7) : 2'd0;

    knightapp knight_picture (
        .cell_x(cell_x),
        .cell_y(cell_y),
        .pixel_on(knight_pixel_on),
        .pixel_color(knight_color)
    );

    fireapp fire_picture (
        .cell_x(cell_x),
        .cell_y(cell_y),
        .flame_part(flame_part),
        .source_on(src_pixel_on),
        .source_color(src_color),
        .flame_on(flame_pixel_on),
        .flame_color(flame_color)
    );

    //wall road, icon,UI and text
    mapapp tiles_inst (
        .level_two(level_two),
        .cell_x(cell_x),
        .cell_y(cell_y),
        .wall(wall),
        .wall_up(wall_up),
        .wall_down(wall_down),
        .wall_left(wall_left),
        .wall_right(wall_right),
        .tile_color(tile_color)
    );
    mazeapp icons_inst (
        .cell_x(cell_x),
        .cell_y(cell_y),
        .thief_on(thief_on),
        .thief_color(thief_color),
        .crown_on(crown_on),
        .crown_color(crown_color),
        .portal_on(portal_on),
        .portal_color(portal_color),
        .stair_on(stair_on),
        .stair_color(stair_color)
    );
    maze_UI panel_inst (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .level_two(level_two),
        .time_left(time_left),
        .panel_color(panel_color),
        .text_color(normal_text_color),
        .sub_text_color(sub_text_color),
        .gold_color(gold_color),
        .timer_color(timer_color)
    );
    text text_inst (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .state(state),
        .level_two(level_two),
        .time_left(time_left),
        .text_on(text_on),
        .title_on(title_on),
        .time_on(time_on),
        .sub_text_on(sub_text_on),
        .gold_on(gold_on)
    );

    // right panel goal icon
    assign goal_icon_area = pix_x >= 10'd445 && pix_x < 10'd469 &&
                            pix_y >= 10'd281 && pix_y < 10'd305;
    assign goal_x = goal_icon_area ? (pix_x - 10'd445) : 5'd0;
    assign goal_y = goal_icon_area ? (pix_y - 10'd281) : 5'd0;

    mazeapp goal_icon (
        .cell_x(goal_x),
        .cell_y(goal_y),
        .thief_on(),
        .thief_color(),
        .crown_on(goal_crown_on),
        .crown_color(goal_crown_color),
        .portal_on(),
        .portal_color(),
        .stair_on(goal_stair_on),
        .stair_color(goal_stair_color)
    );

    assign goal_on = goal_icon_area && (level_two ? goal_crown_on : goal_stair_on);
    assign goal_color = level_two ? goal_crown_color : goal_stair_color;

    //map color
    always @(*) begin
        map_color = tile_color;
        if (is_exit && !wall) begin
            if (level_two && crown_on)
                map_color = crown_color;
            else if (!level_two && stair_on)
                map_color = stair_color;
        end
        if (is_portal && portal_on)
            map_color = portal_color;
        if (is_fire_src && src_pixel_on)
            map_color = src_color;
        if (is_flame && flame_pixel_on && !wall)
            map_color = flame_color;
        if (is_knight && knight_pixel_on && !wall)
            map_color = knight_color;
        if (is_player && thief_on)
            map_color = thief_color;
        if (fog_on)
            map_color = FOG_COLOR;
    end

    //text color
    always @(*) begin
        font_color = 24'hFFFFFF;
        if (start_on)
            font_color = 24'hFFEECC;
        else if (play_on) begin
            if (time_on)
                font_color = timer_color;
            else if (sub_text_on)
                font_color = sub_text_color;
            else if (gold_on)
                font_color = gold_color;
            else
                font_color = normal_text_color;
        end
        else if (title_on) begin
            case (state)
            WIN: font_color = 24'h00FF00;
            LOSE: font_color = 24'hFF0000;
            FOG_INTRO: font_color = 24'hFFFFFF;
            default: font_color = 24'hFFFF00;
            endcase
        end
    end

    //final screen color
    always @(*) begin
        rgb888 = (state == FOG_INTRO) ? FOG_COLOR : 24'h1A1E2A;
        if (start_on)
            rgb888 = door_color;
        else if (play_on) begin
            rgb888 = panel_color;
            if (in_map)
                rgb888 = map_color;
            if (goal_on)
                rgb888 = goal_color;
        end
        if (text_on)
            rgb888 = font_color;
    end

    //rgb888 to rgb565
    assign rgb565 = {rgb888[23:19], rgb888[15:10], rgb888[7:3]};

    //output pix_data
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pix_data <= 16'd0;
        else if (pix_data_req)
            pix_data <= rgb565;
        else
            pix_data <= 16'd0;
    end

endmodule
