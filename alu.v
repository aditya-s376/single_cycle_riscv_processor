module alu(
    input wire[31:0] A,
    input wire[31:0] B,
    input wire [3:0] ALUControl,  //from alu_control.v

    output reg [31:0] ALUResult,
    output wire ZeroFlag  //1 if the result is zero
);

always@(*) begin
    case(ALUControl)
    4'b0001 : ALUResult = A - B;
    4'b0000 : ALUResult = A + B;

    4'b0100 : ALUResult = A^B;
    4'b0010 : ALUResult = A&B;
    4'b0011 : ALUResult = A|B;

    //logical shifts:
    4'b0101 : ALUResult = A << B[4:0];
    4'b0110 : ALUResult = A >> B[4:0];

    //arithmetic right shift:
    4'b0111 : ALUResult = $signed(A) >>> B[4:0];

    //SLTs:
    4'b1000: ALUResult = ($signed(A) < $signed(B)) ? 32'b1: 32'b0;
    4'b1001 : ALUResult = (A<B) ? 32'b1: 32'b0;

    default : ALUResult = 32'b0;
    endcase
end
 // zeroflag
 assign ZeroFlag = (ALUResult == 32'b0);
endmodule

