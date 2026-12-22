
module riscv_cpu (
    input         clk,
    input         reset,
    output [31:0] PC,
    input  [31:0] Instr,
    output        MemWrite,
    output [31:0] DataAdr,
    output [31:0] WriteData,
    input  [31:0] ReadData,
    output [31:0] Result,
    output [2:0]  funct3,
    output [31:0] PCW,
    output [31:0] ALUResultW, WriteDataW
);

datapath dp (
    .clk(clk),
    .reset(reset),
    .PC(PC),
    .Instr(Instr),
    .MemWrite(MemWrite),
    .Mem_WrAddr(DataAdr),
    .Mem_WrData(WriteData),
    .ReadData(ReadData),
    .Result(Result),
    .funct3(funct3),
    .PCW(PCW),
    .ALUResultW(ALUResultW),
    .WriteDataW(WriteDataW)
);

endmodule
