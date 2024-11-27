module datapath_tb();
    // Inputs
    reg clk, write, loada, loadb, loadc, asel, bsel, loads;
    reg [15:0] datapath_in, mdata, sximm5;
    reg [8:0] PC;  // Changed from 8-bit to 9-bit to match module
    reg [1:0] vsel, ALUop, shift;
    reg [2:0] writenum, readnum;
    
    // Outputs
    wire [2:0] status_out;
    wire [15:0] datapath_out;
    
    // Error flag
    reg err;

    // Instantiate datapath module
    datapath DUT(
        .clk(clk),
        .write(write),
        .loada(loada),
        .loadb(loadb),
        .loadc(loadc),
        .asel(asel),
        .bsel(bsel),
        .loads(loads),
        .datapath_in(datapath_in),
        .mdata(mdata),
        .sximm5(sximm5),
        .PC(PC),
        .vsel(vsel),
        .ALUop(ALUop),
        .shift(shift),
        .writenum(writenum),
        .readnum(readnum),
        .status_out(status_out),
        .datapath_out(datapath_out)
    );

    // Clock generation
    initial begin
        clk = 0; #5;
        forever begin
            clk = 1; #5;
            clk = 0; #5;
        end
    end

    // Test cases
    initial begin
        err = 0;
        
        // Initialize inputs
        write = 0;
        loada = 0;
        loadb = 0;
        loadc = 0; 
        asel = 0;
        bsel = 0;
        loads = 0;
        datapath_in = 16'b0;
        mdata = 16'b0;
        sximm5 = 16'b0;
        PC = 9'b0;
        vsel = 2'b0;
        ALUop = 2'b0;
        shift = 2'b0;
        writenum = 3'b0;
        readnum = 3'b0;
        
        // Wait a few clock cycles
        @(negedge clk);
        @(negedge clk);

        // Test 1: Input Multiplexer (vsel) Functionality
        // First, write a known value to R3
        @(negedge clk);
        datapath_in = 16'hABCD;
        vsel = 2'b10;  // Write datapath_in
        writenum = 3'b011;  // R3
        write = 1;
        #10;
        write = 0;

        // Load R3 to Register A and B
        @(negedge clk);
        readnum = 3'b011;
        loada = 1;
        loadb = 1;
        #10;
        loada = 0;
        loadb = 0;

        // Perform an ALU operation to set datapath_out
        @(negedge clk);
        asel = 0;  // Select loadAout
        bsel = 0;  // Select shifter output
        ALUop = 2'b00;  // Addition
        loadc = 1;
        #10;
        loadc = 0;

        // Now try writing datapath_out
        @(negedge clk);
        vsel = 2'b00;  // Select datapath_out
        writenum = 3'b100;  // R4
        write = 1;
        #10;
        write = 0;

        // Verify datapath_out was written
        @(negedge clk);
        readnum = 3'b100;
        #10;
        if (DUT.REGFILE.data_out !== 16'h579A) begin  // Expect ABCD + (ABCD << 1)
            err = 1;
            $display("ERROR: vsel datapath_out test failed");
            $display("Expected: %h, Got: %h", 16'h579A, DUT.REGFILE.data_out);
        end

        // Test 2: PC input source 
        @(negedge clk);
        PC = 9'b101010101;  // Arbitrary PC value
        vsel = 2'b01;  // Select PC
        writenum = 3'b101;  // R5
        write = 1;
        #10;
        write = 0;
        
        @(negedge clk);
        readnum = 3'b101;
        #10;
        if (DUT.REGFILE.data_out !== {7'b0, PC}) begin
            err = 1;
            $display("ERROR: vsel PC input test failed");
            $display("Expected: %h, Got: %h", {7'b0, PC}, DUT.REGFILE.data_out);
        end

        // Test 3: Memory Data input (mdata)
        @(negedge clk);
        mdata = 16'hFEED;
        vsel = 2'b11;  // Select mdata
        writenum = 3'b110;  // R6
        write = 1;
        #10;
        write = 0;
        
        @(negedge clk);
        readnum = 3'b110;
        #10;
        if (DUT.REGFILE.data_out !== 16'hFEED) begin
            err = 1;
            $display("ERROR: vsel mdata input test failed");
        end

        

        // Final error check
        #10;
        if (!err)
            $display("All tests passed!");
        else
            $display("Some tests failed!");
            
        $stop;
    end
endmodule