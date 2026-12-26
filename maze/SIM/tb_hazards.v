`timescale 1ns/1ns

module tb_hazards;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg active = 1'b0;
    reg half_sec_tick = 1'b0;
    reg sec_tick = 1'b0;
    wire [3:0] knight_col;
    wire [3:0] knight_row;
    wire [3:0] row_next;
    wire fire_on;
    wire fire_nexton;

    integer i;

    always #20 clk = ~clk;

    knight knight_dut (
        .clk(clk),
        .rst_n(rst_n),
        .active(active),
        .half_sec_tick(half_sec_tick),
        .knight_col(knight_col),
        .knight_row(knight_row),
        .row_next(row_next)
    );

    fire fire_dut (
        .clk(clk),
        .rst_n(rst_n),
        .active(active),
        .sec_tick(sec_tick),
        .fire_on(fire_on),
        .fire_nexton(fire_nexton)
    );

    initial begin
        $dumpfile("tb_hazards.vcd");
        $dumpvars(0, tb_hazards);

        #100 rst_n = 1'b1;
        #80 active = 1'b1;

        // 24 half-second tick: check knight 1->11->1 and fire 3s loop
        for (i = 0; i < 24; i = i + 1) begin
            #120;
            half_sec_tick = 1'b1;
            if (i[0] == 1'b1)
                sec_tick = 1'b1;
            #40;
            half_sec_tick = 1'b0;
            sec_tick = 1'b0;
        end

        #100 active = 1'b0;
        #200 $finish;
    end

endmodule
