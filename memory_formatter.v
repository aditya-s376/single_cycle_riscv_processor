module memory_formatter(
    input wire [31:0] alu_addr,     // Used to find the byte offset (0, 1, 2, or 3)
    input wire [31:0] mem_rdata,    // The raw 32-bit word from Data Memory
    input wire [31:0] rs2_data,     // The raw 32-bit word from the Register File
    input wire [2:0] funct3,        // Instruction type (LB, LH, LW, SB, etc.)
    
    output reg [31:0] formatted_rdata, // Sliced data to send back to registers
    output reg [31:0] formatted_wdata  // Sliced data to write to memory
);

    wire [1:0] offset = alu_addr[1:0];

    // ----------------------------------------------------
    // READ FORMATTING (Loads: LB, LH, LW, LBU, LHU)
    // ----------------------------------------------------
    always @(*) begin
        case(funct3)
            3'b000: begin // LB (Extract Byte and Sign-Extend)
                case(offset)
                    2'b00: formatted_rdata = {{24{mem_rdata[7]}},  mem_rdata[7:0]};
                    2'b01: formatted_rdata = {{24{mem_rdata[15]}}, mem_rdata[15:8]};
                    2'b10: formatted_rdata = {{24{mem_rdata[23]}}, mem_rdata[23:16]};
                    2'b11: formatted_rdata = {{24{mem_rdata[31]}}, mem_rdata[31:24]};
                endcase
            end
            3'b001: begin // LH (Extract Halfword and Sign-Extend)
                case(offset[1])
                    1'b0: formatted_rdata = {{16{mem_rdata[15]}}, mem_rdata[15:0]};
                    1'b1: formatted_rdata = {{16{mem_rdata[31]}}, mem_rdata[31:16]};
                endcase
            end
            3'b010: formatted_rdata = mem_rdata; // LW (Pass through full word)
            3'b100: begin // LBU (Extract Byte and Zero-Extend)
                case(offset)
                    2'b00: formatted_rdata = {24'b0, mem_rdata[7:0]};
                    2'b01: formatted_rdata = {24'b0, mem_rdata[15:8]};
                    2'b10: formatted_rdata = {24'b0, mem_rdata[23:16]};
                    2'b11: formatted_rdata = {24'b0, mem_rdata[31:24]};
                endcase
            end
            3'b101: begin // LHU (Extract Halfword and Zero-Extend)
                case(offset[1])
                    1'b0: formatted_rdata = {16'b0, mem_rdata[15:0]};
                    1'b1: formatted_rdata = {16'b0, mem_rdata[31:16]};
                endcase
            end
            default: formatted_rdata = mem_rdata;
        endcase
    end

    // ----------------------------------------------------
    // WRITE FORMATTING (Stores: SB, SH, SW)
    // ----------------------------------------------------
    always @(*) begin
        case(funct3)
            3'b000: begin // SB (Shift Byte into correct lane)
                case(offset)
                    2'b00: formatted_wdata = {24'b0, rs2_data[7:0]};
                    2'b01: formatted_wdata = {16'b0, rs2_data[7:0], 8'b0};
                    2'b10: formatted_wdata = {8'b0, rs2_data[7:0], 16'b0};
                    2'b11: formatted_wdata = {rs2_data[7:0], 24'b0};
                endcase
            end
            3'b001: begin // SH (Shift Halfword into correct lane)
                case(offset[1])
                    1'b0: formatted_wdata = {16'b0, rs2_data[15:0]};
                    1'b1: formatted_wdata = {rs2_data[15:0], 16'b0};
                endcase
            end
            default: formatted_wdata = rs2_data; // SW (Pass through full word)
        endcase
    end

endmodule