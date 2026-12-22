// alu_decoder.v

module alu_decoder (
    input            op5,
    input  [2:0]     funct3,
    input            funct7b5,
    input  [1:0]     ALUOp,
    output reg [3:0] ALUControl
);

always @(*) begin

    case (ALUOp)

        // Load / Store / AUIPC
        2'b00:
            ALUControl = 4'b0000; // ADD

        // Branch
        2'b01: begin
            case (funct3)
                3'b000: ALUControl = 4'b0001; // BEQ
                3'b001: ALUControl = 4'b0001; // BNE
                3'b100: ALUControl = 4'b0100; // BLT
                3'b101: ALUControl = 4'b0100; // BGE
                3'b110: ALUControl = 4'b1001; // BLTU
                3'b111: ALUControl = 4'b1001; // BGEU
                default: ALUControl = 4'b0001;
            endcase
        end

        // R-type / I-type ALU
        2'b10: begin

            case (funct3)

                3'b000: begin
                    if (funct7b5 && op5)
                        ALUControl = 4'b0001; // SUB
                    else
                        ALUControl = 4'b0000; // ADD / ADDI
                end

                3'b001:
                    ALUControl = 4'b0110; // SLL / SLLI

                3'b010:
                    ALUControl = 4'b0100; // SLT / SLTI

                3'b011:
                    ALUControl = 4'b1001; // SLTU / SLTIU

                3'b100:
                    ALUControl = 4'b0101; // XOR / XORI

                3'b101: begin
                    if (funct7b5)
                        ALUControl = 4'b1000; // SRA / SRAI
                    else
                        ALUControl = 4'b0111; // SRL / SRLI
                end

                3'b110:
                    ALUControl = 4'b0011; // OR / ORI

                3'b111:
                    ALUControl = 4'b0010; // AND / ANDI

                default:
                    ALUControl = 4'b0000;

            endcase
        end

        default:
            ALUControl = 4'b0000;

    endcase
end

endmodule