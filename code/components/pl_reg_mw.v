// pl_reg_mw.v - pipeline register : Memory -> Writeback  (MEM/WB)


module pl_reg_mw (
    input clk, clr,

    input [31:0] ALUResultM, ReadDataM, PCPlus4M, WriteDataM,
    input [4:0] RdM,
    input RegWriteM, MemWriteM,
    input [1:0] ResultSrcM,

    output reg [31:0] ALUResultW, ReadDataW, PCPlus4W,
    output [31:0] WriteDataW,
    output reg [4:0] RdW,
    output reg RegWriteW,
    output reg [1:0] ResultSrcW
);

assign WriteDataW = ReadDataW;

always @(posedge clk) begin
    if (clr) begin
        ALUResultW <= 0;
        ReadDataW <= 0;
        PCPlus4W <= 0;
        RdW <= 0;
        RegWriteW <= 0;
        ResultSrcW <= 0;
    end
    else begin
        ALUResultW <= ALUResultM;

        if (MemWriteM)
            ReadDataW <= WriteDataM;
        else
            ReadDataW <= ReadDataM;

        PCPlus4W <= PCPlus4M;
        RdW <= RdM;
        RegWriteW <= RegWriteM;
        ResultSrcW <= ResultSrcM;
    end
end

endmodule