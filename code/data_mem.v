module data_mem #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32,
    parameter MEM_SIZE   = 128
)(
    input clk,
    input wr_en,
    input [2:0] funct3,
    input [ADDR_WIDTH-1:0] wr_addr,
    input [DATA_WIDTH-1:0] wr_data,
    output reg [DATA_WIDTH-1:0] rd_data_mem
);

reg [31:0] data_ram [0:MEM_SIZE-1];
wire [6:0] word_addr = wr_addr[8:2];
wire [1:0] ba = wr_addr[1:0];

// ---- write: byte-lane enables (lets Quartus use M9K byte enables)
wire is_b = (funct3 == 3'b000);
wire is_h = (funct3 == 3'b001);
wire is_w = (funct3 == 3'b010);
wire [31:0] wd = is_b ? {4{wr_data[7:0]}} :
                 is_h ? {2{wr_data[15:0]}} : wr_data;

wire [3:0] be;
assign be[0] = wr_en & (is_w | (is_h & ~ba[1]) | (is_b & ba == 2'd0));
assign be[1] = wr_en & (is_w | (is_h & ~ba[1]) | (is_b & ba == 2'd1));
assign be[2] = wr_en & (is_w | (is_h &  ba[1]) | (is_b & ba == 2'd2));
assign be[3] = wr_en & (is_w | (is_h &  ba[1]) | (is_b & ba == 2'd3));

always @(posedge clk) begin
    if (be[0]) data_ram[word_addr][7:0]   <= wd[7:0];
    if (be[1]) data_ram[word_addr][15:8]  <= wd[15:8];
    if (be[2]) data_ram[word_addr][23:16] <= wd[23:16];
    if (be[3]) data_ram[word_addr][31:24] <= wd[31:24];
end


reg [31:0] word_q;
always @(negedge clk) word_q <= data_ram[word_addr];

wire [7:0] selected_byte = (ba == 2'd0) ? word_q[7:0]   :
                           (ba == 2'd1) ? word_q[15:8]  :
                           (ba == 2'd2) ? word_q[23:16] : word_q[31:24];
wire [15:0] selected_half = ba[1] ? word_q[31:16] : word_q[15:0];

always @(*) begin
    case (funct3)
        3'b000: rd_data_mem = {{24{selected_byte[7]}}, selected_byte};
        3'b001: rd_data_mem = {{16{selected_half[15]}}, selected_half};
        3'b010: rd_data_mem = word_q;
        3'b100: rd_data_mem = {24'b0, selected_byte};
        3'b101: rd_data_mem = {16'b0, selected_half};
        default: rd_data_mem = 32'b0;
    endcase
end

endmodule