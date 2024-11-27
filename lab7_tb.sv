module lab7_my_tb;
  reg [3:0] KEY;
  reg [9:0] SW;
  wire [9:0] LEDR; 
  wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
  reg err;

  lab7_top DUT(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);

  initial forever begin
    KEY[0] = 0; #5;
    KEY[0] = 1; #5;
  end

  initial begin
    err = 0;
    KEY[1] = 1'b0; // reset asserted
    // check if program can be found loaded in memory
    if (DUT.MEM.mem[0] !== 16'b1101000000001000) begin err = 1; $display("FAILED: mem[0] wrong"); $stop; end
    if (DUT.MEM.mem[1] !== 16'b0110000000000000) begin err = 1; $display("FAILED: mem[1] wrong"); $stop; end
    if (DUT.MEM.mem[2] !== 16'b0110000001000000) begin err = 1; $display("FAILED: mem[2] wrong"); $stop; end
    if (DUT.MEM.mem[3] !== 16'b1100000001101010) begin err = 1; $display("FAILED: mem[3] wrong"); $stop; end
    if (DUT.MEM.mem[4] !== 16'b1101000100001001) begin err = 1; $display("FAILED: mem[4] wrong"); $stop; end
    if (DUT.MEM.mem[5] !== 16'b0110000100100000) begin err = 1; $display("FAILED: mem[5] wrong"); $stop; end
    if (DUT.MEM.mem[6] !== 16'b1000000101100000) begin err = 1; $display("FAILED: mem[6] wrong"); $stop; end
    if (DUT.MEM.mem[7] !== 16'b1110000000000000) begin err = 1; $display("FAILED: mem[7] wrong"); $stop; end
    if (DUT.MEM.mem[8] !== 16'b0000000101000000) begin err = 1; $display("FAILED: mem[8] wrong"); $stop; end
    if (DUT.MEM.mem[9] !== 16'b0000000100000000) begin err = 1; $display("FAILED: mem[9] wrong"); $stop; end

    @(negedge KEY[0]); // wait until next falling edge of clock

    KEY[1] = 1'b1; // reset de-asserted, PC still undefined

    #10; // waiting for RST state to cause reset of PC

    if (DUT.CPU.PC !== 9'b0) begin err = 1; $display("FAILED: PC is not reset to zero."); $stop; end

    // Simulate switches input
    SW = 10'b0000001010; // Example value of 10 on SW0-SW7

     // Test sequence for each instruction
    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h1) begin err = 1; $display("FAILED: PC should be 1."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h2) begin err = 1; $display("FAILED: PC should be 2."); $stop; end
    
    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h3) begin err = 1; $display("FAILED: PC should be 3."); $stop; end
    if (DUT.CPU.DP.REGFILE.R0 !== 16'h140) begin err = 1; $display("FAILED: R0 should be 0x140."); $stop; end
    
    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h4) begin err = 1; $display("FAILED: PC should be 4."); $stop; end
    if (DUT.CPU.DP.REGFILE.R2 !== 16'h000A) begin err = 1; $display("FAILED: R2 should be 10 (from SW input)."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h5) begin err = 1; $display("FAILED: PC should be 5."); $stop; end
    if (DUT.CPU.DP.REGFILE.R3 !== 16'h0014) begin err = 1; $display("FAILED: R3 should be 20 (2*R2)."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h6) begin err = 1; $display("FAILED: PC should be 6."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (DUT.CPU.PC !== 9'h7) begin err = 1; $display("FAILED: PC should be 7 (HALT)."); $stop; end
    if (DUT.CPU.DP.REGFILE.R1 !== 16'h100) begin err = 1; $display("FAILED: R1 should be 0x100 (LEDR_BASE)."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);
    if (LEDR[7:0] !== 8'h14) begin err = 1; $display("FAILED: LEDR should display R3 value (20)."); $stop; end


    // NOTE: if HALT is working, PC won't change again...

    if (~err) $display("INTERFACE OK");
    $stop;
  end
endmodule