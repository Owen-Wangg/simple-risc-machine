module cpu(clk, reset, read_data, mdata, write_data, N, V, Z, mem_cmd, mem_addr);
    input clk, reset;
    input [15:0] read_data, mdata;
    output [15:0] write_data;
    output N, V, Z;
    output reg [1:0] mem_cmd;
    output [8:0] mem_addr;


    // Instruction Register wires
    wire [15:0] IR;
    wire [2:0] nsel;
    
    // Decoder output wires
    wire [2:0] opcode, readnum, writenum;
    wire [1:0] ALUop, shift;
    wire [15:0] sximm8, sximm5;
    
    // Controller output wires
    wire loada, loadb, loadc, loads, asel, bsel, write;
    wire [1:0] vsel;

    wire load_pc, load_ir, addr_sel, reset_pc, load_addr;

    wire [8:0] PC;

    // Instruction Register
    vDFFE #(16) instruction_reg(
        .clk(clk),
        .en(load_ir),
        .in(read_data),
        .out(IR)
    );

    // Instruction Decoder
    instruction_decoder decoder(
        .instruction(IR),
        .nsel(nsel),
        .opcode(opcode),
        .ALUop(ALUop),
        .sximm5(sximm5),
        .sximm8(sximm8),
        .shift(shift),
        .readnum(readnum),
        .writenum(writenum)
    );

    // State Machine Controller
    controller FSM(
        .clk(clk),
        .reset(reset),
        .opcode(opcode),
        .op(ALUop),
        .nsel(nsel),
        .loada(loada),
        .loadb(loadb),
        .loadc(loadc),
        .loads(loads),
        .asel(asel),
        .bsel(bsel),
        .vsel(vsel),
        .write(write),
        .load_ir(load_ir),
        .addr_sel(addr_sel),
        .reset_pc(reset_pc),
        .mem_cmd(mem_cmd),
        .load_addr(load_addr),
        .load_pc(load_pc)
    );

    // Datapath
    datapath DP(
        .clk(clk),
        .readnum(readnum),
        .vsel(vsel),
        .loada(loada),
        .loadb(loadb),
        .loadc(loadc),
        .loads(loads),
        .shift(shift),
        .asel(asel),
        .bsel(bsel),
        .ALUop(ALUop),
        .write(write),
        .writenum(writenum),
        .datapath_in(sximm8),
        .mdata(read_data),
        .PC(PC),
        .status_out({Z, N, V}),
        .datapath_out(write_data),
        .sximm5(sximm5)
    );

    wire [8:0] next_pc;
    
    assign next_pc = (reset_pc == 1) ? 9'b0 : (PC + 1);
    

    // Program Counter
    vDFFE #(9) program_counter(
        .clk(clk),
        .en(load_pc),
        .in(next_pc),
        .out(PC)
    );

    wire [8:0] address;
    assign mem_addr = (addr_sel == 1) ? PC : address;

    
    vDFFE #(9) data_address(
        .clk(clk),
        .en(load_addr),
        .in(write_data[8:0]),
        .out(address)
    );


endmodule