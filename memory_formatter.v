module memory_formatter(
    input wire[31:0] alu_addr,  //finds byte offset
    input wire[31:0] mem_rdata, //from data mem
    input wire[31:0] rs2_data,  //from reg file
    input wire [2:0] funct3,    //instr type
    
    output reg [31:0] formatted_rdata,
    output reg [31:0] formatted_wdata
);

wire [1:0] offset = alu_addr[1:0];

//read formatting
always@(*) begin
    case(funct3)
    3'b000 : begin //LB
        case(offset)
        2'b00 : formatted_rdata = {{24{mem_rdata[7]}}, mem_rdata[7:0]};
        2'b01 : formatted_rdata = {{24{mem_rdata[15]}}, mem_rdata[15:8]};
        2'b10 : formatted_rdata = {{24{mem_rdata[23]}}, mem_rdata[23:16]};
        2'b11 : formatted_rdata = {{24{mem_rdata[31]}}, mem_rdata[31:24]};
        endcase
    end
    
    3'b001 : begin //LH
        case(offset[1])
        1'b0 : formatted_rdata = {{16{mem_rdata[15]}}, mem_rdata[15:0]};
        1'b1 : formatted_rdata = {{16{mem_rdata[31]}}, mem_rdata[31:16]};
        endcase
    end
    
    3'b010 : formatted_rdata = mem_rdata; //LW
    
    3'b100 : begin //LBU
        case(offset)
        2'b00 : formatted_rdata = {24'b0, mem_rdata[7:0]};
        2'b01 : formatted_rdata = {24'b0, mem_rdata[15:8]};
        2'b10 : formatted_rdata = {24'b0, mem_rdata[23:16]};
        2'b11 : formatted_rdata = {24'b0, mem_rdata[31:24]};
        endcase
    end
    
    3'b101 : begin //LHU
        case(offset[1])
        1'b0 : formatted_rdata = {16'b0, mem_rdata[15:0]};
        1'b1 : formatted_rdata = {16'b0, mem_rdata[31:16]};
        endcase
    end
    
    default : formatted_rdata = mem_rdata;
    endcase
end

//write formatting
always@(*) begin
    case(funct3)
    3'b000 : begin //SB
        case(offset)
        2'b00 : formatted_wdata = {mem_rdata[31:8], rs2_data[7:0]};
        2'b01 : formatted_wdata = {mem_rdata[31:16], rs2_data[7:0], mem_rdata[7:0]};
        2'b10 : formatted_wdata = {mem_rdata[31:24], rs2_data[7:0], mem_rdata[15:0]};
        2'b11 : formatted_wdata = {rs2_data[7:0], mem_rdata[23:0]};
        endcase
    end
    
    3'b001 : begin //SH
        case(offset[1])
        1'b0 : formatted_wdata = {mem_rdata[31:16], rs2_data[15:0]};
        1'b1 : formatted_wdata = {rs2_data[15:0], mem_rdata[15:0]};
        endcase
    end
    
    default : formatted_wdata = rs2_data; //SW
    endcase
end

endmodule