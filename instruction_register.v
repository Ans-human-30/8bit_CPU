//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Instruction Register (IR) for 8-bit SAP-1 CPU
//-- File        : instruction_register.v
//-- Author      : Anshuman Srivastava
//-- Version     : 2.1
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
    input clk,              //clock
    input rst,              //reset
    input IR_load,          //from contorl unit
    input IR_out,           //from control unit
    input [7:0] bus_data,   //from data bus
    
    output reg [3:0] opcode,    //to the control unit
    output wire [7:0] operand   //to the data bus
);

    reg [3:0] internal_operand;     //Internal register for operand

    always@(posedge clk) begin

        if(rst) begin
            opcode <= 4'b0000;
            internal_operand <= 4'b0000;
        end

        else if(IR_load) begin
            opcode <= bus_data[7:4];
            internal_operand <= bus_data[3:0];
        end

    end
    
    // Tri-state buffer: Drive bus only when IR_out is HIGH
    assign operand = (IR_out) ? {4'b0000, internal_operand} : 8'bZZZZZZZZ;

endmodule
