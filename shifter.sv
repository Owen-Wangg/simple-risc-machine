module shifter(in,shift,sout);
    input [15:0] in;
    input [1:0] shift;
    output reg [15:0] sout;
    
    always @(*) begin
        case(shift)
            2'b00: sout = in;
            2'b01: sout = in << 1;  //shifting to left by 1 bit
            2'b10: sout = in >> 1;  //shifting to right by 1 bit
            2'b11: begin
                sout [14:0] = in >> 1;  //shifting to right by 1 bit
                sout[15] = in [15];     //replacing MSB
            end
        endcase
    end
endmodule