`timescale 1ns/1ps


module shift_left #(parameter WIDTH = 8) (
    input  logic [WIDTH-1:0] a,
    input  logic [$clog2(WIDTH)-1:0] shamt, // 3 bits for WIDTH=8
    output logic [WIDTH-1:0] out
);
    always_comb begin
        out = a << shamt;
    end
endmodule


module shift_right #(parameter WIDTH = 8) (
    input  logic signed [WIDTH-1:0] a,
    input  logic [$clog2(WIDTH)-1:0] shamt, // 3 bits for WIDTH=8
    output logic signed [WIDTH-1:0] out
);
    always_comb begin
        out = a >>> shamt; 
    end
endmodule