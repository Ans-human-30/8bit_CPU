//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Program Counter (PC) for 8-bit SAP-1 CPU
//-- File        : Program_counter.v
//-- Author      : Anshuman Srivastava
//-- Version     : 2.0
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
    input clk,              //clock
    input rst,              //reset
    input PC_Inc,           //from Control Unit, to increase the value in PC_Reg by 1
    input PC_Load,          //from Control Unit, to load the current cycle bus value in the PC_Reg
    input PC_Out,           //from Control Unit, to output the current value in the PC_Reg to the data bus
    input [7:0] bus_data,   //from the data bus

    output wire [7:0] address   //to the data bus
);

    reg [3:0] internal_address;     //Internal register to hold the count

    always@(posedge clk) begin
        
        if(rst) begin
            internal_address <= 4'b0000;
        end

        else if(PC_Inc) begin
            internal_address <= internal_address + 1;
        end

        else if(PC_Load) begin
            internal_address <= bus_data[3:0];
        end
    end
    
    // Tri-state buffer: Drive bus only when PC_Out is HIGH
    assign address = (PC_Out) ? {4'b0000, internal_address} : 8'bZZZZZZZZ;

endmodule
