

module pl_riscv_cpu (
    input         clk,
    input         reset,
    input         Ext_MemWrite,
    input  [31:0] Ext_WriteData,
    input  [31:0] Ext_DataAdr,
    output        MemWrite,
    output [31:0] WriteData,
    output [31:0] DataAdr,
    output [31:0] ReadData,
    output [31:0] PCW,
    output [31:0] Result,
    output [31:0] ALUResultW,
    output [31:0] WriteDataW
);

wire [31:0] Instr, PC;
wire [31:0] DataAdr_rv32, WriteData_rv32;
wire [2:0] Store, funct3;
wire MemWrite_rv32;

riscv_cpu rvcpu (
    .clk(clk),
    .reset(reset),
    .PC(PC),
    .Instr(Instr),
    .MemWrite(MemWrite_rv32),
    .DataAdr(DataAdr_rv32),
    .WriteData(WriteData_rv32),
    .ReadData(ReadData),
    .Result(Result),
    .funct3(funct3),
    .PCW(PCW),
    .ALUResultW(ALUResultW),
    .WriteDataW(WriteDataW)
);

instr_mem instrmem (PC, Instr);
data_mem datamem (clk, MemWrite, Store, DataAdr, WriteData, ReadData);

assign Store       = (Ext_MemWrite && reset) ? 3'b010 : funct3;
assign MemWrite    = (Ext_MemWrite && reset) ? 1'b1 : MemWrite_rv32;
assign WriteData   = (Ext_MemWrite && reset) ? Ext_WriteData : WriteData_rv32;
assign DataAdr     = reset ? Ext_DataAdr : DataAdr_rv32;

endmodule

