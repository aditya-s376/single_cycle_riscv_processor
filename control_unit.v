module control_unit(
    input wire[31:0] instruction,
    
    output reg RegWrite,    // 1 if we are writing a result to a register
    output reg ALUSrc,      // 0 for Register (rs2), 1 for Immediate
    output reg MemWrite,    // 1 if we are writing to memory (Stores)
    output reg MemRead,     // 1 if we are reading from memory (Loads)
    output reg Branch,      // 1 if it's a branch instruction
    output reg ResultSrc,   // 0 for ALU result, 1 for Memory result
    output reg [1:0] ALUOp, // Tells the ALU Control what category of math to do
    output reg [2:0] ImmSrc // Tells the Immediate Generator how to slice the bits
    );

    wire[6:0] opcode = instruction[6:0]; //get the opcode

    always@(*) begin
        //set all to default zero
        RegWrite  = 1'b0;
        ALUSrc    = 1'b0;
        MemWrite  = 1'b0;
        MemRead   = 1'b0;
        Branch    = 1'b0;
        ResultSrc = 1'b0;
        ALUOp     = 2'b00;
        ImmSrc    = 3'b000;

        case(opcode)
        7'b0110011: begin //Rtype
            RegWrite = 1'b1;
            ALUOp = 2'b10; // means look at func3 and func7 to decide operation
        end

        7'b0010011: begin //Itype
            RegWrite = 1'b1;
            ALUSrc = 1'b1; //imm instead of rs2
            ImmSrc = 3'b000; // I type imm slicing
        end

        7'b0000011: begin //LOADtype
            RegWrite = 1'b1;
            ALUSrc = 1'b1; //imm instead of rs2
            MemRead = 1'b1;
            ResultSrc = 1'b1; //save memory result, not ALU result
            ImmSrc = 3'b001; // I type imm slicing
            ALUOp = 2'b00;
        end

        7'b0100011: begin //STOREtype
            ALUSrc = 1'b1; //imm instead of rs2
            MemWrite = 1'b1;
            ImmSrc = 3'b001; // S type imm slicing
            ALUOp = 2'b00;
        end

        7'b1100011: begin //BRANCHtype
            Branch = 1'b1;
            ImmSrc = 3'b010; // B type imm slicing
            ALUOp = 2'b01; // 01 means subtract for branch comparison
        end
        default: begin
        end
        endcase
    end
endmodule
