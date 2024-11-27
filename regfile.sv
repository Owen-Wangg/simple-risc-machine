module regfile(data_in,writenum,write,readnum,clk,data_out);
    input [15:0] data_in;
    input [2:0] writenum, readnum;
    input write, clk;
    output reg [15:0] data_out;

    // Internal wires
    wire [15:0] R0, R1, R2, R3, R4, R5, R6, R7;  // Register outputs

    // 3:8 decoder implementation for write selection
    wire [7:0] write_enable;  // Individual write enable signals for each register
    
    // Generate write enable signals by combining decoder output with write signal
    assign write_enable[0] = (writenum == 3'b000) & write;
    assign write_enable[1] = (writenum == 3'b001) & write;
    assign write_enable[2] = (writenum == 3'b010) & write;
    assign write_enable[3] = (writenum == 3'b011) & write;
    assign write_enable[4] = (writenum == 3'b100) & write;
    assign write_enable[5] = (writenum == 3'b101) & write;
    assign write_enable[6] = (writenum == 3'b110) & write;
    assign write_enable[7] = (writenum == 3'b111) & write;
    
    // Instantiate the eight 16-bit registers
    vDFFE #(16) R0_reg(.clk(clk), .en(write_enable[0]), .in(data_in), .out(R0));
    vDFFE #(16) R1_reg(.clk(clk), .en(write_enable[1]), .in(data_in), .out(R1));
    vDFFE #(16) R2_reg(.clk(clk), .en(write_enable[2]), .in(data_in), .out(R2));
    vDFFE #(16) R3_reg(.clk(clk), .en(write_enable[3]), .in(data_in), .out(R3));
    vDFFE #(16) R4_reg(.clk(clk), .en(write_enable[4]), .in(data_in), .out(R4));
    vDFFE #(16) R5_reg(.clk(clk), .en(write_enable[5]), .in(data_in), .out(R5));
    vDFFE #(16) R6_reg(.clk(clk), .en(write_enable[6]), .in(data_in), .out(R6));
    vDFFE #(16) R7_reg(.clk(clk), .en(write_enable[7]), .in(data_in), .out(R7));

    // Multiplexer for read selection
    always @(*) begin
        case(readnum)
            3'b000: data_out = R0;
            3'b001: data_out = R1;
            3'b010: data_out = R2;
            3'b011: data_out = R3;
            3'b100: data_out = R4;
            3'b101: data_out = R5;
            3'b110: data_out = R6;
            3'b111: data_out = R7;
            default: data_out = 16'b0;
        endcase
    end
endmodule