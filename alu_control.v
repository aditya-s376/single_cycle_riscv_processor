module alu_control(
    input wire[1:0] ALUOp, //from CU
    input wire [2:0] func3, //instr[14:12]
    input wire[6:0] func7_5, //instr[30]
    input wire op5, // diffrentiates bw I type and R type

    output wire [3:0] ALUControl //command for alu.v
);

always@(*) begin
    case(ALUOp)
    2'b00 : ALUControl = 4'b0000; //load store type

    2'b01 : ALUControl = 4b'0001; // branches

    2'b10: begin
        case(func3)
        3'b000: begin
            


