`timescale 1ns/1ns

module fog (
    input wire [3:0] col,
    input wire [3:0] row,
    input wire [3:0] player_col,
    input wire [3:0] player_row,
    output wire cell_visible
);
    wire [3:0] left_col, right_col, up_row, down_row;
    wire left_wall, right_wall, up_wall, down_wall;
    wire one_col, one_row;
    wire at_player, first_step;
    wire from_left, from_right, from_up, from_down;

    //4cells next to the thief
    assign left_col  = player_col - 4'd1;
    assign right_col = player_col + 4'd1;
    assign up_row    = player_row - 4'd1;
    assign down_row  = player_row + 4'd1;

    //0 and 15 not count as neighbours
    assign one_col = (col < player_col && col == left_col) ||
                     (col > player_col && col == right_col);
    assign one_row = (row < player_row && row == up_row) ||
                     (row > player_row && row == down_row);

    //first cell is visible
    assign at_player = (col == player_col && row == player_row);
    assign first_step = (row == player_row && one_col) ||
                        (col == player_col && one_row);

    map left_tile (
        .level_two(1'b1), .col(left_col), .row(player_row),
        .wall(left_wall), .is_portal(), .portal_to_col(), .portal_to_row()
    );
    map right_tile (
        .level_two(1'b1), .col(right_col), .row(player_row),
        .wall(right_wall), .is_portal(), .portal_to_col(), .portal_to_row()
    );
    map up_tile (
        .level_two(1'b1), .col(player_col), .row(up_row),
        .wall(up_wall), .is_portal(), .portal_to_col(), .portal_to_row()
    );
    map down_tile (
        .level_two(1'b1), .col(player_col), .row(down_row),
        .wall(down_wall), .is_portal(), .portal_to_col(), .portal_to_row()
    );

    //for each open cell, look one more step
    assign from_left = !left_wall && col < player_col &&
                       ((row == player_row && col == left_col - 4'd1) ||
                        (col == left_col && one_row));

    assign from_right = !right_wall && col > player_col &&
                        ((row == player_row && col == right_col + 4'd1) ||
                         (col == right_col && one_row));

    assign from_up = !up_wall && row < player_row &&
                     ((col == player_col && row == up_row - 4'd1) ||
                      (row == up_row && one_col));

    assign from_down = !down_wall && row > player_row &&
                       ((col == player_col && row == down_row + 4'd1) ||
                        (row == down_row && one_col));

    assign cell_visible = at_player || first_step ||
                          from_left || from_right || from_up || from_down;
endmodule
