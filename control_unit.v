//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Control Unit for 8-bit CPU, SAP-1 based (extended with logic operations,
//--               jumps and flags)
//-- File        : control_unit.v
//-- Author      : Anshuman Srivastava
//-- Version     : 3.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- This Control Unit implements a 6-state Finite State Machine (FSM) to
//-- orchestrate a von Neumann SAP-1 style CPU. It uses a shared 8-bit main
//-- data bus and a 16-byte memory (4-bit addresses, 0-15). To prevent bus
//-- collisions, every transfer on the bus is sequenced into its own clock
//-- cycle, and only one source drives the bus at a time.
//--
//-- Instruction format: [ opcode (4 bits) | operand (4 bits) ]
//--   The operand is either a memory address (0-15), a jump target (0-15),
//--   or an immediate value (0-15), depending on the instruction.
//--
//-- States:
//--   - fetch1    : PC sends the address to MAR via the main bus.
//--   - fetch2    : RAM outputs the instruction to IR; PC increments.
//--   - decode    : Opcode settles in IR and the FSM prepares to branch on it.
//--   - execute_1 : Instruction-dependent first execute step (see below).
//--   - execute_2 : RAM outputs data (to Register B, or Accumulator for LDA);
//--                 for STA, the Accumulator is written to RAM.
//--   - execute_3 : ALU calculates and its result goes to the Accumulator.
//--
//-- Execution flow per instruction:
//--   NOP, HLT            : execute_1 only (HLT stays in execute_1 forever).
//--   LDI                 : execute_1 - IR operand -> Accumulator.
//--   NOT                 : execute_1 - ALU inverts Accumulator -> Accumulator.
//--   OUT                 : execute_1 - Accumulator -> output register.
//--   JMP, JZ, JC         : execute_1 - IR operand -> PC (JZ/JC jump only if
//--                         the saved zero/carry flag is set, otherwise the
//--                         PC is left unchanged).
//--   LDA                 : execute_1 - IR operand -> MAR.
//--                         execute_2 - RAM -> Accumulator.
//--   STA                 : execute_1 - IR operand -> MAR.
//--                         execute_2 - Accumulator -> RAM.
//--   ADD, SUB, AND,
//--   OR, XOR             : execute_1 - IR operand -> MAR.
//--                         execute_2 - RAM -> Register B.
//--                         execute_3 - ALU(A, B) -> Accumulator.
//--   CMP                 : same as SUB, but the result is not written back
//--                         to the Accumulator (only used to set the flags).
//--
//-- Flags:
//--   The zero and carry flags are computed by the ALU and saved inside this
//--   module (saved_z, saved_c) at the clock edge that ends the cycle in which
//--   update_flags is high. They are updated by ADD, SUB, AND, OR, XOR, NOT
//--   and CMP. LDA, LDI, STA and OUT do not change them. JZ and JC test the
//--   saved flags, not the live ALU outputs, so a flag set by one instruction
//--   remains valid until the next flag-updating instruction.
//--
//-- Notes:
//--   - PC and MAR are 4 bits wide. The PC wraps after address 15, so every
//--     program must end with HLT.
//--   - Program and data share the same 16 bytes of memory.
//--   - LDI can only load values 0-15 (4-bit operand).
//--   - Memory is assumed to return data in the same cycle in which mem_read
//--     is high, using the address latched in MAR on the previous clock edge.
//--   - The ALU must derive z_flag and c_flag from its internal result (not
//--     from the main bus), because CMP does not drive the bus.
//--   - Outputs are combinational (Moore-style with opcode dependence); the
//--     state register and the saved flags are clocked. Reset is synchronous.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module control_unit
(
    //inputs
    input clk,                  //clock
    input rst,                  //reset
    input [3:0] opcode,         //from the Instruction Register
    input z_flag,               //zero flag from ALU
    input c_flag,               //carry flag from ALU

    //outputs
    output reg mem_read,        //memory outputs the data to the main bus
    output reg mem_write,       //memory overwrites the data at the address with the data from the bus
    output reg IR_load,         //to the Instruction Register to capture the bus data
    output reg IR_out,          //to the Instruction Register to send the last four bits to the bus
    output reg RegA_load,       //Accumulator catches the bus data
    output reg RegA_out,        //Accumulator outputs to the main bus
    output reg RegB_load,       //Data register catches the bus data
    output reg PC_Inc,          //PC counts up by 1
    output reg PC_Load,         //for the jump instruction
    output reg PC_Out,          //Outs the current value to the bus
    output reg [2:0] ALU_Sel,   //To select the operation for the ALU
    output reg ALU_out,         //to the ALU to send output to the data bus
    output reg MAR_load,        //save the current value on the bus as the memory address for the data
    output reg OUT_load         //outputs current value in Accumulator to the display
);

    //flags
    reg saved_z;       // Internal memory for Zero Flag
    reg saved_c;       // Internal memory for Carry Flag
    reg update_flags;  // Internal trigger to save the flags

    reg [2:0] state;
    reg [2:0] next_state;

    //states
    localparam fetch1    = 3'b000;
    localparam fetch2    = 3'b001;
    localparam decode    = 3'b010;
    localparam execute_1 = 3'b011;
    localparam execute_2 = 3'b100;
    localparam execute_3 = 3'b101;

    //Data transfer
    localparam NOP = 4'b0000;   //No Operation
    localparam LDA = 4'b0001;   //Load Accumulator
    localparam STA = 4'b0010;   //Store Accumulator
    localparam LDI = 4'b0011;   //Load Immediate

    //Arithmetic & Logic
    localparam ADD = 4'b0100;   //Addition
    localparam SUB = 4'b0101;   //Subtraction
    localparam AND = 4'b0110;   //bitwise AND
    localparam OR  = 4'b0111;   //bitwise OR
    localparam XOR = 4'b1000;   //bitwise exclusive OR
    localparam NOT = 4'b1001;   //NOT

    //Control Flow
    localparam JMP = 4'b1010;   //Jump
    localparam JZ  = 4'b1011;   //Jump if zero
    localparam JC  = 4'b1100;   //Jump if Carry
    localparam CMP = 4'b1101;   //Compare

    //System &I/O
    localparam OUT = 4'b1110;   //output to display
    localparam HLT = 4'b1111;   //Halt (preventing from running out of memory)

    // ALU Operation Selectors (3-bit)
    localparam ALU_ADD = 3'b000;    // A + B
    localparam ALU_SUB = 3'b001;    // A - B (Also used for CMP instruction)
    localparam ALU_AND = 3'b010;    // A & B
    localparam ALU_OR  = 3'b011;    // A | B
    localparam ALU_XOR = 3'b100;    // A ^ B
    localparam ALU_NOT = 3'b101;    // ~A (Invert A)
    localparam ALU_SHL = 3'b110;    // Shift A Left (Optional extra)
    localparam ALU_SHR = 3'b111;    // Shift A Right (Optional extra)

    always @(posedge clk) begin
        if(rst)begin
            state <= fetch1;
            saved_z <= 0;
            saved_c <= 0;
        end
        else begin
            state <= next_state;
            if (update_flags) begin
                saved_z <= z_flag;
                saved_c <= c_flag;
            end
        end
    end

    always @(*) begin

        // 1. DEFAULT VALUES (Set everything to 0 first)
        mem_read  = 0;
        mem_write = 0;
        RegA_load = 0;
        RegA_out  = 0;
        RegB_load = 0;
        IR_load   = 0;
        IR_out    = 0;
        PC_Inc    = 0;
        PC_Load   = 0;
        PC_Out    = 0;
        ALU_out   = 0;
        MAR_load  = 0;
        OUT_load  = 0;
        update_flags = 0;
        ALU_Sel   = ALU_ADD; // Or 3'b000
        next_state = state;  // Default to staying in the current state

        case (state)

            fetch1: begin
                PC_Out = 1;
                MAR_load = 1;
                next_state = fetch2;
            end

            fetch2: begin
                mem_read = 1;
                IR_load = 1;
                PC_Inc = 1;
                next_state = decode;
            end

            decode: begin
                next_state = execute_1;
            end

            execute_1: begin
                case (opcode)
                
                    NOP: begin
                        next_state = fetch1;
                    end

                    LDA: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end

                    STA: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end
                    
                    LDI: begin
                        IR_out = 1;
                        RegA_load = 1;
                        next_state = fetch1;
                    end
                    
                    ADD: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end

                    SUB: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end

                    AND: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end

                    OR: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end
                    
                    XOR: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end
                    
                    NOT: begin
                        ALU_Sel = ALU_NOT;
                        ALU_out = 1;
                        RegA_load = 1;
                        update_flags = 1;
                        next_state = fetch1;
                    end
                    
                    JMP: begin
                        IR_out = 1;
                        PC_Load = 1;
                        next_state = fetch1;
                    end

                    JZ: begin
                        if(saved_z)begin
                            IR_out = 1;
                            PC_Load = 1;
                            next_state = fetch1;
                        end

                        else begin
                            next_state = fetch1;
                        end
                    end
                    
                    JC: begin
                        if(saved_c)begin
                            IR_out = 1;
                            PC_Load = 1;
                            next_state = fetch1;
                        end

                        else begin
                            next_state = fetch1;
                        end
                    end
                    
                    CMP: begin
                        IR_out = 1;
                        MAR_load = 1;
                        next_state = execute_2;
                    end
                    
                    OUT: begin
                        RegA_out = 1;
                        OUT_load = 1;
                        next_state = fetch1; 
                    end

                    HLT: begin
                        next_state = execute_1;
                    end
                    
                endcase
            end

            execute_2: begin
                case(opcode)

                    LDA: begin
                        mem_read = 1;
                        RegA_load = 1;
                        next_state = fetch1;
                    end

                    STA: begin
                        mem_write = 1;
                        RegA_out = 1;
                        next_state = fetch1;
                    end

                    ADD: begin
                        mem_read = 1;
                        RegB_load = 1;
                        next_state = execute_3;
                    end

                    SUB: begin
                        mem_read = 1;
                        RegB_load = 1;
                        next_state = execute_3;
                    end

                    AND: begin
                        mem_read = 1;
                        RegB_load = 1;
                        next_state = execute_3;
                    end

                    OR: begin
                        mem_read = 1;
                        RegB_load = 1;
                        next_state = execute_3;
                    end

                    XOR: begin
                        mem_read = 1;
                        RegB_load = 1;
                        next_state = execute_3;
                    end

                    CMP: begin
                        mem_read = 1;
                        RegB_load = 1;
                        next_state = execute_3;
                    end

                endcase
            end

            execute_3: begin
                case(opcode)

                    ADD: begin
                        ALU_Sel = ALU_ADD;
                        ALU_out = 1;
                        RegA_load = 1;
                        update_flags = 1;
                        next_state = fetch1;
                    end

                    SUB: begin
                        ALU_Sel = ALU_SUB;
                        ALU_out = 1;
                        RegA_load = 1;
                        update_flags = 1;
                        next_state = fetch1;
                    end

                    AND: begin
                        ALU_Sel = ALU_AND;
                        ALU_out = 1;
                        RegA_load = 1;
                        update_flags = 1;
                        next_state = fetch1;
                    end

                    OR: begin
                        ALU_Sel = ALU_OR;
                        ALU_out = 1;
                        RegA_load = 1;
                        update_flags = 1;
                        next_state = fetch1;
                    end

                    XOR: begin
                        ALU_Sel = ALU_XOR;
                        ALU_out = 1;
                        RegA_load = 1;
                        update_flags = 1;
                        next_state = fetch1;
                    end

                    CMP: begin
                        ALU_Sel = ALU_SUB;
                        update_flags = 1;
                        next_state = fetch1;
                    end

                endcase
            end

            default: next_state = fetch1;
            
        endcase
    end
endmodule
