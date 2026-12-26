`timescale 1ns/1ns

module tb_key;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg key_n = 1'b1;
    wire press;

    // 25MHz clk
    always #20 clk = ~clk;

    key #(
        .max(20'd5)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .key_n(key_n),
        .press(press)
    );

    initial begin
        $dumpfile("tb_key.vcd");
        $dumpvars(0, tb_key);

        #100 rst_n = 1'b1;

        // press shake (Lab 5)
        #40 key_n = 1'b0;
        #40 key_n = 1'b1;
        #40 key_n = 1'b0;
        #40 key_n = 1'b1;

        // hold press > 5 cycle
        #100 key_n = 1'b0;
        #400;

        // release shake
        #40 key_n = 1'b1;
        #40 key_n = 1'b0;
        #40 key_n = 1'b1;
        #400;

        // press again
        #40 key_n = 1'b0;
        #400 key_n = 1'b1;
        #300 $finish;
    end

endmodule
