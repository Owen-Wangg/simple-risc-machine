module datapath(
    input [15:0] datapath_in,
    input [15:0] mdata,
    input [8:0] PC,
    input [1:0] vsel,
    input [2:0] writenum, readnum,
    input write, clk, loada, loadb, loadc, asel, bsel, loads,
    input [1:0] ALUop, shift,
    output [2:0] status_out,
    output [15:0] datapath_out,
    input [15:0] sximm5
);

    // Internal wires
    wire [15:0] data_in;
    wire [15:0] data_out;
    wire [15:0] loadAout, loadBout;
    wire [15:0] AMultiplexer, BMultiplexer;
    wire [15:0] ALU_out, shifter_out;
    wire Z, N, V;

    // Input multiplexer (4-to-1)
    reg [15:0] mux_out;
    always @(*) begin
        case(vsel)
            2'b00: mux_out = datapath_out;
            2'b01: mux_out = {7'b0, PC};
            2'b10: mux_out = datapath_in;
            2'b11: mux_out = mdata;
            default: mux_out = datapath_in;
        endcase
    end
    assign data_in = mux_out;

    // Register file
    regfile REGFILE(
        .data_in(data_in),
        .writenum(writenum),
        .write(write),
        .readnum(readnum),
        .clk(clk),
        .data_out(data_out)
    );

    // Register A and B
    vDFFE #(16) AFF(.clk(clk), .en(loada), .in(data_out), .out(loadAout));
    vDFFE #(16) BFF(.clk(clk), .en(loadb), .in(data_out), .out(loadBout));

    // Shifter
    shifter Shifter(.in(loadBout), .shift(shift), .sout(shifter_out));

    // ALU input multiplexers
    assign AMultiplexer = asel ? 16'b0 : loadAout;
    assign BMultiplexer = bsel ? sximm5 : shifter_out;

    // ALU
    ALU ALU(
        .Ain(AMultiplexer),
        .Bin(BMultiplexer),
        .ALUop(ALUop),
        .out(ALU_out),
        .Z(Z),
        .N(N),
        .V(V)
    );

    // Output register C
    vDFFE #(16) CFF(.clk(clk), .en(loadc), .in(ALU_out), .out(datapath_out));

    // Status register
    vDFFE #(3) status_reg(
        .clk(clk),
        .en(loads),
        .in({Z, N, V}),
        .out(status_out)
    );
endmodule

module vDFFE(clk, en, in, out);
    parameter n = 1;  // Default width is 1 bit
    input clk, en;
    input [n-1:0] in;
    output reg [n-1:0] out;

    // Only update output when enabled
    always @(posedge clk) begin
        if (en) begin
            out <= in;
        end
    end
endmodule