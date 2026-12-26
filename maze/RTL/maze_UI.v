`timescale 1ns/1ns

//UI
module maze_UI (
    input wire [9:0] pix_x,
    input wire [9:0] pix_y,
    input wire level_two,
    input wire [5:0] time_left,

    output reg [23:0] panel_color,
    output wire [23:0] text_color,
    output wire [23:0] sub_text_color,
    output wire [23:0] gold_color,
    output wire [23:0] timer_color
);
    wire [23:0] bg_color;
    wire [23:0] fill_color;
    wire [23:0] inner_color;
    wire [23:0] line_color;
    wire [23:0] corner_color;
    wire [23:0] warning_color;
    wire [23:0] panel_top_color;
    wire map_frame, map_inner;
    wire time_frame, time_inner;
    wire goal_frame, goal_inner;
    wire small_frame, small_inner;
    wire large_frame, large_inner;
    wire [9:0] map_right, map_bottom;
    wire frame_corner, goal_line;
    wire time_low, bar_on, bar_lit;
    wire [9:0] bar_x;
    wire [4:0] bar_index;
    wire [3:0] bar_offset;
    wire [6:0] bar_sec;
    wire panel_top_line, panel_dot;

    //UI color
    assign bg_color = level_two ? 24'h22252A : 24'hE5DEC4;
    assign fill_color = level_two ? 24'h323A3C : 24'hF5EED5;
    assign inner_color = level_two ? 24'h2A3232 : 24'hB4A282;
    assign line_color = level_two ? 24'h6A6E74 : 24'hB4A58A;
    assign text_color = level_two ? 24'hD5D5D5 : 24'h4A4A32;
    assign sub_text_color = level_two ? 24'h9AA5A5 : 24'h726D52;
    assign gold_color = level_two ? 24'hCCD2D5 : 24'h8A552A;
    assign corner_color = level_two ? 24'hACB5BC : 24'h8A7A5A;
    assign warning_color = level_two ? 24'hEE8D72 : 24'hA43E32;
    assign panel_top_color = level_two ? 24'hACB5BC : 24'hFFFAE5;

    //map and panel box
        frame #(.left(10'd17), .right(10'd366), .top(10'd65), .bottom(10'd414)) ground_out (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(small_frame)
    );
    frame #(.left(10'd18), .right(10'd365), .top(10'd66), .bottom(10'd413)) ground_in (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(small_inner)
    );
    frame #(.left(10'd17), .right(10'd414), .top(10'd65), .bottom(10'd462)) dungeon_out (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(large_frame)
    );
    frame #(.left(10'd18), .right(10'd413), .top(10'd66), .bottom(10'd461)) dungeon_in (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(large_inner)
    );


    assign map_frame = level_two ? large_frame : small_frame;
    assign map_inner = level_two ? large_inner : small_inner;
    assign map_right = level_two ? 10'd413 : 10'd365;
    assign map_bottom = level_two ? 10'd461 : 10'd413;

    frame #(.left(10'd429), .right(10'd619), .top(10'd65), .bottom(10'd208)) time_frame_box (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(time_frame)
    );
    frame #(.left(10'd430), .right(10'd618), .top(10'd66), .bottom(10'd207)) time_inner_box (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(time_inner)
    );
    frame #(.left(10'd435), .right(10'd478), .top(10'd271), .bottom(10'd314)) goal_frame_box (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(goal_frame)
    );
    frame #(.left(10'd436), .right(10'd477), .top(10'd272), .bottom(10'd313)) goal_inner_box (
        .pix_x(pix_x),
        .pix_y(pix_y),
        .box_on(goal_inner)
    );

    //corner，divider line
    assign frame_corner =
        ((pix_y == 10'd66 || pix_y == map_bottom) &&
         ((pix_x >= 10'd22 && pix_x <= 10'd31) || (pix_x >= map_right - 10'd13 && pix_x <= map_right - 10'd4))) ||
        ((pix_x == 10'd18 || pix_x == map_right) &&
         ((pix_y >= 10'd70 && pix_y <= 10'd79) || (pix_y >= map_bottom - 10'd13 && pix_y <= map_bottom - 10'd4)));
    assign goal_line = pix_x >= 10'd435 && pix_x < 10'd613 && pix_y == 10'd258;

    assign panel_top_line = (pix_y == 10'd67) && (pix_x >= 10'd435) && (pix_x <= 10'd613);
    assign panel_dot = level_two &&
                       ((pix_x >= 10'd437 && pix_x <= 10'd439) ||
                        (pix_x >= 10'd609 && pix_x <= 10'd611)) &&
                       ((pix_y >= 10'd73 && pix_y <= 10'd75) ||
                        (pix_y >= 10'd198 && pix_y <= 10'd200));

    //time bar
    assign time_low = (time_left <= 6'd10);
    assign timer_color = time_low ? warning_color : gold_color;
    assign bar_x = (pix_x >= 10'd446) ? (pix_x - 10'd446) : 10'd0;
    assign bar_index = level_two ? (bar_x / 10'd8) : (bar_x / 10'd16);
    assign bar_offset = level_two ? (bar_x % 10'd8) : (bar_x % 10'd16);
    assign bar_on = pix_x >= 10'd446 && pix_x < 10'd606 &&
                    pix_y >= 10'd168 && pix_y < 10'd176 &&
                    (bar_offset < (level_two ? 4'd6 : 4'd14));
    assign bar_sec = {2'b0, bar_index} * 7'd3;
    assign bar_lit = (time_left > bar_sec);

    //choose color
    always @(*) begin
        panel_color = bg_color;
        if (map_frame || time_frame)
            panel_color = line_color;
        if (map_inner)
            panel_color = inner_color;
        if (time_inner)
            panel_color = fill_color;
        if (panel_top_line)
            panel_color = panel_top_color;
        if (panel_dot)
            panel_color = corner_color;
        if (frame_corner || goal_frame)
            panel_color = corner_color;
        if (goal_inner)
            panel_color = inner_color;
        if (goal_line)
            panel_color = line_color;
        if (bar_on) begin
            if (bar_lit)
                panel_color = timer_color;
            else
                panel_color = line_color;
        end
    end

endmodule
