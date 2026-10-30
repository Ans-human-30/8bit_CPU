//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Output Register for 8-bit SAP-1 CPU
//-- File        : out_reg.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- An 8-bit synchronous register with an active-high load enable. 
//-- In the SAP-1 architecture, this register captures the final 
//-- computational result from the main data bus when the OUT 
//-- instruction executes. It holds this data steady to drive an 
//-- external display (like a 7-segment decoder) or LEDs, making 
//-- the CPU's final calculations visible to the user.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module out_reg
(
    input clk,
    input rst,
    input OUT_load,
    input [7:0] bus_data,

    output reg [7:0] data_out
);

    always @(posedge clk) begin
        
        if(rst) begin
            data_out <= 8'b00000000;
        end

        else if(OUT_load) begin
            data_out <= bus_data;
        end

    end
endmodule
