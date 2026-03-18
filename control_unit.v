module control_unit(
    input wire[31:0] instruction,
    
    output reg RegWrite,    // 1 if we are writing a result to a register
    output reg ALUSrc,      // 0 for Register (rs2), 1 for Immediate
    output reg MemWrite,    // 1 if we are writing to memory (Stores)
    output reg MemRead,     // 1 if we are reading from memory (Loads)
    output reg Branch,      // 1 if it's a branch instruction
    output reg[2:0] ResultSrc,   //codes 00 to 11 for 4 types of instructions
    output reg [1:0] ALUOp, // Tells the ALU Control what category of math to do
    output reg [2:0] ImmSrc, // Tells the Immediate Generator how to slice the bits
    output reg Jump, //unconditoinal jump indicator
    output reg Jalr
    );

    wire[6:0] opcode = instruction[6:0]; //get the opcode


    always@(*) begin
        //set all to default zero
        RegWrite  = 1'b0;
        ALUSrc    = 1'b0;
        MemWrite  = 1'b0;
        MemRead   = 1'b0;
        Branch    = 1'b0;
        ResultSrc = 3'b000;
        ALUOp     = 2'b00;
        ImmSrc    = 3'b000;
        Jump = 1'b0;
        Jalr = 1'b0;

        case(opcode)
        7'b0110011: begin //Rtype
            RegWrite = 1'b1;
            ResultSrc = 3'b000; // 00 = ALU result
            ALUOp = 2'b10; // means look at func3 and func7 to decide operation
        end

        7'b0010011: begin //Itype
            RegWrite = 1'b1;
            ALUSrc = 1'b1; //imm instead of rs2
            ImmSrc = 3'b000; // I type imm slicing

            ALUOp = 2'b10;
            ResultSrc = 3'b000; // needs ALU result
        end

        7'b0000011: begin //LOADtype
            RegWrite = 1'b1;
            ALUSrc = 1'b1; //imm instead of rs2
            MemRead = 1'b1;
            ResultSrc = 3'b001; // uses memory result
            ImmSrc = 3'b000; // I type imm slicing
            ALUOp = 2'b00;
        end

        7'b0100011: begin //STOREtype
            ALUSrc = 1'b1; //imm instead of rs2
            MemWrite = 1'b1;
            ImmSrc = 3'b001; // S type imm slicing
            ALUOp = 2'b00;
        end

        7'b1100011: begin //BRANCH type
            Branch = 1'b1;
            ImmSrc = 3'b010;
            ALUOp = 2'b01;
        end

        7'b1101111: begin  // JAL jump and link
            RegWrite = 1'b1;
            Jump = 1'b1;
            ImmSrc = 3'b011; // j type slicing
            ResultSrc = 3'b010; // ie save pc+4 to register (linking part)
        end

        7'b1100111: begin  // JALR
                RegWrite = 1'b1;   // Must save the return address
                ALUSrc = 1'b1;     // Use immediate to calculate target
                Jump = 1'b1;       // Force the PC to jump
                ImmSrc = 3'b000;   // I-Type immediate slicing
                ALUOp = 2'b00;     // Add rs1 + imm
                ResultSrc = 3'b010; // 10 = Save PC+4 to the register!
                Jalr = 1'b1;
            end

         7'b0110111: begin  // LUI
                RegWrite = 1'b1;
                ImmSrc = 3'b100;   // U-Type immediate slicing
                ResultSrc = 3'b011; // 11 = Save the raw Immediate directly to the register!
            end 
        7'b0010111: begin //auipc
            RegWrite = 1'b1;
            ImmSrc = 3'b100;    // U-Type Immediate (Same as LUI)
            ResultSrc = 3'b100; // 100 = Save the Branch Target (PC + Imm) to the register!
        end  
        default: begin
        end
        endcase
    end
endmodule
