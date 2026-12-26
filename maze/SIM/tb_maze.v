`timescale 1ns/1ns

module tb_maze;

    reg sys_clk = 1'b0;
    reg sys_rst_n = 1'b1;
    reg B2 = 1'b1;
    reg B3 = 1'b1;
    reg B4 = 1'b1;
    reg B5 = 1'b1;
    wire hsync;
    wire vsync;
    wire [15:0] rgb;
    wire led1;
    wire led2;
    wire led3;
    wire led4;
    wire led5;

    integer i;

    // 50MHz clk
    always #10 sys_clk = ~sys_clk;

    maze dut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .B2(B2),
        .B3(B3),
        .B4(B4),
        .B5(B5),
        .hsync(hsync),
        .vsync(vsync),
        .rgb(rgb),
        .led1(led1),
        .led2(led2),
        .led3(led3),
        .led4(led4),
        .led5(led5)
    );

    defparam dut.key_up_inst.max = 20'd4;
    defparam dut.key_down_inst.max = 20'd4;
    defparam dut.key_left_inst.max = 20'd4;
    defparam dut.key_right_inst.max = 20'd4;
    defparam dut.game_inst.clk_freq = 1000;
    defparam dut.game_inst.time_ground = 6'd3;
    defparam dut.game_inst.time_dungeon = 6'd3;

    initial begin
        $dumpfile("tb_maze.vcd");
        $dumpvars(0, tb_maze);

        // reset pulse
        #20 sys_rst_n = 1'b0;
        #80 sys_rst_n = 1'b1;
        #200;

        // press B2 start
        B2 = 1'b0; #400; B2 = 1'b1; #400;

        // down 4 step (1,1)->(1,5)
        for (i = 0; i < 4; i = i + 1) begin
            B3 = 1'b0; #400; B3 = 1'b1; #400;
        end

        // right 2 step into portal (3,5)->(7,7)
        B5 = 1'b0; #400; B5 = 1'b1; #400;
        B5 = 1'b0; #400; B5 = 1'b1; #400;

        // go to level 1 exit (12,12)
        for (i = 0; i < 4; i = i + 1) begin
            B2 = 1'b0; #400; B2 = 1'b1; #400;
        end
        for (i = 0; i < 4; i = i + 1) begin
            B5 = 1'b0; #400; B5 = 1'b1; #400;
        end
        B3 = 1'b0; #400; B3 = 1'b1; #400;
        B3 = 1'b0; #400; B3 = 1'b1; #400;
        B4 = 1'b0; #400; B4 = 1'b1; #400;
        B4 = 1'b0; #400; B4 = 1'b1; #400;
        for (i = 0; i < 6; i = i + 1) begin
            B3 = 1'b0; #400; B3 = 1'b1; #400;
        end
        for (i = 0; i < 3; i = i + 1) begin
            B5 = 1'b0; #400; B5 = 1'b1; #400;
        end
        B3 = 1'b0; #400; B3 = 1'b1; #1000;

        // press B3 go level 2
        B3 = 1'b0; #400; B3 = 1'b1; #400;

        // wait time out -> LOSE
        #150_000;

        // press B2 retry level 2
        B2 = 1'b0; #400; B2 = 1'b1; #1000;
        $finish;
    end

endmodule
