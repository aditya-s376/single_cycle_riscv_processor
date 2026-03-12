module mux5to1(
    input wire [31:0] in0,  // 000: ALU Result
    input wire [31:0] in1,  // 001: Memory Data
    input wire [31:0] in2,  // 010: PC + 4 (For Jumps)
    input wire [31:0] in3,  // 011: Immediate Value (For LUI)
    input wire [31:0] in4,  // 100: PC + Immediate (For AUIPC)
    input wire [2:0] sel,   // 3-bit selector switch
    
    output reg [31:0] out   // The chosen output
);

    always @(*) begin
        case(sel)
            3'b000: out = in0;
            3'b001: out = in1;
            3'b010: out = in2;
            3'b011: out = in3;
            3'b100: out = in4;
            default: out = 32'b0;
        endcase
    end

endmodule