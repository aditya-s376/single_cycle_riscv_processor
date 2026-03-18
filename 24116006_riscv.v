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
wire pc_src;

wire[31:0] branch_target;
wire[31:0] pc_plus_4;

wire[31:0] new_pc;

//control unit wires
wire ctrl_reg_write;
wire ctrl_alu_src;
wire ctrl_mem_write;
wire ctrl_mem_read;
wire ctrl_branch;
wire [2:0] ctrl_result_src;
wire ctrl_jump;
wire [1:0] ctrl_alu_op;
wire [2:0] ctrl_imm_src;
wire ctrl_jalr;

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


// MATH LOGIC WIRES
wire [3:0] alu_control_wire; // input to ALU from ALU control
wire[31:0] alu_mux_out; //carries the selection of the ALUSrc MUX into the ALU

//outputs of alu
wire[31:0] alu_result;
wire alu_zeroflag;

// memory formatter wires
wire [31:0] formatted_mem_read;
wire [31:0] formatted_mem_write;

memory_formatter my_mem_format(
    .alu_addr(alu_result),
    .mem_rdata(dmem_rdata),
    .rs2_data(rf_rd2),
    .funct3(imem_data[14:12]),
    .formatted_rdata(formatted_mem_read),
    .formatted_wdata(formatted_mem_write)
);

pc my_pc(
    .clk(clk),
    .rst(rst),
    .next_pc(new_pc),
    .pc(current_pc)
);

pc_adder my_pc_adder(
    .pc_input(current_pc),
    .pc_output(pc_plus_4)
);

branch_adder my_branch_adder(
    .pc_in(current_pc),
    .imm_in(imm_gen_output),
    .pc_out(branch_target)
);

wire take_branch;
branch_unit my_bu(
    .rs1(rf_rd1),
    .rs2(rf_rd2),
    .Branch(ctrl_branch),
    .funct3(imem_data[14:12]),
    .TakeBranch(take_branch)
);

assign pc_src = take_branch | ctrl_jump;
assign new_pc = ctrl_jalr ? alu_result :
                (pc_src ? branch_target : pc_plus_4);

control_unit my_cu( // control unit instance creation and linking to main wires
    .instruction(imem_data),
    .RegWrite(ctrl_reg_write),
    .ALUSrc(ctrl_alu_src),
    .MemWrite(ctrl_mem_write),
    .MemRead(ctrl_mem_read),
    .Branch(ctrl_branch),
    .ResultSrc(ctrl_result_src),
    .ALUOp(ctrl_alu_op),
    .ImmSrc(ctrl_imm_src),
    .Jump(ctrl_jump),
    .Jalr(ctrl_jalr)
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

alu_control my_alu_control(
    .ALUOp(ctrl_alu_op),
    .func3(imem_data[14:12]),
    .func7_5(imem_data[30]),
    .op5(imem_data[5]),
    .ALUControl(alu_control_wire)
);

mux2to1 alu_src_mux( //to choose whether there is rs2 or immediate
    .in0(rf_rd2),
    .in1(imm_gen_output),
    .deter(ctrl_alu_src),
    .out(alu_mux_out)
);

alu my_alu(
    .A(rf_rd1),
    .B(alu_mux_out),
    .ALUControl(alu_control_wire),
    .ALUResult(alu_result),
    .ZeroFlag(alu_zeroflag)
);

mux5to1 result_src_mux( // UPGRADED to 5-to-1 MUX
    .in0(alu_result),       
    .in1(formatted_mem_read),       
    .in2(pc_plus_4),        
    .in3(imm_gen_output),   
    .in4(branch_target),    // NEW: Routes PC + Imm directly into the register!
    .sel(ctrl_result_src),  
    .out(placeholder)       
);


assign imem_addr = current_pc;
assign pc_out = current_pc;
assign reg_write_data = placeholder;


assign dmem_addr = alu_result;
assign dmem_wdata = formatted_mem_write;
assign dmem_we = ctrl_mem_write;
endmodule
