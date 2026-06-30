`timescale 1ns/1ps

module alu_tb;

    parameter WIDTH = 8;

    
    localparam OP_ADD = 4'b0000;
    localparam OP_SUB = 4'b0001;
    localparam OP_AND = 4'b0010;
    localparam OP_OR  = 4'b0011;
    localparam OP_XOR = 4'b0100;
    localparam OP_SLL = 4'b0101;
    localparam OP_SRA = 4'b0110;
    localparam OP_MUL = 4'b0111;
    localparam OP_DIV = 4'b1000;

   
    logic               clk;
    logic               rst_n;
    logic               start;
    logic [3:0]         op_sel;
    logic signed [WIDTH-1:0] A;
    logic signed [WIDTH-1:0] B;
    
    logic signed [WIDTH-1:0] result;
    logic               Z;
    logic               N;
    logic               V;
    logic               done;


    alu #(WIDTH) uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .op_sel(op_sel),
        .A(A),
        .B(B),
        .result(result),
        .Z(Z),
        .N(N),
        .V(V),
        .done(done)
    );

   
    always #5 clk = ~clk; 

    
    task automatic check_op(
        input logic [3:0]         test_op,
        input string              op_name,
        input logic signed [7:0]  test_a,
        input logic signed [7:0]  test_b,
        input logic signed [7:0]  expected_res,
        input logic               expected_v
    );
        logic expected_z;
        logic expected_n;
        begin
            
            expected_z = (expected_res == 8'd0);
            expected_n = expected_res[7];

            
            @(negedge clk);
            op_sel = test_op;
            A      = test_a;
            B      = test_b;
            start  = 1'b1;
            
            
            @(negedge clk);
            start  = 1'b0;
            
            
            wait(done);
            @(negedge clk);
            
            
            if (result === expected_res && V === expected_v && Z === expected_z && N === expected_n) begin
                $display("PASS | %s | A:%d, B:%d | Res:%d, Z:%b, N:%b, V:%b", 
                         op_name, test_a, test_b, result, Z, N, V);
            end else begin
                $display("FAIL | %s | A:%d, B:%d", op_name, test_a, test_b);
                $display("       Expected: Res:%d, Z:%b, N:%b, V:%b", expected_res, expected_z, expected_n, expected_v);
                $display("       Got     : Res:%d, Z:%b, N:%b, V:%b", result, Z, N, V);
            end
        end
    endtask

   
    initial begin
        
        clk    = 0;
        rst_n  = 0;
        start  = 0;
        op_sel = 0;
        A      = 0;
        B      = 0;

        
        #20 rst_n = 1;
        #10;

        $display("=================================================");
        $display("              STARTING ALU TESTS                 ");
        $display("=================================================");

       
        check_op(OP_ADD, "ADD", 8'd15, 8'd10, 8'd25, 1'b0);
        
        check_op(OP_ADD, "ADD", 8'd127, 8'd1, -8'd128, 1'b1);
       
        check_op(OP_ADD, "ADD", -8'd128, -8'd1, 8'd127, 1'b1);

       
        check_op(OP_SUB, "SUB", 8'd20, 8'd5, 8'd15, 1'b0);
       
        check_op(OP_SUB, "SUB", -8'd128, 8'd1, 8'd127, 1'b1);

        
        check_op(OP_AND, "AND", 8'b11001100, 8'b10101010, 8'b10001000, 1'b0);
        check_op(OP_OR,  "OR ", 8'b11001100, 8'b10101010, 8'b11101110, 1'b0);
        check_op(OP_XOR, "XOR", 8'b11001100, 8'b10101010, 8'b01100110, 1'b0);

        
        check_op(OP_SLL, "SLL", 8'b00001111, 8'd2, 8'b00111100, 1'b0);
        
        
        check_op(OP_SRA, "SRA", 8'b01000000, 8'd2, 8'b00010000, 1'b0);
       
        check_op(OP_SRA, "SRA", 8'b10000000, 8'd2, 8'b11100000, 1'b0);

        
        check_op(OP_MUL, "MUL", 8'd7,  8'd6,  8'd42,  1'b0);
        check_op(OP_MUL, "MUL", -8'd5, 8'd4, -8'd20,  1'b0);
        check_op(OP_MUL, "MUL", -8'd3, -8'd3, 8'd9,   1'b0);
       
        check_op(OP_MUL, "MUL", 8'd15, 8'd0,  8'd0,   1'b0);

       
        check_op(OP_DIV, "DIV", 8'd25, 8'd4,  8'd6,   1'b0);
        check_op(OP_DIV, "DIV", -8'd25, 8'd4, -8'd6,  1'b0);
        check_op(OP_DIV, "DIV", 8'd100, 8'd10, 8'd10, 1'b0);

        $display("=================================================");
        $display("                ALL TESTS DONE                   ");
        $display("=================================================");
        
        #20 $finish;
    end

endmodule