// datapath.v - 5-stage pipelined RISC-V datapath

module datapath (
    input         clk, reset,
    output [31:0] PC,                      // to instruction memory
    input  [31:0] Instr,                   // from instruction memory
    output        MemWrite,                // to data memory (Memory stage)
    output [31:0] Mem_WrAddr, Mem_WrData,
    input  [31:0] ReadData,                // from data memory (Memory stage)
    output [31:0] Result,                  // value being written back
    output [2:0]  funct3,                  // funct3 of the instruction in Memory stage
    output [31:0] PCW, ALUResultW, WriteDataW
);


// Fetch
wire [31:0] PCNextF, PCPlus4F;
// Decode
wire [31:0] InstrD, PCD, PCPlus4D;
wire [31:0] RD1D, RD2D, ImmExtD, ImmExtRawD;
wire [31:0] SrcAD_AUIPC, SrcAD;
wire [4:0]  Rs1D, Rs2D, RdD, Rs1D_h;
wire [1:0]  ResultSrcD, ResultSrcRawD, ImmSrcD;
wire        RegWriteD, MemWriteD, JumpD, BranchD, JalrD, ALUSrcD, ALUSrcRawD;
wire        RegWriteRawD, MemWriteRawD, JumpRawD, BranchRawD, JalrRawD;
wire [3:0]  ALUControlD, ALUControlRawD;
wire        validD;
// Execute
wire [31:0] RD1E, RD2E, ImmExtE, PCE, PCPlus4E;
wire [31:0] SrcAE, SrcBE, WriteDataE, ALUResultE, PCTargetE, JalrTargetE, PCRedirectE;
wire [4:0]  Rs1E, Rs2E, RdE;
wire [2:0]  Funct3E;
wire [1:0]  ResultSrcE, ForwardAE, ForwardBE;
wire [3:0]  ALUControlE;
wire        RegWriteE, MemWriteE, JumpE, BranchE, JalrE, ALUSrcE;
wire        ZeroE, TakeBranchE, PCSrcE;
// Memory
wire [31:0] ALUResultM, WriteDataM, PCPlus4M;
wire [4:0]  RdM;
wire [2:0]  Funct3M;
wire [1:0]  ResultSrcM;
wire        RegWriteM, MemWriteM;
// Writeback
wire [31:0] ReadDataW, PCPlus4W, ResultW;   
wire [4:0]  RdW;
wire [1:0]  ResultSrcW;
wire        RegWriteW;
// Hazard unit outputs
wire        StallF, StallD, FlushD, FlushE;


//  FETCH

mux2 #(32)     jalrmux  (PCTargetE, JalrTargetE, JalrE, PCRedirectE);
mux2 #(32)     pcmux    (PCPlus4F, PCRedirectE, PCSrcE, PCNextF);


reset_ff #(32) pcreg    (clk, reset, StallF, PCNextF, PC);
adder          pcadd4   (PC, 32'd4, PCPlus4F);


pl_reg_fd plfd (clk, StallD, FlushD | reset,
                Instr, PC, PCPlus4F,
                InstrD, PCD, PCPlus4D);


//  DECODE

assign Rs1D = InstrD[19:15];
assign Rs2D = InstrD[24:20];
assign RdD  = InstrD[11:7];


controller ctrl (
    .op(InstrD[6:0]), .funct3(InstrD[14:12]), .funct7b5(InstrD[30]),
    .ResultSrc(ResultSrcRawD), .MemWrite(MemWriteRawD), .ALUSrc(ALUSrcRawD),
    .RegWrite(RegWriteRawD), .Branch(BranchRawD), .Jump(JumpRawD), .Jalr(JalrRawD),
    .ImmSrc(ImmSrcD), .ALUControl(ALUControlRawD)
);


// bubble guard 

assign validD       = (InstrD[1:0] == 2'b11);
assign RegWriteD    = RegWriteRawD & validD;
assign MemWriteD    = MemWriteRawD & validD;
assign BranchD      = BranchRawD   & validD;
assign JumpD        = JumpRawD     & validD;
assign JalrD        = JalrRawD     & validD;
assign ALUControlD  = ALUControlRawD & {4{validD}};

reg_file rf (
    .clk(clk), .wr_en(RegWriteW),
    .rd_addr1(Rs1D_h), .rd_addr2(Rs2D), .wr_addr(RdW), .wr_data(ResultW),
    .rd_data1(RD1D),   .rd_data2(RD2D)
);

imm_extend ext (InstrD[31:7], ImmSrcD, ImmExtRawD);



wire isUD   = ~InstrD[6] & (InstrD[4:0] == 5'b10111);   
wire isLuiD = isUD & InstrD[5];                          
wire [31:0] UImmD = {InstrD[31:12], 12'b0};

mux2 #(32) uimmmux  (ImmExtRawD, UImmD, isUD, ImmExtD);       
mux2 #(32) aupcmux  (RD1D, PCD, isUD, SrcAD_AUIPC);           
mux2 #(32) luimux   (SrcAD_AUIPC, 32'b0, isLuiD, SrcAD);      

assign ResultSrcD = isUD ? 2'b00 : (ResultSrcRawD & {2{validD}});             
assign ALUSrcD    = isUD ? 1'b1  : (ALUSrcRawD & validD);                

assign Rs1D_h     = isUD ? 5'b0 : Rs1D;


//   ID/EX

pl_reg_de plde (
    clk, 1'b0, FlushE | reset,
    SrcAD, RD2D, ImmExtD, PCD, PCPlus4D,
    Rs1D_h, Rs2D, RdD, InstrD[14:12],
    RegWriteD, MemWriteD, JumpD, BranchD, JalrD, ALUSrcD,
    ResultSrcD, ALUControlD,
    RD1E, RD2E, ImmExtE, PCE, PCPlus4E,
    Rs1E, Rs2E, RdE, Funct3E,
    RegWriteE, MemWriteE, JumpE, BranchE, JalrE, ALUSrcE,
    ResultSrcE, ALUControlE
);


//  EXECUTE

mux3 #(32) fwdamux (RD1E, ResultW, ALUResultM, ForwardAE, SrcAE);
mux3 #(32) fwdbmux (RD2E, ResultW, ALUResultM, ForwardBE, WriteDataE);

mux2 #(32) srcbmux (WriteDataE, ImmExtE, ALUSrcE, SrcBE);
alu  #(32) alu_i   (SrcAE, SrcBE, ALUControlE, ALUResultE, ZeroE);

adder      pcaddbranch (PCE, ImmExtE, PCTargetE);
assign JalrTargetE = {ALUResultE[31:1], 1'b0};          

branching_unit bu (Funct3E, ZeroE, ALUResultE[0], TakeBranchE);


assign PCSrcE = (BranchE & TakeBranchE) | JumpE | JalrE;


// EX/MEM

pl_reg_em plem (
    clk, reset,
    ALUResultE, WriteDataE, PCPlus4E, RdE, Funct3E,
    RegWriteE, MemWriteE, ResultSrcE,
    ALUResultM, WriteDataM, PCPlus4M, RdM, Funct3M,
    RegWriteM, MemWriteM, ResultSrcM
);


//  MEMORY  

assign MemWrite   = MemWriteM;
assign Mem_WrAddr = ALUResultM;
assign Mem_WrData = WriteDataM;
assign funct3     = Funct3M;

//  MEM/WB

pl_reg_mw plmw (
    .clk(clk), .clr(reset),
    .ALUResultM(ALUResultM), .ReadDataM(ReadData),
    .PCPlus4M(PCPlus4M), .WriteDataM(WriteDataM),
    .RdM(RdM), .RegWriteM(RegWriteM), .MemWriteM(MemWriteM),
    .ResultSrcM(ResultSrcM),
    .ALUResultW(ALUResultW), .ReadDataW(ReadDataW),
    .PCPlus4W(PCPlus4W), .WriteDataW(WriteDataW), .RdW(RdW),
    .RegWriteW(RegWriteW), .ResultSrcW(ResultSrcW)
);


mux3 #(32) resultmux (ALUResultW, ReadDataW, PCPlus4W, ResultSrcW, ResultW);

assign Result      = ResultW;
assign PCW         = PCPlus4W - 32'd4;    



hazard_unit hu (
    .Rs1D(Rs1D_h), .Rs2D(Rs2D),
    .Rs1E(Rs1E), .Rs2E(Rs2E), .RdE(RdE),
    .RdM(RdM), .RdW(RdW),
    .RegWriteM(RegWriteM), .RegWriteW(RegWriteW),
    .ResultSrcE0(ResultSrcE[0]),
    .PCSrcE(PCSrcE),
    .ForwardAE(ForwardAE), .ForwardBE(ForwardBE),
    .StallF(StallF), .StallD(StallD),
    .FlushD(FlushD), .FlushE(FlushE)
);

endmodule