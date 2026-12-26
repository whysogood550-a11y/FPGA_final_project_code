`timescale 1ns/1ns

module tb_vga;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg [15:0] pix_data;
    wire hsync;
    wire vsync;
    wire [15:0] rgb;
    wire rgb_valid;
    wire pix_data_req;
    wire [9:0] pix_x;
    wire [9:0] pix_y;

    // 25MHz clk
    always #20 clk = ~clk;

    vga dut (
        .clk(clk),
        .rst_n(rst_n),
        .pix_data(pix_data),
        .hsync(hsync),
        .vsync(vsync),
        .rgb(rgb),
        .rgb_valid(rgb_valid),
        .pix_data_req(pix_data_req),
        .pix_x(pix_x),
        .pix_y(pix_y)
    );

    // test pixel data
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pix_data <= 16'd0;
        else if (pix_data_req)
            pix_data <= {pix_y[7:0], pix_x[7:0]};
        else
            pix_data <= 16'd0;
    end

    initial begin
        $dumpfile("tb_vga.vcd");
        $dumpvars(0, tb_vga);

        #120 rst_n = 1'b1;

        // one frame, 800x525
        #16_800_000 $finish;
    end

endmodule
