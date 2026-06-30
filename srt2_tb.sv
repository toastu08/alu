`timescale 1ns/1ps

module srt2_tb;

    parameter WIDTH = 8;

    logic clk;
    logic rst_n;
    logic start;
    logic signed [WIDTH-1:0] dividend;
    logic signed [WIDTH-1:0] divisor;
    
    logic signed [WIDTH-1:0] quotient;
    logic signed [WIDTH-1:0] remainder;
    logic done;
    logic div_by_zero;

    
    srt2 #(WIDTH) uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .remainder(remainder),
        .done(done),
        .div_by_zero(div_by_zero)
    );

    always #5 clk = ~clk;

    task check_div(input logic signed [WIDTH-1:0] test_dividend, input logic signed [WIDTH-1:0] test_divisor);
        
        logic signed [WIDTH-1:0] expected_q;
        logic signed [WIDTH-1:0] expected_r;
        
        begin
            @(negedge clk);
            dividend = test_dividend;
            divisor  = test_divisor;
            start    = 1'b1;
            
            @(negedge clk);
            start    = 1'b0; 
            
            wait(done);
            @(negedge clk);
            
            if (test_divisor == 0) begin
                if (div_by_zero) $display("PASS: Divide by zero detected.");
                else $display("FAIL: Divide by zero NOT detected.");
            end else begin
                
                expected_q = test_dividend / test_divisor;
                expected_r = test_dividend % test_divisor;
                
                if (quotient === expected_q && remainder === expected_r)
                    $display("PASS: %0d / %0d = %0d R %0d", test_dividend, test_divisor, quotient, remainder);
                else
                    $display("FAIL: %0d / %0d. Got Q:%0d R:%0d, Expected Q:%0d R:%0d", 
                        test_dividend, test_divisor, quotient, remainder, expected_q, expected_r);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;
        dividend = 0;
        divisor = 0;

        #20 rst_n = 1;
        #10;

        $display("--- Starting SRT-2 Division Tests ---");

        
        check_div(8'd25, 8'd4);    
        check_div(8'd100, 8'd10); 
        
        
        check_div(-8'd25, 8'd4);   
        check_div(8'd25, -8'd4);  
        check_div(-8'd25, -8'd4);  
        
       
        check_div(8'd7, 8'd10);    
        check_div(8'd127, 8'd1);   
        check_div(-8'd127, 8'd1);  
        
       
        check_div(8'd15, 8'd0);

        $display("--- Tests Complete ---");
        #20 $finish;
    end

endmodule