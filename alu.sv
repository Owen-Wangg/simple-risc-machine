module ALU(Ain,Bin,ALUop,out,Z, N, V);
    input [15:0] Ain, Bin;
    input [1:0] ALUop;
    output reg [15:0] out;
    output reg Z, N, V;

    always @(*) begin
        // ALU operations
        case(ALUop)
            2'b00: begin
                out = Ain + Bin;    // Addition
                V = (!Ain[15] && !Bin[15] && out[15]) || (Ain[15] && Bin[15] && !out[15]);
            end
            2'b01: begin
                out = Ain - Bin;    // Subtraction
                V = (!Ain[15] && Bin[15] && out[15]) || (Ain[15] && !Bin[15] && !out[15]);
            end
            2'b10: begin
                out = Ain & Bin;    // Bitwise AND
                V = 1'b0;           // No overflow for AND
            end
            2'b11: begin
                out = ~Bin;         // Bitwise NOT of Bin
                V = 1'b0;              // No overflow for NOT
            end
            default: out = 16'bx;      // Undefined for invalid ALUop
        endcase

    end

    assign Z = (out == 16'b0) ? 1'b1 : 1'b0;
    assign N = out[15];

endmodule