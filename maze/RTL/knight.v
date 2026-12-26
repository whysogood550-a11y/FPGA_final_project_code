`timescale 1ns/1ns

module knight (
    input wire clk,
    input wire rst_n,
    input wire active,
    input wire half_sec_tick,

    output wire [3:0] knight_col,
    output reg [3:0] knight_row,
    output reg [3:0] row_next

);

    reg going_down;
    
    wire step_enable;
    wire turn_up;
    wire turn_down;


    assign knight_col = 4'd13;
    assign step_enable = active && half_sec_tick;
    //turn
    assign turn_up = step_enable && (knight_row == 4'd11);
    assign turn_down = step_enable && (knight_row == 4'd1);

    //next row
    always @(*) begin
        if (!active)
        row_next = 4'd1;
        else if (turn_up)
        row_next = knight_row - 1'b1;
        else if (turn_down)
        row_next = knight_row + 1'b1;
        else if (step_enable && going_down)
        row_next = knight_row + 1'b1;
        else if (step_enable)
        row_next = knight_row - 1'b1;
        else
        row_next = knight_row;

    end
    //go：1down，0up
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
        going_down <= 1'b1;
        else if (!active)
        going_down <= 1'b1;
        else if (turn_up)
        going_down <= 1'b0;
        else if (turn_down)
        going_down <= 1'b1;
        else
        going_down <= going_down;

    end


    //clk come，updtae knight
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            knight_row <= 4'd1;
        else
            knight_row <= row_next;
            end
endmodule
