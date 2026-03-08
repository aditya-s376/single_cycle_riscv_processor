module register_file(
    input wire clk,
    input wire write_enable,

    input wire [4:0] addr1,
    input wire[4:0] addr2,
    input wire[4:0] addr_rd,

    input wire [31:0] write_data, // data to write in rd

    //contents of rs1 and rs2
    output wire[31:0] rs1_data,
    output wire[31:0] rs2_data
);

reg[31:0] rf[31:0]; //register bit array/matrix

always@(posedge clk) begin
    if(write_enable == 1'b1 && addr_rd != 5'b00000) begin
        rf[addr_rd] <= write_data; //write to register on posedge if write enabled and not x0
    end
end

assign rs1_data = (addr1 == 5'b00000) ? 32'b0 : rf[addr1];
assign rs2_data = (addr2 == 5'b00000) ? 32'b0: rf[addr2];
endmodule



