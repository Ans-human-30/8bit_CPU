//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Memory Address Register (MAR) for 8-bit SAP-1 CPU
//-- File        : MAR.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- A 4-bit synchronous register with an active-high load enable. 
//-- In the SAP-1 architecture, this register latches the 4-bit memory 
//-- address from the main bus and feeds it directly to the RAM module 
//-- to select the active memory location for reading or writing.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
module MAR
(
    input clk,
    input rst,
    input MAR_load,
    input [7:0] bus_data,

    output reg [3:0] address
);

    always @(posedge clk) begin
        
        if(rst) begin
           address <= 4'b0000; 
        end

        else if(MAR_load) begin
            address <= bus_data[3:0];
        end

    end
endmodule
