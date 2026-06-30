`timescale 1ns/1ps

module sub #(parameter WIDTH = 8) (
    input  logic signed [WIDTH-1:0] a,
    input  logic signed [WIDTH-1:0] b,
    output logic signed [WIDTH-1:0] diff
);

    always_comb begin
        diff = a - b;
    end

endmodule