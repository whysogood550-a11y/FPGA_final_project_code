`timescale 1ns/1ns

//fire: 3 phases，2s off，1s on
module fire (
    input wire clk,
    input wire rst_n,
    input wire active,
    input wire sec_tick,

    output wire fire_on,
    output wire fire_nexton
);
    reg [1:0] phase;
    reg [1:0] phase_next;
    
    wire count_enable;
    wire cycle_end;


    //phase2，fire on
    assign count_enable = active && sec_tick;
    assign cycle_end = (phase == 2'd2);
    assign fire_on = active && (phase == 2'd2);
    assign fire_nexton = active && (phase_next == 2'd2);


    //what will happen clk come
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            phase <= 2'd0;
        else
            phase <= phase_next;
    end
    // get next phase
    always @(*) begin
        if (!active)
            phase_next = 2'd0;
        else if (active && count_enable && cycle_end)
            phase_next = 2'd0;
        else if (count_enable)
            phase_next = phase + 1'b1;
        else
            phase_next = phase;
    end


endmodule
