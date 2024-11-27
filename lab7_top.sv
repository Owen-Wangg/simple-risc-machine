`define MNONE 2'b00
`define MREAD 2'b01
`define MWRITE 2'b10

module lab7_top(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);
  input [3:0] KEY;
  input [9:0] SW;
  output [9:0] LEDR;
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

  wire clk = ~KEY[0];
  wire reset = ~KEY[1];
  wire [8:0] mem_addr;
  wire [15:0] write_data, dout;
  reg [15:0] read_data;
  reg msel, readsel, writesel, write;
  wire [1:0] mem_cmd;

  assign write = (msel & writesel);

  RAM #(.data_width(16), .addr_width(8), .filename("data.txt")) MEM(
      .clk(clk),
      .read_address(mem_addr[7:0]),
      .write_address(mem_addr[7:0]),  
      .write(write),
      .din(write_data),
      .dout(dout)
  );

  // Wire and Reg for switches and LEDs
  wire [7:0] switch_data = SW[7:0];
  

  // LED output logic
  wire led_enable = (mem_cmd == `MWRITE) & (mem_addr == 9'h100);

  vDFFE #(8) led_reg(
      .clk(clk),
      .en(led_enable),
      .in(write_data[7:0]),
      .out(LEDR[7:0])
  );

  assign LEDR[9:8] = 2'b00; // Unused LEDs

  // Memory read data multiplexing
  always @(*) begin
    case ({mem_cmd, mem_addr})
        {`MREAD, 9'h140}: read_data = {8'b0, switch_data};  // Direct switch read
        default: read_data = (msel & readsel) ? dout : {16{1'bz}};
    endcase
  end

  //assign read_data = (msel & readsel) ? dout : {16{1'bz}};

  
  assign msel = (mem_addr[8] == 1'b0) ? 1'b1: 1'b0;
  assign readsel =  (mem_cmd == `MREAD) ? 1'b1: 1'b0;
  assign writesel = (mem_cmd == `MWRITE) ? 1'b1: 1'b0;

  cpu CPU(
      .clk(clk),
      .reset(reset),
      .read_data(read_data),
      .mdata(read_data),
      .write_data(write_data),
      .N(N),
      .V(V),
      .Z(Z),
      .mem_addr(mem_addr),
      .mem_cmd(mem_cmd)
  );

  
  assign HEX5 = 7'b1111111;  // blank
  assign HEX4 = 7'b1000111;  // L
  assign HEX3 = 7'b0001000;  // A
  assign HEX2 = 7'b0000011;  // b
  assign HEX1 = 7'b1111111;  // blank
  assign HEX0 = 7'b1111000;  // 7


endmodule

module RAM(clk,read_address,write_address,write,din,dout);
  parameter data_width = 32; 
  parameter addr_width = 4;
  parameter filename = "data.txt";

  input clk;
  input [addr_width-1:0] read_address, write_address;
  input write;
  input [data_width-1:0] din;
  output [data_width-1:0] dout;
  reg [data_width-1:0] dout;

  reg [data_width-1:0] mem [2**addr_width-1:0];

  initial $readmemb(filename, mem);

  always @ (posedge clk) begin
    if (write)
      mem[write_address] <= din;
    dout <= mem[read_address]; // dout doesn't get din in this clock cycle 
                               // (this is due to Verilog non-blocking assignment "<=")
  end 
endmodule