module branch_adder(
    input wire[31:0] pc_in,
    input wire[31:0] imm_in,

    output wire[31:0] pc_out
);

assign pc_out = pc_in + imm_in;
endmodule