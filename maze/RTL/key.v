`timescale 1ns/1ns

module key (
    input  wire clk,
    input  wire rst_n,
    input  wire key_n,

    output wire press
);
    parameter max = 20'd50_000;
    
    reg [19:0] cnt_down;
    reg [19:0] cnt_up;
    reg        key_now;
    reg        key_last;

    //press counter
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
        cnt_down <= 20'b0;
        else if (key_n)
        cnt_down <= 20'b0;
        else if (cnt_down == max && !key_n)
        cnt_down <= cnt_down;
        else
            cnt_down <= cnt_down + 1'b1;
    end
    //release counter
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
        cnt_up <= 20'b0;
        else if (!key_n)
        cnt_up <= 20'b0;
        else if (cnt_up == max && key_n)
        cnt_up <= cnt_up;
        else
        cnt_up <= cnt_up + 1'b1;
    end
    //2counters

    //last
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
        key_last <= 1'b1;
        else
        key_last <= key_now;
    end

    //now
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
        key_now <= 1'b1;
        else if (cnt_down >= max - 1'd1)
        key_now <= 1'b0;
        else if (cnt_up >= max - 1'd1)
        key_now <= 1'b1;
        else
        key_now <= key_now;
    end

    //make sure the press pressed stable
    assign press = (key_last == 1'b1 && key_now == 1'b0);

endmodule
