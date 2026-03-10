module alu_control(
    input wire[1:0] ALUOp, //from CU
    input wire [2:0] func3, //instr[14:12]
    input wire func7_5, //instr[30]
    input wire op5, // diffrentiates bw I type and R type

    output reg [3:0] ALUControl //command for alu.v
);

always@(*) begin
    case(ALUOp)
    2'b00 : ALUControl = 4'b0000; //load store type

    2'b01 : ALUControl = 4'b0001; // branches

    2'b10: begin // add/subtract arithmetic operations
        case(func3)
        3'b000: begin //add or subtract
            if(op5 == 1'b1 && func7_5 == 1'b1)
                ALUControl = 4'b0001; //subtract
            else
                ALUControl = 4'b0000; //add
        end

        3'b001: ALUControl = 4'b0101; // SLL left shift logical
        
        3'b010 : ALUControl = 4'b1000; // SLT
        3'b011 : ALUControl = 4'b1001; //SLTU

        3'b100: ALUControl = 4'b0100; // bitwise XOR

        3'b101  :begin //right shifting with two types
            if(func7_5 == 1'b1)
                ALUControl = 4'b0111;  //SRA this preserves the sign bit on the left
            else
                ALUControl = 4'b0110; // SRL this fills with zeros
        end

        3'b110 : ALUControl = 4'b0011; //OR
        3'b111 : ALUControl = 4'b0010; //AND

        default : ALUControl = 4'b0000;
        endcase
    end
    default  : ALUControl = 4'b0000;
    endcase
end
endmodule

