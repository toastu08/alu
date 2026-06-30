`timescale 1ns/1ps

module booth_tb;

   logic clk;
   logic rst_n;
   logic start;
   logic [7:0] inbus;
   logic [7:0] outbus;
   logic       done;
   
   
   booth dut (
		  .clk(clk),
		  .rst_n(rst_n),
		  .enable(start),
		  .inbus(inbus),
		  .done(done),
		  .outbus(outbus)
		  );
   
   
   initial
     begin
	$dumpfile("booth_tb.vcd");
	$dumpvars;
     end
   
   
   
   always #5 clk = ~clk;

   initial forever begin
      #1;
      $display("time=%0t, c[6]=%b, c[7]=%b", $time, dut.c[6], dut.c[7]);
   end
   
   
   initial begin
      $display("Starting Booth Multiplier Testbench...");
      
      clk = 0;
      rst_n = 0;
      start = 0;
      inbus = 8'd0;
      
      
      #10;
      rst_n = 1;
      $display("Reset pulse...");
      
      
      start = 1;     
      inbus = -8'd3; 
      #10;
      start = 0;
     
      #10;
      

      


      $display("Finished loading M...");


      inbus = 8'd5;  
      $display("Finished loading Q...");
      
      
      wait (done);
      
      
      #40;
      
      

      $display("Test complete.");
      $finish;
   end
endmodule
