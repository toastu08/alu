
`timescale 1ns/1ps
module and3_gate ( input logic  a,
	      input logic  b,
	      input logic  c,
	      output logic y
	     );
   assign y = (a & b & c);   
endmodule // and_gate

module and2_gate (input logic a,
             input logic b,
             output logic y
             );
   assign y = (a & b);
endmodule // and2_gate

module or2_gate (input logic a,
             input logic b,
             output logic y
             );
   assign y = (a | b);
   
endmodule // or2_gate

module xorn_gate #(parameter WIDTH=8) 
   (input logic [WIDTH-1:0]  a,
    input logic		     b,
    output logic [WIDTH-1:0] y);
   
   assign y = a ^ {WIDTH{b}};
   
endmodule // xorn_gate


    
            
