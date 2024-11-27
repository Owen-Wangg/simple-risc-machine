module instruction_decoder(
    input [15:0] instruction,
    input [2:0] nsel,
    output [2:0] opcode,
    output [1:0] ALUop,
    output [15:0] sximm5, sximm8,
    output [1:0] shift,
    output reg [2:0] readnum, writenum
);
    // Extract instruction fields
    wire [2:0] Rm, Rd, Rn;
    
    assign opcode = instruction[15:13];
    assign ALUop = instruction[12:11];
    assign shift = instruction[4:3];
    
    // Register fields - ensure correct bit positions
    assign Rm = instruction[2:0];    // Bits 2:0
    assign Rd = instruction[7:5];    // Bits 7:5
    assign Rn = instruction[10:8];   // Bits 10:8
    
    // Sign extension
    assign sximm8 = {{8{instruction[7]}}, instruction[7:0]};
    assign sximm5 = {{11{instruction[4]}}, instruction[4:0]};
    
    // Register selection multiplexing
    always @(*) begin
        case(nsel)
            3'b001: begin
                readnum = Rn;
                writenum = Rn;
            end
            3'b010: begin
                readnum = Rd;
                writenum = Rd;
            end
            3'b100: begin
                readnum = Rm;
                writenum = Rm;
            end
            default: begin
                readnum = 3'bxxx;
                writenum = 3'bxxx;
            end
        endcase
    end
endmodule