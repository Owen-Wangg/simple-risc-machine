`define MNONE 2'b00
`define MREAD 2'b01
`define MWRITE 2'b10

module controller(
    input clk, reset,
    input [2:0] opcode,
    input [1:0] op,
    output reg [2:0] nsel,
    output reg loada, loadb, loadc, loads,
    output reg asel, bsel,
    output reg [1:0] vsel,
    output reg write,

    output reg load_pc, load_ir, addr_sel, reset_pc, load_addr,
    output reg [1:0] mem_cmd
);
    // State encoding
    reg [5:0] state;
    parameter [6:0] 
        DECODE      = 6'd1,  // Decode opcode and op to determine next state
        MOV_IMM     = 6'd2,  // Write immediate value to register
        MOV_R1      = 6'd3,  // Load source register Rm to B
        MOV_R2      = 6'd4,  // Compute shifted value into C
        MOV_R3      = 6'd5,  // Write shifted value to destination
        ADD_1       = 6'd6,  // Load first operand Rn to A
        ADD_2       = 6'd7,  // Load second operand Rm to B
        ADD_3       = 6'd8,  // Compute addition
        ADD_4       = 6'd9,  // Write sum to destination
        CMP_1       = 6'd10,  // Load first operand Rn to A
        CMP_2       = 6'd11,  // Load second operand Rm to B
        CMP_3       = 6'd12,  // Compute and set status flags
        AND_1       = 6'd13,  // Load first operand Rn to A
        AND_2       = 6'd14,  // Load second operand Rm to B
        AND_3       = 6'd15,  // Compute AND operation
        AND_4       = 6'd16,  // Write result to destination
        MVN_1       = 6'd17,  // Load operand Rm to B
        MVN_2       = 6'd18,  // Compute NOT operation
        MVN_3       = 6'd19,  // Write result to destination
        RST         = 6'd20,
        IF1         = 6'd21,
        IF2         = 6'd22,
        UPDATEPC    = 6'd23,
        LDR_1       = 6'd24, //nsel = 3'b001, loadA = 1
        LDR_2       = 6'd25, //asel = 0, bsel = 1, ALUop = 2'b00, loadc = 1
        LDR_3       = 6'd26, //load_addr = 1
        LDR_4       = 6'd27, //addr_sel = 0, mem_cmd = `MREAD
        LDR_5       = 6'd28,    //vsel = 11, nsel = 010, write = 1

        STR_1       = 6'd29,    //nsel = 001, loada = 1
        STR_2       = 6'd30,    //asel = 0, bsel 1, aluop = 00, loadc = 1
        STR_3       = 6'd31,    //load_addr = 1, nsel = 010
        STR_4       = 6'd32,    //addr_sel = 0, asel = 1, bsel = 0, aluop = 00, loadc = 1
        STR_5       = 6'd33,    //mem_cmd = `MWRITE
        HALT        = 6'd34;
        
    // Next state logic
    always @(posedge clk) begin
        if (reset)
            state <= RST;
        else begin
            case(state)
                RST:        state <= IF1;
                IF1:        state <= IF2;
                IF2:        state <= UPDATEPC;
                UPDATEPC:   state <= DECODE;
                
                DECODE: begin
                    case(opcode)
                        3'b110: begin // MOV
                            if (op == 2'b10)  // MOV immediate
                                state <= MOV_IMM;
                            else if (op == 2'b00)  // MOV register
                                state <= MOV_R1;
                        end
                        3'b101: begin // ALU ops
                            case(op)
                                2'b00: state <= ADD_1;  // ADD
                                2'b01: state <= CMP_1;  // CMP
                                2'b10: state <= AND_1;  // AND
                                2'b11: state <= MVN_1;  // MVN
                            endcase
                        end
                        3'b011: begin
                            if(op == 2'b00)
                                state <= LDR_1;
                        end
                        3'b100: begin
                            if(op == 2'b00)
                                state <= STR_1;
                        end
                        3'b111: begin
                            state <= HALT;
                        end
                        default: state <= IF1;
                    endcase
                end

                // MOV states
                MOV_IMM:    state <= IF1;
                MOV_R1:     state <= MOV_R2;
                MOV_R2:     state <= MOV_R3;
                MOV_R3:     state <= IF1;

                // ADD states
                ADD_1:      state <= ADD_2;
                ADD_2:      state <= ADD_3;
                ADD_3:      state <= ADD_4;
                ADD_4:      state <= IF1;

                // CMP states
                CMP_1:      state <= CMP_2;
                CMP_2:      state <= CMP_3;
                CMP_3:      state <= IF1;

                // AND states
                AND_1:      state <= AND_2;
                AND_2:      state <= AND_3;
                AND_3:      state <= AND_4;
                AND_4:      state <= IF1;

                // MVN states
                MVN_1:      state <= MVN_2;
                MVN_2:      state <= MVN_3;
                MVN_3:      state <= IF1;

                // LDR states
                LDR_1:      state <= LDR_2;
                LDR_2:      state <= LDR_3;
                LDR_3:      state <= LDR_4;
                LDR_4:      state <= LDR_5;
                LDR_5:      state <= IF1;

                // STR states
                STR_1:      state <= STR_2;
                STR_2:      state <= STR_3;
                STR_3:      state <= STR_4;
                STR_4:      state <= STR_5;
                STR_5:      state <= IF1;

                HALT:       state <= HALT;

                default:    state <= IF1;
            endcase
        end
    end

    // Output logic
    always @(*) begin
        // Default values
        {loada, loadb, loadc, loads, asel, bsel, write} = 7'b0;
        vsel = 2'b00;
        nsel = 3'b000;

        {load_pc, load_ir, addr_sel, reset_pc, load_addr} = 1'b0;
        mem_cmd = 2'b00;

        case(state)
            
            RST: begin
                reset_pc = 1;
                load_pc = 1;
            end

            IF1: begin
                addr_sel = 1;
                mem_cmd = `MREAD;
            end

            IF2: begin
                addr_sel = 1;
                load_ir = 1;
                mem_cmd = `MREAD;
            end

            UPDATEPC: begin
                load_pc = 1;
            end

            LDR_1: begin
                loada = 1;
                nsel = 3'b001; //Select Rn
            end
            LDR_2: begin
                loadc = 1;
                asel = 0;
                bsel = 1;
            end
            LDR_3: begin
                load_addr = 1;
            end
            LDR_4: begin
                addr_sel = 0;
                mem_cmd = `MREAD;
            end
            LDR_5: begin
                vsel = 2'b11;
                nsel = 3'b010;  //Select Rd
                write = 1;
                mem_cmd = `MREAD;
            end

            STR_1: begin
                nsel = 3'b001;
                loada = 1;
            end
            STR_2: begin
                asel = 0;
                bsel = 1;
                loadc = 1;
            end
            STR_3: begin
                load_addr = 1;
                nsel = 3'b010;
                loadb = 1;
            end
            STR_4: begin
                addr_sel = 0;
                asel = 1;
                bsel = 0;
                loadc = 1;
            end
            STR_5: begin
                mem_cmd = `MWRITE;
            end

            // MOV immediate
            MOV_IMM: begin
                nsel = 3'b001;    // Select Rn
                vsel = 2'b10;     // Select immediate value
                write = 1'b1;     // Enable register write
            end

            // MOV register states
            MOV_R1: begin
                nsel = 3'b100;    // Select Rm
                loadb = 1'b1;     // Load value into B
            end
            MOV_R2: begin
                loadc = 1'b1;     // Load shifted value into C
                asel = 1'b1;      // Select 0 for A input
                bsel = 1'b0;      // Select shifted value for B input
            end
            MOV_R3: begin
                nsel = 3'b010;    // Select Rd
                vsel = 2'b00;     // Select ALU output
                write = 1'b1;     // Enable register write
            end

            // ADD states
            ADD_1: begin
                nsel = 3'b001;    // Select Rn
                loada = 1'b1;     // Load first operand
            end
            ADD_2: begin
                nsel = 3'b100;    // Select Rm
                loadb = 1'b1;     // Load second operand
            end
            ADD_3: begin
                loadc = 1'b1;     // Store ALU result
                asel = 1'b0;      // Use A register
                bsel = 1'b0;      // Use shifted B register
            end
            ADD_4: begin
                nsel = 3'b010;    // Select Rd
                vsel = 2'b00;     // Select ALU output
                write = 1'b1;     // Enable register write
            end

            // CMP states
            CMP_1: begin
                nsel = 3'b001;    // Select Rn
                loada = 1'b1;     // Load first operand
            end
            CMP_2: begin
                nsel = 3'b100;    // Select Rm
                loadb = 1'b1;     // Load second operand
            end
            CMP_3: begin
                loads = 1'b1;     // Load status register
                asel = 1'b0;      // Use A register
                bsel = 1'b0;      // Use shifted B register
            end

            // AND states
            AND_1: begin
                nsel = 3'b001;    // Select Rn
                loada = 1'b1;     // Load first operand
            end
            AND_2: begin
                nsel = 3'b100;    // Select Rm
                loadb = 1'b1;     // Load second operand
            end
            AND_3: begin
                loadc = 1'b1;     // Store ALU result
                asel = 1'b0;      // Use A register
                bsel = 1'b0;      // Use shifted B register
            end
            AND_4: begin
                nsel = 3'b010;    // Select Rd
                vsel = 2'b00;     // Select ALU output
                write = 1'b1;     // Enable register write
            end

            // MVN states
            MVN_1: begin
                nsel = 3'b100;    // Select Rm
                loadb = 1'b1;     // Load operand
            end
            MVN_2: begin
                loadc = 1'b1;     // Store ALU result
                asel = 1'b1;      // Use 0 for A input
                bsel = 1'b0;      // Use shifted B register
            end
            MVN_3: begin
                nsel = 3'b010;    // Select Rd
                vsel = 2'b00;     // Select ALU output
                write = 1'b1;     // Enable register write
            end
        endcase
    end
endmodule