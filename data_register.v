//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Data Register (Register B) for 8-bit SAP-1 CPU
//-- File        : data_register.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- A standard 8-bit synchronous register with an active-high load enable.
//-- In the SAP-1 architecture, this register catches the secondary operand 
//-- fetched from RAM and feeds it continuously into the secondary input 
//-- of the ALU for arithmetic and logic operations. 
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module data_register
(
    input clk,              //clock
    input rst,              //reset
    input RegB_load,        //from control Unit
    input [7:0] bus_data,   //from Data Bus

    output reg [7:0] data_out   //to the data bus
);

    always@(posedge clk) begin
        if(rst) begin
            data_out <= 8'b00000000;
        end
        else if(RegB_load) begin
            data_out <= bus_data;
        end
    end

endmodule   
