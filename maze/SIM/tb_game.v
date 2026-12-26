`timescale 1ns/1ns

module tb_game;

    // iverilog -Ptb_game.TEST=1 for knight swap, =2 for fire
    parameter TEST = 0;  // 0: timeout and retry

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg [3:0] press = 4'b0000;
    wire [2:0] state;
    wire level_two;
    wire reveal_map;
    wire [3:0] knight_col;
    wire [3:0] knight_row;
    wire fire_on;
    wire [3:0] player_col;
    wire [3:0] player_row;
    wire [5:0] time_left;

    integer i;

    always #20 clk = ~clk;

    game #(
        .clk_freq(TEST == 0 ? 1000 : 6700000),
        .time_ground(TEST == 0 ? 6'd3 : 6'd30),
        .time_dungeon(TEST == 0 ? 6'd6 : 6'd60)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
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

    task walk;
        input [3:0] direction;
        begin
            @(negedge clk) press = direction;
            @(negedge clk) press = 4'b0000;
        end
    endtask

    // stop if the expected tick or fire never arrives
    initial begin
        if (TEST != 0) begin
            #(40 * 64'd12 * dut.clk_freq);
            $fatal(1, "Collision test timed out");
        end
    end

    initial begin
        if (TEST == 0) begin
            $dumpfile("tb_game.vcd");
            $dumpvars(0, tb_game);
        end
        else if (TEST != 1 && TEST != 2)
            $fatal(1, "Use TEST=0, 1 or 2");

        // press on negedge
        #120 rst_n = 1'b1;
        #200;

        // press key start level 1
        #40 press = 4'b0001; #40 press = 4'b0000; #80;

        // go down 4 step (1,1)->(1,5)
        for (i = 0; i < 4; i = i + 1) begin
            #40 press = 4'b0010; #40 press = 4'b0000; #80;
        end

        // go right 2 step to portal (3,5)->(7,7)
        #40 press = 4'b1000; #40 press = 4'b0000; #80;
        #40 press = 4'b1000; #40 press = 4'b0000; #80;

        // walk to exit (12,12) -> FOG_INTRO
        for (i = 0; i < 4; i = i + 1) begin
            #40 press = 4'b0001; #40 press = 4'b0000; #80;
        end
        for (i = 0; i < 4; i = i + 1) begin
            #40 press = 4'b1000; #40 press = 4'b0000; #80;
        end
        #40 press = 4'b0010; #40 press = 4'b0000; #80;
        #40 press = 4'b0010; #40 press = 4'b0000; #80;
        #40 press = 4'b0100; #40 press = 4'b0000; #80;
        #40 press = 4'b0100; #40 press = 4'b0000; #80;
        for (i = 0; i < 6; i = i + 1) begin
            #40 press = 4'b0010; #40 press = 4'b0000; #80;
        end
        for (i = 0; i < 3; i = i + 1) begin
            #40 press = 4'b1000; #40 press = 4'b0000; #80;
        end
        #40 press = 4'b0010; #40 press = 4'b0000; #200;

        // press key go level 2
        #40 press = 4'b1000; #40 press = 4'b0000; #200;

        if (TEST == 0) begin
            // wait in level 2 check knight, fire, 5s map and time out
            #260_000;

            // retry level 2 after LOSE
            #40 press = 4'b0001; #40 press = 4'b0000; #400;
            $finish;
        end

        // dungeon entrance to (7,4)
        if (state !== dut.PLAY || level_two !== 1'b1)
            $fatal(1, "Did not enter level 2");
        repeat (6) walk(4'b1000);
        repeat (3) walk(4'b0010);
        if (player_col !== 7 || player_row !== 4)
            $fatal(1, "Missed (7,4)");

        if (TEST == 1) begin
            // cross before the fire starts, wait at (12,1)
            walk(4'b0010);
            repeat (2) walk(4'b1000);
            repeat (4) walk(4'b0001);
            repeat (3) walk(4'b1000);
            wait (time_left == 56);
            walk(4'b1000);

            // save the last ms before the knight returns to row 1
            wait (time_left == 51 && dut.sec_cnt == 999);
            $dumpfile("tb_game_swap.vcd");
            $dumpvars(0, tb_game);
            @(negedge clk);
            @(posedge dut.sec_full);
        end
        else begin
            // wait at (7,4) until the fire is on
            wait (time_left == 59 && dut.sec_cnt == 999);
            $dumpfile("tb_game_fire.vcd");
            $dumpvars(0, tb_game);
            @(posedge fire_on);
            repeat (2) @(posedge clk);
        end

        // one down pulse, check the hit before the next rising edge
        press <= 4'b0010;
        @(negedge clk);
        if (state !== dut.PLAY || dut.time_up !== 0 || dut.can_move !== 1)
            $fatal(1, "Expected a valid move before timeout");
        if (TEST == 1) begin
            if (player_col !== 13 || player_row !== 1 || dut.move_row !== 2 ||
                knight_col !== 13 || knight_row !== 2 || dut.knight_row_next !== 1 ||
                dut.hit_knight !== 1 || dut.hit_fire !== 0)
                $fatal(1, "Knight swap failed");
        end
        else if (player_col !== 7 || player_row !== 4 || dut.move_row !== 5 ||
                 fire_on !== 1 || dut.hit_fire !== 1 || dut.hit_knight !== 0)
            $fatal(1, "Fire collision failed");

        $display("TEST=%0d at %0t ns: hit_knight=%b hit_fire=%b time_up=%b",
                 TEST, $time, dut.hit_knight, dut.hit_fire, dut.time_up);
        @(posedge clk) press <= 4'b0000;
        #1;
        if (state !== dut.LOSE || time_left === 0)
            $fatal(1, "Expected LOSE on the collision edge");
        if (TEST == 1 && (player_row !== 2 || knight_row !== 1 || time_left !== 50))
            $fatal(1, "Rows did not swap");
        if (TEST == 2 && (player_row !== 5 || fire_on !== 0 || time_left !== 58))
            $fatal(1, "Wrong fire result");
        $display("PASS at %0t ns: state=%0d player=(%0d,%0d) knight=(%0d,%0d) time_left=%0d",
                 $time-1, state, player_col, player_row, knight_col, knight_row, time_left);
        #160;
        $finish;
    end

endmodule
