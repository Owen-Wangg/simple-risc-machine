module cpu_tb();
    reg clk, reset;
    reg [15:0] read_data, mdata;
    wire [15:0] write_data;
    wire N, V, Z;
    wire [1:0] mem_cmd;
    wire [8:0] mem_addr;
    reg err;

    cpu DUT(
        .clk(clk), 
        .reset(reset), 
        .read_data(read_data), 
        .mdata(mdata),
        .write_data(write_data), 
        .N(N), 
        .V(V), 
        .Z(Z),
        .mem_cmd(mem_cmd),
        .mem_addr(mem_addr)
    );

    initial begin
        clk = 0; #5;
    forever begin
      clk = 1; #5;
      clk = 0; #5;
    end
     end

  initial begin
    err = 0;
    reset = 1; 
    read_data = 16'b0;
    mdata = 16'b0;
    #10;
    reset = 0; 
    #10;

    //MOV R0, #7
    read_data = 16'b1101000000000111;
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R0 !== 16'h7) begin
      err = 1;
      $display("FAILED: MOV R0, #7");
      $display("Expected 7 got %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b1101000100000010;  //MOV R1, #2
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R1 !== 16'h2) begin
      err = 1;
      $display("FAILED: MOV R1, #2");
      $display("Expected 2 got %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b110_10_010_00000000;  //MOV R2, #0
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R2 !== 16'h0) begin
      err = 1;
      $display("FAILED: MOV R2, #0");
      $display("Expected 0 got %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b101_00_001_010_01_000; //ADD R2, R1, R0, LSL#1
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R2 !== 16'h10) begin
      err = 1;
      $display("FAILED: ADD R2, R1, R0, LSL#1");
      $display("Expected 16 got %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b110_00_000_011_01_000; //MOV R3, R0, LSL#1
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R3 !== 16'hE) begin
      err = 1;
      $display("FAILED: MOV R3, R0, LSL#1");
      $display("Expected 14 got %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b110_00_000_100_00_000; //MOV R4, R0
    #10;
    repeat(15) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R4 !== 16'h7) begin
      err = 1;
      $display("FAILED: MOV R4, R0");
      $display("Expected 7 got %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b101_11_000_101_00_000; //MVN R5, R0
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R5 !== 16'b1111111111111000) begin
      err = 1;
      $display("FAILED: MVN R5, R0 ");
      $display("Expected 65528 got %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end    

    @(negedge clk);
    read_data = 16'b101_10_001_110_01_000; //AND R6, R1, R0, LSL#1
    #10;
    repeat(15) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.REGFILE.R6 !== 16'b0000000000000010) begin
      err = 1;
      $display("FAILED: AND R6, R1, R0, LSL#1");
      $display("Expected 2 got %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R0: %d", cpu_tb.DUT.DP.REGFILE.R0);
      $display("R1: %d", cpu_tb.DUT.DP.REGFILE.R1);
      $display("R2: %d", cpu_tb.DUT.DP.REGFILE.R2);
      $display("R3: %d", cpu_tb.DUT.DP.REGFILE.R3);
      $display("R4: %d", cpu_tb.DUT.DP.REGFILE.R4);
      $display("R5: %d", cpu_tb.DUT.DP.REGFILE.R5);
      $display("R6: %d", cpu_tb.DUT.DP.REGFILE.R6);
      $display("R7: %d", cpu_tb.DUT.DP.REGFILE.R7);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b101_01_000_000_10_011; //CMP R0, R3, LSR#1
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.ALU.Z !== 1'b1) begin
      err = 1;
      $display("FAILED: CMP R0, R3, LSR#1");
      $display("Expected 1 got %d", cpu_tb.DUT.DP.ALU.Z);
      $display("Z: %d", cpu_tb.DUT.DP.ALU.Z);
      $display("N: %d", cpu_tb.DUT.DP.ALU.N);
      $display("V: %d", cpu_tb.DUT.DP.ALU.V);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b101_01_000_000_00_011; //CMP R0, R3
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.ALU.N !== 1'b1) begin
      err = 1;
      $display("FAILED: CMP R0, R3");
      $display("Expected 1 got %d", cpu_tb.DUT.DP.ALU.N);
      $display("Z: %d", cpu_tb.DUT.DP.ALU.Z);
      $display("N: %d", cpu_tb.DUT.DP.ALU.N);
      $display("V: %d", cpu_tb.DUT.DP.ALU.V);
      $stop;
    end

    @(negedge clk);
    read_data = 16'b101_01_000_000_00_011; //CMP R0, R3
    #10;
    repeat(10) @(posedge clk);
    #10;
    if (cpu_tb.DUT.DP.ALU.V !== 1'b0) begin
      err = 1;
      $display("FAILED: CMP R0, R3");
      $display("Expected 0 got %d", cpu_tb.DUT.DP.ALU.V);
      $display("Z: %d", cpu_tb.DUT.DP.ALU.Z);
      $display("N: %d", cpu_tb.DUT.DP.ALU.N);
      $display("V: %d", cpu_tb.DUT.DP.ALU.V);
      $stop;
    end

    if (~err) $display("INTERFACE OK");
    $stop;
  end
endmodule