`timescale 1ns/1ns

//2 maps
module map (
    input wire level_two,
    input wire [3:0] col,
    input wire [3:0] row,

    output wire wall,
    output wire is_portal,
    output reg [3:0] portal_to_col,
    output reg [3:0] portal_to_row

    );

    localparam left_col = 4'd3;
    localparam left_row = 4'd5;
    localparam right_col = 4'd7;
    localparam right_row = 4'd7;

    reg [15:0] row_data;
    
    wire left_to_right;
    wire right_to_left;

    //ground level have portal
    assign left_to_right = !level_two && (col == left_col) && (row == left_row);
    assign right_to_left = !level_two && (col == right_col) && (row == right_row);

    assign is_portal = left_to_right || right_to_left;


    //jump from(3,5)to(7,7)
    always @(*) begin
        //>
        if (left_to_right) 
        begin
            portal_to_col = right_col;
            portal_to_row = right_row;
        end
        //<
        else if (right_to_left) begin
            portal_to_col = left_col;
            portal_to_row = left_row;
        end


        else begin
            portal_to_col = col;
            portal_to_row = row;
        end

    end

    //draw map
    always @(*) begin
        //ground
        if (!level_two) begin
            case (row)
                
            4'd0:  row_data = 16'b1111111111111111;
            4'd1:  row_data = 16'b1000100000100111;
            4'd2:  row_data = 16'b1010101110101111;
            4'd3:  row_data = 16'b1010001000001111;
            4'd4:  row_data = 16'b1011101011101111;
            4'd5:  row_data = 16'b1000101010000111;
            4'd6:  row_data = 16'b1110101010111111;
            4'd7:  row_data = 16'b1000100010100111;
            4'd8:  row_data = 16'b1011111110101111;
            4'd9:  row_data = 16'b1000000000101111;
            4'd10: row_data = 16'b1011101010101111;
            4'd11: row_data = 16'b1000100010000111;
            4'd12: row_data = 16'b1110001010100111;
            4'd13: row_data = 16'b1111111111111111;
            default: row_data = 16'hFFFF;
            endcase

        end

        //dungeon
        else begin
            case (row)

            4'd0:  row_data = 16'b1111111111111111;
            4'd1:  row_data = 16'b1000000010000011;
            4'd2:  row_data = 16'b1111111010111001;
            4'd3:  row_data = 16'b1000001010100001;
            4'd4:  row_data = 16'b1010111010101001;
            4'd5:  row_data = 16'b1010000000101001;
            4'd6:  row_data = 16'b1011111111101011;
            4'd7:  row_data = 16'b1010000000001011;
            4'd8:  row_data = 16'b1010111011111011;
            4'd9:  row_data = 16'b1010001010001001;
            4'd10: row_data = 16'b1010111010111001;
            4'd11: row_data = 16'b1010100010000001;
            4'd12: row_data = 16'b1011101110111111;
            4'd13: row_data = 16'b1000001000000011;
            4'd14: row_data = 16'b1000111110001001;
            4'd15: row_data = 16'b1111111111111111;
            default: row_data = 16'b1111111111111111;

            endcase
        end
    end

    //maps horizontalcoordinate with col
    assign wall = row_data[4'd15 - col];

endmodule
