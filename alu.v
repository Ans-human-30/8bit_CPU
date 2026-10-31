//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Arithmetic Logic Unit (ALU) for 8-bit SAP-1 CPU
//-- File        : alu.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- This module implements the combinational Arithmetic Logic Unit for the 
//-- SAP-1 architecture. It executes 8-bit arithmetic (ADD, SUB) and logical 
//-- (AND, OR, XOR, NOT, SHL, SHR) operations based on the 3-bit ALU_Sel 
//-- control signal provided by the Control Unit.
//--
//-- The ALU dynamically calculates and updates the Zero (z_flag) and Carry/Borrow 
//-- (c_flag) status bits. Addition and subtraction utilize a 9-bit internal 
//-- concatenation bucket to properly capture the carry-out or borrow bit for 
//-- the Control Unit's jump instructions.
//-- 
//-- To prevent main bus collisions, the final 8-bit calculation is isolated 
//-- from the main CPU bus by a tri-state buffer, which only drives the bus 
//-- when the ALU_out enable signal is active.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module ALU
(
    input rst,                  //reset
    input ALU_out,              //from control unit
    input [2:0] ALU_Sel,        //from control unit
    input [7:0] RegA_data,      //from accumulator
    input [7:0] RegB_data,      //from data register
    
    output wire [7:0] ALU_output,   //to data bus
    output reg z_flag,              //to control unit
    output reg c_flag               //to control unit
);

    reg [7:0] internal_result;

    localparam ALU_ADD = 3'b000;    // A + B
    localparam ALU_SUB = 3'b001;    // A - B (Also used for CMP instruction)
    localparam ALU_AND = 3'b010;    // A & B
    localparam ALU_OR  = 3'b011;    // A | B
    localparam ALU_XOR = 3'b100;    // A ^ B
    localparam ALU_NOT = 3'b101;    // ~A (Invert A)
    localparam ALU_SHL = 3'b110;    // Shift A Left
    localparam ALU_SHR = 3'b111;    // Shift A Right

    // Your future math logic goes here
    always @(*) begin

        internal_result = 8'b00000000;
        c_flag = 1'b0;
        
        if(rst) begin
            internal_result = 8'b00000000;
        end

        else begin
            case (ALU_Sel)

                ALU_ADD: begin
                    {c_flag, internal_result} = RegA_data + RegB_data;
                end

                ALU_SUB: begin
                    {c_flag, internal_result} = RegA_data - RegB_data;
                end

                ALU_AND: begin
                    internal_result = RegA_data & RegB_data;
                end

                ALU_OR: begin
                    internal_result = RegA_data | RegB_data;
                end

                ALU_XOR: begin
                    internal_result = RegA_data ^ RegB_data;
                end

                ALU_NOT: begin
                    internal_result = ~(RegA_data);
                end

                ALU_SHL: begin
                    internal_result = {RegA_data[6:0], 1'b0};
                end

                ALU_SHR: begin
                    internal_result = {1'b0, RegA_data[7:1]};
                end

                default: begin
                    internal_result = 8'b00000000;
                    c_flag = 1'b0;
                end

            endcase
        end

        z_flag = (internal_result == 8'b00000000) ? 1'b1 : 1'b0;

    end

    // Tri-state buffer: Disconnects ALU from bus when not calculating
    assign ALU_output = (ALU_out) ? internal_result : 8'bZZZZZZZZ;

endmodule
