module riscv_processor(
    input wire clk,
    input wire rst,
    // Instruction memory interface
    output wire [31:0] imem_addr,
    input wire [31:0] imem_data,
    // Data memory interface (leaving these empty for now)
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire dmem_we,
    input wire [31:0] dmem_rdata,
    // Debug outputs
    output wire [31:0] pc_out,
    output wire [31:0] reg_write_data
);

//pc related wires
wire[31:0] current_pc;
wire[31:0] pc_plus4;

//control unit wires
wire ctrl_reg_write;
wire ctrl_alu_src;
wire ctrl_mem_write;
wire ctrl_mem_read;
wire ctrl_branch;
wire ctrl_result_src;
wire [1:0] ctrl_alu_op;
wire [2:0] ctrl_imm_src;

//register file wires
wire [31:0] rf_rd1;
wire [31:0] rf_rd2;
wire[31:0] placeholder; //comes from ALU

//register numbers from imem_data slicing
wire[4:0] main_rs1 = imem_data[19:15];
wire[4:0] main_rs2 = imem_data[24:20];
wire[4:0] main_rd = imem_data[11:7];

// immediate generator output
wire [31:0] imm_gen_output;

pc my_pc(
    .clk(clk),
    .rst(rst),
    .next_pc(pc_plus4),
    .pc(current_pc)
);

pc_adder my_pc_adder(
    .pc_input(current_pc),
    .pc_output(pc_plus4)
);

control_unit my_cu( // control unit instance creation and linking to main wires
    .instruction(imem_data),
    .RegWrite(ctrl_reg_write),
    .ALUSrc(ctrl_alu_src),
    .MemWrite(ctrl_mem_write),
    .MemRead(ctrl_mem_read),
    .Branch(ctrl_branch),
    .ResultSrc(ctrl_result_src),
    .ALUOp(ctrl_alu_op),
    .ImmSrc(ctrl_imm_src)
);

register_file my_rf(
    .clk(clk),
    .write_enable(ctrl_reg_write), //from ALU
    .addr1(main_rs1),
    .addr2(main_rs2),
    .addr_rd(main_rd),
    .rs1_data(rf_rd1),
    .rs2_data(rf_rd2),
    .write_data(placeholder)
);

imm_gen my_imm_gen(
    .instruction(imem_data),
    .ImmSrc(ctrl_imm_src),
    .imm_compiled(imm_gen_output)
);




assign imem_addr = current_pc;
assign pc_out = current_pc;
assign reg_write_data = placeholder;
endmodule
