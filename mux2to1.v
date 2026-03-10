module mux2to1(
    input wire[31:0] in0,
    input wire[31:0] in1,
    input wire deter,
    
    output wire [31:0] out
);

assign out = deter ? in1: in0;
endmodule