`timescale 1ns/1ns

//5x7 text display
module text (
    input wire [9:0] pix_x,
    input wire [9:0] pix_y,
    input wire [2:0] state,
    input wire level_two,
    input wire [5:0] time_left,

    output wire text_on,
    output wire title_on,
    output wire time_on,
    output wire sub_text_on,
    output wire gold_on
);
    localparam START = 3'd0;
    localparam PLAY = 3'd1;
    localparam WIN = 3'd2;
    localparam LOSE = 3'd3;
    localparam FOG_INTRO = 3'd4;
    localparam NONE = 3'd0;
    localparam TITLE = 3'd1;
    localparam SUB = 3'd2;
    localparam HEAD = 3'd3;
    localparam TIMER = 3'd4;
    localparam OBJECT = 3'd5;
    localparam ACTION = 3'd6;
    localparam TARGET = 3'd7;

    wire play_on, title_area, sub_area, head_area;
    wire timer_area, object_area, action_area, target_area;
    wire start_on, start_title_area, message_title_area;
    wire [9:0] title_left, title_right, timer_x;
    wire [9:0] sub_left, sub_top;
    wire [5:0] seconds;

    reg [3:0] tens;
    reg [3:0] ones;
    reg [2:0] line_sel;
    reg [7:0] rel_x;
    reg [3:0] rel_y;
    wire [4:0] char_idx;
    wire [2:0] col_idx, row_idx;
    reg [7:0] ch;
    reg [34:0] font;
    reg [4:0] row_bits;
    reg dot;

    // text area
    assign start_on = (state == START);
    assign play_on = (state == PLAY);
    // start page MAZE 12x12 per dot
    assign start_title_area = start_on && pix_x >= 10'd182 && pix_x < 10'd458 && pix_y >= 10'd87 && pix_y < 10'd171;
    assign title_left = (state == FOG_INTRO) ? 10'd80 : 10'd224;
    assign title_right = (state == FOG_INTRO) ? 10'd560 : 10'd416;
    assign message_title_area = !start_on && !play_on && pix_x >= title_left && pix_x < title_right && pix_y >= 10'd140 && pix_y < 10'd168;
    assign title_area = start_title_area || message_title_area;
    assign sub_left = start_on ? 10'd243 : 10'd242;
    assign sub_top = start_on ? 10'd345 : 10'd220;
    assign sub_area = !play_on && pix_x >= sub_left && pix_x < sub_left + 10'd156 && pix_y >= sub_top && pix_y < sub_top + 10'd14;
    assign head_area = play_on && pix_x >= 10'd24 && pix_x < 10'd150 && pix_y >= 10'd24 && pix_y < 10'd45;
    assign timer_area = play_on && pix_x >= 10'd445 && pix_x < 10'd575 && pix_y >= 10'd105 && pix_y < 10'd140;
    assign object_area = play_on && pix_x >= 10'd435 && pix_x < 10'd507 && pix_y >= 10'd234 && pix_y < 10'd248;
    assign action_area = play_on && pix_x >= 10'd491 && pix_x < 10'd539 && pix_y >= 10'd276 && pix_y < 10'd290;
    assign target_area = play_on && pix_x >= 10'd491 && pix_x < 10'd563 && pix_y >= 10'd298 && pix_y < 10'd312;

    always @(*) begin
        if (title_area)
            line_sel = TITLE;
        else if (sub_area)
            line_sel = SUB;
        else if (head_area)
            line_sel = HEAD;
        else if (timer_area)
            line_sel = TIMER;
        else if (object_area)
            line_sel = OBJECT;
        else if (action_area)
            line_sel = ACTION;
        else if (target_area)
            line_sel = TARGET;
        else
            line_sel = NONE;
    end

    //timer digit:60s show 01:00
    assign seconds = (time_left >= 6'd60) ? (time_left - 6'd60) : time_left;
    assign timer_x = timer_area ? (pix_x - 10'd445) : 10'd0;

    always @(*) begin
        if (seconds >= 6'd50)
            tens = 4'd5;
        else if (seconds >= 6'd40)
            tens = 4'd4;
        else if (seconds >= 6'd30)
            tens = 4'd3;
        else if (seconds >= 6'd20)
            tens = 4'd2;
        else if (seconds >= 6'd10)
            tens = 4'd1;
        else
            tens = 4'd0;
    end

    always @(*) begin
        if (seconds >= 6'd50)
            ones = seconds - 6'd50;
        else if (seconds >= 6'd40)
            ones = seconds - 6'd40;
        else if (seconds >= 6'd30)
            ones = seconds - 6'd30;
        else if (seconds >= 6'd20)
            ones = seconds - 6'd20;
        else if (seconds >= 6'd10)
            ones = seconds - 6'd10;
        else
            ones = seconds[3:0];
    end

    //x，size
    always @(*) begin
        case (line_sel)
        TITLE: begin
            if (start_title_area)
                rel_x = (pix_x - 10'd182) / 10'd12;
            else
                rel_x = (pix_x - title_left) >> 2;
        end
        SUB: rel_x = (pix_x - sub_left) >> 1;
        HEAD: rel_x = (pix_x - 10'd24) / 10'd3;
        TIMER: begin
            if (timer_x < 10'd60)
                rel_x = timer_x / 10'd5;
            else if (timer_x < 10'd70)
                rel_x = (timer_x - 10'd60) / 10'd5 + 8'd12;
            else
                rel_x = (timer_x - 10'd70) / 10'd5 + 8'd18;
        end
        OBJECT: rel_x = (pix_x - 10'd435) >> 1;
        ACTION, TARGET: rel_x = (pix_x - 10'd491) >> 1;
        default: rel_x = 8'd0;
        endcase
    end

    //y，size
    always @(*) begin
        case (line_sel)
        TITLE: begin
            if (start_title_area)
                rel_y = (pix_y - 10'd87) / 10'd12;
            else
                rel_y = (pix_y - 10'd140) >> 2;
        end
        SUB: rel_y = (pix_y - sub_top) >> 1;
        HEAD: rel_y = (pix_y - 10'd24) / 10'd3;
        TIMER: rel_y = (pix_y - 10'd105) / 10'd5;
        OBJECT: rel_y = (pix_y - 10'd234) >> 1;
        ACTION: rel_y = (pix_y - 10'd276) >> 1;
        TARGET: rel_y = (pix_y - 10'd298) >> 1;
        default: rel_y = 4'd0;
        endcase
    end

    assign char_idx = rel_x / 8'd6;
    assign col_idx = rel_x % 8'd6;
    assign row_idx = rel_y[2:0];


    //choose char
    always @(*) begin
        ch = " ";
        case (line_sel)
        TITLE: begin
            if (state == FOG_INTRO) begin
            case (char_idx)
            5'd0:  ch = "A";
            5'd2:  ch = "D";
            5'd3:  ch = "E";
            5'd4:  ch = "N";
            5'd5:  ch = "S";
            5'd6:  ch = "E";
            5'd8:  ch = "F";
            5'd9:  ch = "O";
            5'd10: ch = "G";
            5'd12: ch = "D";
            5'd13: ch = "E";
            5'd14: ch = "S";
            5'd15: ch = "C";
            5'd16: ch = "E";
            5'd17: ch = "N";
            5'd18: ch = "D";
            5'd19: ch = "S";
            default: ch = " ";
            endcase
        end
            else if (state == WIN) begin
                case (char_idx)
                5'd0: ch = "Y";
                5'd1: ch = "O";
                5'd2: ch = "U";
                5'd4: ch = "W";
                5'd5: ch = "I";
                5'd6: ch = "N";
                default: ch = " ";
                endcase
            end
            else if (state == LOSE) begin
                case (char_idx)
                5'd0: ch = "Y";
                5'd1: ch = "O";
                5'd2: ch = "U";
                5'd4: ch = "L";
                5'd5: ch = "O";
                5'd6: ch = "S";
                5'd7: ch = "E";
                default: ch = " ";
                endcase
            end
            else begin
                case (char_idx)
                5'd0: ch = "M";
                5'd1: ch = "A";
                5'd2: ch = "Z";
                5'd3: ch = "E";
                default: ch = " ";
                endcase
            end
        end

        SUB: begin
            case (char_idx)
            5'd0:  ch = "P";
            5'd1:  ch = "R";
            5'd2:  ch = "E";
            5'd3:  ch = "S";
            5'd4:  ch = "S";
            5'd6:  ch = "A";
            5'd7:  ch = "N";
            5'd8:  ch = "Y";
            5'd10: ch = "K";
            5'd11: ch = "E";
            5'd12: ch = "Y";
            default: ch = " ";
            endcase
        end

        HEAD: begin
            if (level_two) begin
                case (char_idx)
                5'd0: ch = "D";
                5'd1: ch = "U";
                5'd2: ch = "N";
                5'd3: ch = "G";
                5'd4: ch = "E";
                5'd5: ch = "O";
                5'd6: ch = "N";
                default: ch = " ";
                endcase
            end
            else begin
                case (char_idx)
                5'd0: ch = "G";
                5'd1: ch = "R";
                5'd2: ch = "O";
                5'd3: ch = "U";
                5'd4: ch = "N";
                5'd5: ch = "D";
                default: ch = " ";
                endcase
            end
        end

        TIMER: begin
            case (char_idx)
            5'd0: ch = "0";
            5'd1: ch = (time_left >= 6'd60) ? "1" : "0";
            5'd2: ch = ":";
            5'd3: begin
                case (tens)
                4'd0: ch = "0";
                4'd1: ch = "1";
                4'd2: ch = "2";
                4'd3: ch = "3";
                4'd4: ch = "4";
                4'd5: ch = "5";
                default: ch = "0";
                endcase
            end
            5'd4: begin
                case (ones)
                4'd0: ch = "0";
                4'd1: ch = "1";
                4'd2: ch = "2";
                4'd3: ch = "3";
                4'd4: ch = "4";
                4'd5: ch = "5";
                4'd6: ch = "6";
                4'd7: ch = "7";
                4'd8: ch = "8";
                4'd9: ch = "9";
                default: ch = "0";
                endcase
            end
            default: ch = " ";
            endcase
        end

        OBJECT: begin
            case (char_idx)
            5'd0: ch = "O";
            5'd1: ch = "B";
            5'd2: ch = "J";
            5'd3: ch = "E";
            5'd4: ch = "C";
            5'd5: ch = "T";
            default: ch = " ";
            endcase
        end

        ACTION: begin
            case (char_idx)
            5'd0: ch = level_two ? "T" : "F";
            5'd1: ch = level_two ? "A" : "I";
            5'd2: ch = level_two ? "K" : "N";
            5'd3: ch = level_two ? "E" : "D";
            default: ch = " ";
            endcase
        end

        TARGET: begin
            case (char_idx)
            5'd0: ch = level_two ? "C" : "S";
            5'd1: ch = level_two ? "R" : "T";
            5'd2: ch = level_two ? "O" : "A";
            5'd3: ch = level_two ? "W" : "I";
            5'd4: ch = level_two ? "N" : "R";
            5'd5: ch = level_two ? " " : "S";
            default: ch = " ";
            endcase
        end

        default: ch = " ";
        endcase
    end

    //5x7 font look-up table
    always @(*) begin
        case (ch)
        "A": font = 35'b01110100011000111111100011000110001;
        "B": font = 35'b11110100011000111110100011000111110;
        "C": font = 35'b01111100001000010000100001000001111;
        "D": font = 35'b11110100011000110001100011000111110;
        "E": font = 35'b11111100001000011110100001000011111;
        "F": font = 35'b11111100001000011110100001000010000;
        "G": font = 35'b01110100011000010111100011000101110;
        "I": font = 35'b11111001000010000100001000010011111;
        "J": font = 35'b00111000100001000010000101001001100;
        "K": font = 35'b10001100101010011000101001001010001;
        "L": font = 35'b10000100001000010000100001000011111;
        "M": font = 35'b10001110111010110101100011000110001;
        "N": font = 35'b10001110011100110101100111001110001;
        "O": font = 35'b01110100011000110001100011000101110;
        "P": font = 35'b11110100011000111110100001000010000;
        "R": font = 35'b11110100011000111110101001001010001;
        "S": font = 35'b01111100001000001110000010000111110;
        "T": font = 35'b11111001000010000100001000010000100;
        "U": font = 35'b10001100011000110001100011000101110;
        "W": font = 35'b10001100011000110101101011101110001;
        "Y": font = 35'b10001100010101000100001000010000100;
        "Z": font = 35'b11111000010001000100010001000011111;
        "0": font = 35'b01110100011001110101110011000101110;
        "1": font = 35'b00100011000010000100001000010001110;
        "2": font = 35'b01110100010000100010001000100011111;
        "3": font = 35'b11110000010000101110000010000111110;
        "4": font = 35'b00010001100101010010111110001000010;
        "5": font = 35'b11111100001000011110000010000111110;
        "6": font = 35'b01110100001000011110100011000101110;
        "7": font = 35'b11111000010001000100010000100001000;
        "8": font = 35'b01110100011000101110100011000101110;
        "9": font = 35'b01110100011000101111000010000101110;
        ":": font = 35'b00000100001000000000100001000000000;
        default: font = 35'd0;
        endcase
    end

    //row pixel
    always @(*) begin
        case (row_idx)
        3'd0: row_bits = font[34:30];
        3'd1: row_bits = font[29:25];
        3'd2: row_bits = font[24:20];
        3'd3: row_bits = font[19:15];
        3'd4: row_bits = font[14:10];
        3'd5: row_bits = font[9:5];
        3'd6: row_bits = font[4:0];
        default: row_bits = 5'd0;
        endcase
    end

    //col pixel
    always @(*) begin
        case (col_idx)
        3'd0: dot = row_bits[4];
        3'd1: dot = row_bits[3];
        3'd2: dot = row_bits[2];
        3'd3: dot = row_bits[1];
        3'd4: dot = row_bits[0];
        default: dot = 1'b0;
        endcase
    end


    assign text_on = (line_sel != NONE) && dot;
    assign title_on = (line_sel == TITLE);
    assign time_on = (line_sel == TIMER);
    assign sub_text_on = (line_sel == OBJECT);
    assign gold_on = (line_sel == TARGET);
endmodule
