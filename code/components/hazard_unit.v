// hazard_unit.v - purely combinational (no clock, no state)
//


module hazard_unit (
    input  [4:0] Rs1D, Rs2D,          
    input  [4:0] Rs1E, Rs2E, RdE,     
    input  [4:0] RdM,  RdW,          
    input        RegWriteM, RegWriteW,
    input        ResultSrcE0,         
    input        PCSrcE,             
    output reg [1:0] ForwardAE, ForwardBE,
    output       StallF, StallD,
    output       FlushD, FlushE
);


always @(*) begin
    // A
    if      (RegWriteM && (RdM != 5'b0) && (RdM == Rs1E)) ForwardAE = 2'b10;
    else if (RegWriteW && (RdW != 5'b0) && (RdW == Rs1E)) ForwardAE = 2'b01;
    else                                                  ForwardAE = 2'b00;

    //  B
    if      (RegWriteM && (RdM != 5'b0) && (RdM == Rs2E)) ForwardBE = 2'b10;
    else if (RegWriteW && (RdW != 5'b0) && (RdW == Rs2E)) ForwardBE = 2'b01;
    else                                                  ForwardBE = 2'b00;
end


wire lwStall = ResultSrcE0 && (RdE != 5'b0) && ((RdE == Rs1D) || (RdE == Rs2D));

assign StallF = lwStall;
assign StallD = lwStall;


assign FlushD = PCSrcE;
assign FlushE = lwStall | PCSrcE;

endmodule