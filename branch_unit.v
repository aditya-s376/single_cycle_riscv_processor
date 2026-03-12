module branch_unit(
    input wire [31:0] rs1,       // Data from Register 1
    input wire [31:0] rs2,       // Data from Register 2
    input wire Branch,           // The 'Branch' switch from the Control Unit
    input wire [2:0] funct3,     // Bits [14:12] from the instruction
    output reg TakeBranch        // 1 if we should jump, 0 if we shouldn't
);

    always @(*) begin
        // If the Control Unit says this isn't a branch instruction, don't jump.
        if (Branch == 1'b0) begin
            TakeBranch = 1'b0;
        end else begin
            // If it IS a branch, check funct3 to see what kind of comparison to do
            case(funct3)
                3'b000: TakeBranch = (rs1 == rs2);                     // BEQ
                3'b001: TakeBranch = (rs1 != rs2);                     // BNE
                3'b100: TakeBranch = ($signed(rs1) < $signed(rs2));    // BLT
                3'b101: TakeBranch = ($signed(rs1) >= $signed(rs2));   // BGE
                3'b110: TakeBranch = (rs1 < rs2);                      // BLTU
                3'b111: TakeBranch = (rs1 >= rs2);                     // BGEU
                default: TakeBranch = 1'b0;
            endcase
        end
    end

endmodule