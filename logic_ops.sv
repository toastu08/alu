`timescale 1ns/1ps

// AND Module
module and_op #(parameter WIDTH = 8) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    output logic [WIDTH-1:0] out
);
    always_comb begin
        out = a & b;
    end
endmodule

// OR Module
module or_op #(parameter WIDTH = 8) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    output logic [WIDTH-1:0] out
);
    always_comb begin
        out = a | b;
    end
endmodule

// XOR Module
module xor_op #(parameter WIDTH = 8) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    output logic [WIDTH-1:0] out
);
    always_comb begin
        out = a ^ b;
    end
endmodule