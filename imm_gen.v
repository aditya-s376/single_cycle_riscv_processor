module imm_gen(
   input wire [31:0] instruction,
   input wire [2:0] ImmSrc, //from CU
   output reg[31:0] imm_compiled //compiled immediate with sign extension if needed 
);

always@(*) begin
    case(ImmSrc)
    // 3'b000 is I-Type
    // 12 bit imm is entirely in [31:20]
    3'b000: imm_compiled = {{20{instruction[31]}}, instruction[31:20]};

    //3'b001 is S type 
    // 12 bit imm is split into [31:25] and [11:7]
    3'b001: imm_compiled = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

    //3'b010 is B-type, 12 bit imm
    3'b010: imm_compiled = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};

    //3'b011 is J-type
    // 20 bit imm, last bit is fixed 0
    3'b011: imm_compiled = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};

    // U-type
    3'b100: imm_compiled = {instruction[31:12], 12'b0};

    default : imm_compiled = 32'b0;
    endcase
end
endmodule