//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Instruction Register (IR) for 8-bit SAP-1 CPU
//-- File        : instruction_register.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- A specialized 8-bit synchronous register with an active-high load enable.
//-- During the fetch cycle, this register catches the raw instruction from RAM 
//-- via the main data bus. It immediately splits the 8-bit data into two 
//-- dedicated 4-bit outputs: the 'opcode' (bits 7:4) which feeds directly into 
//-- the Control Unit, and the 'operand' (bits 3:0) which routes back to the 
//-- main bus multiplexer for memory addressing, immediate data, or jump targets.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module IR
(
    input clk,
    input rst,
    input IR_load,  
    input [7:0] bus_data,
    
    output reg [3:0] opcode,
    output reg [3:0] operand
);

    always@(posedge clk) begin

        if(rst) begin
            opcode <= 4'b0000;
            operand <= 4'b0000;
        end

        else if(IR_load) begin
            opcode <= bus_data[7:4];
            operand <= bus_data[3:0];
        end

    end
endmodule
