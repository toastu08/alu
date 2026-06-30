
`timescale 1ns/1ps

module alu #(parameter WIDTH = 8) (
    input  logic               clk,
    input  logic               rst_n,
    input  logic               start,
    input  logic [3:0]         op_sel,
    input  logic signed [WIDTH-1:0] A,
    input  logic signed [WIDTH-1:0] B,
    
    output logic signed [WIDTH-1:0] result,
    output logic               Z, // Zero flag
    output logic               N, // Negative flag
    output logic               V, // Overflow flag
    output logic               done // Ready/Done flag
);

   
    localparam OP_ADD = 4'b0000;
    localparam OP_SUB = 4'b0001;
    localparam OP_AND = 4'b0010;
    localparam OP_OR  = 4'b0011;
    localparam OP_XOR = 4'b0100;
    localparam OP_SLL = 4'b0101;
    localparam OP_SRA = 4'b0110;
    localparam OP_MUL = 4'b0111;
    localparam OP_DIV = 4'b1000;

    
    logic signed [WIDTH-1:0] add_res, sub_res;
    logic [WIDTH-1:0] and_res, or_res, xor_res, sll_res, sra_res;
    logic signed [WIDTH-1:0] mul_res, div_res, div_rem;
    
    logic mul_done, div_done, div_by_zero;

   
    logic booth_enable, div_start;
    logic [WIDTH-1:0] booth_inbus;

    
    
    adder #(WIDTH) inst_add (
        .cin(1'b0), .a(A), .b(B), .sum(add_res)
    );

    sub #(WIDTH) inst_sub (
        .a(A), .b(B), .diff(sub_res)
    );

    and_op #(WIDTH) inst_and (
        .a(A), .b(B), .out(and_res)
    );

    or_op #(WIDTH) inst_or (
        .a(A), .b(B), .out(or_res)
    );

    xor_op #(WIDTH) inst_xor (
        .a(A), .b(B), .out(xor_res)
    );

    shift_left #(WIDTH) inst_sll (
        .a(A), .shamt(B[$clog2(WIDTH)-1:0]), .out(sll_res)
    );

    shift_right #(WIDTH) inst_sra (
        .a(A), .shamt(B[$clog2(WIDTH)-1:0]), .out(sra_res)
    );

    booth inst_mul (
        .clk(clk), 
        .enable(booth_enable), 
        .rst_n(rst_n), 
        .inbus(booth_inbus), 
        .done(mul_done), 
        .outbus(mul_res)
    );

    srt2 #(WIDTH) inst_div (
        .clk(clk), 
        .rst_n(rst_n), 
        .start(div_start), 
        .dividend(A), 
        .divisor(B), 
        .quotient(div_res), 
        .remainder(div_rem), 
        .done(div_done), 
        .div_by_zero(div_by_zero)
    );

   
    
    typedef enum logic [2:0] {
        IDLE,
        BOOTH_LOAD_M,
        BOOTH_LOAD_Q,
        WAIT_SEQ,
        DONE
    } state_t;

    state_t state, next_state;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= IDLE;
        else        state <= next_state;
    end

    always_comb begin
        next_state   = state;
        booth_enable = 1'b0;
        div_start    = 1'b0;
        booth_inbus  = '0;
        done         = 1'b0;

        case (state)
            IDLE: begin
                if (start) begin
                    if (op_sel == OP_MUL) begin
                        booth_enable = 1'b1;
                        next_state = BOOTH_LOAD_M;
                    end else if (op_sel == OP_DIV) begin
                        div_start = 1'b1;   
                        next_state = WAIT_SEQ;
                    end else begin
                        next_state = DONE;   
                    end
                end
            end

            BOOTH_LOAD_M: begin
               
                booth_inbus = A;
                next_state = BOOTH_LOAD_Q;
            end

            BOOTH_LOAD_Q: begin
                
                booth_inbus = B;
                next_state = WAIT_SEQ;
            end

            WAIT_SEQ: begin
                
                if (mul_done || div_done) begin
                    next_state = DONE;
                end
            end

            DONE: begin
                done = 1'b1;
                if (!start) begin 
                    next_state = IDLE;
                end
            end
            
            default: next_state = IDLE;
        endcase
    end

   
    always_comb begin
        case (op_sel)
            OP_ADD: result = add_res;
            OP_SUB: result = sub_res;
            OP_AND: result = and_res;
            OP_OR:  result = or_res;
            OP_XOR: result = xor_res;
            OP_SLL: result = sll_res;
            OP_SRA: result = sra_res;
            OP_MUL: result = mul_res;
            OP_DIV: result = div_res; 
            default: result = '0;
        endcase
    end

  
    assign Z = (result == '0);
    assign N = result[WIDTH-1]; 
    
    
    always_comb begin
        if (op_sel == OP_ADD)
            V = (A[WIDTH-1] == B[WIDTH-1]) && (result[WIDTH-1] != A[WIDTH-1]);
        else if (op_sel == OP_SUB)
            V = (A[WIDTH-1] != B[WIDTH-1]) && (result[WIDTH-1] != A[WIDTH-1]);
        else
            V = 1'b0; 
    end

endmodule