module mux4to1(
    input wire [31:0] in0,  // Option 00: ALU Result
    input wire [31:0] in1,  // Option 01: Memory Data
    input wire [31:0] in2,  // Option 10: PC + 4 (For Jumps)
    input wire [31:0] in3,  // Option 11: Immediate Value (For LUI)
    input wire [1:0] sel,   // 2-bit selector switch
    
    output reg [31:0] out   // The chosen output
);

    always @(*) begin
        case(sel)
            2'b00: out = in0;
            2'b01: out = in1;
            2'b10: out = in2;
            2'b11: out = in3;
            default: out = 32'b0;
        endcase
    end

endmodule