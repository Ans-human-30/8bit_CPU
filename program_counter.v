//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Program Counter (PC) for 8-bit SAP-1 CPU
//-- File        : Program_counter.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- A 4-bit synchronous counter with parallel load capability. In the SAP-1 
//-- architecture, this module keeps track of the active memory address during 
//-- the fetch cycle, incrementing sequentially via the 'PC_Inc' control signal. 
//-- It also enables conditional and unconditional branching by latching new 4-bit 
//-- target addresses directly from the main bus when triggered by 'PC_Load'.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module PC
(
    input clk,
    input rst,
    input PC_Inc,
    input PC_Load,
    input [7:0] bus_data,

    output reg [3:0] address
);

    always@(posedge clk) begin
        
        if(rst) begin
            address <= 4'b0000;
        end

        else if(PC_Inc) begin
            address <= address + 1;
        end

        else if(PC_Load) begin
            address <= bus_data[3:0];
        end
    end
endmodule
