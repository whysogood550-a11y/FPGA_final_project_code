`timescale 1ns/1ns

// check if pixel in box
module frame #(
    parameter [9:0] left = 0,
    parameter [9:0] right = 0,
    parameter [9:0] top = 0,
    parameter [9:0] bottom = 0
) (
    input wire [9:0] pix_x,
    input wire [9:0] pix_y,
    output wire box_on
);
    assign box_on = (pix_x >= left) && (pix_x <= right) &&
                    (pix_y >= top)  && (pix_y <= bottom);
endmodule
