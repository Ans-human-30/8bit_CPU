//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Accumulator (Register A) for 8-bit SAP-1 CPU
//-- File        : accumulator.v
//-- Author      : Anshuman Srivastava
//-- Version     : 2.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- A standard 8-bit synchronous register with an active-high load enable.
//-- In the SAP-1 architecture, this register is hardwired to the primary 
//-- input of the ALU. It stores the initial operands and catches the 
//-- final mathematical results computed by the ALU.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module accumulator
(
    input clk,              //clock
    input rst,              //reset
    input RegA_load,        //from control unit
    input RegA_out,         //from control unit
    input [7:0] bus_data,   //from data bus

    output wire [7:0] data_out,     //to the data bus
    output wire [7:0] alu_feed      //to the ALU
);

    reg [7:0] internal_data;   // Internal register to hold the value

    always@(posedge clk) begin
        if(rst) begin
            internal_data <= 8'b00000000;
        end
        else if(RegA_load) begin
            internal_data <= bus_data;
        end
    end
    
    assign alu_feed = internal_data;

    //Tri-state buffer: Drive bus only when RegA_out is HIGH
    assign data_out = (RegA_out) ? internal_data : 8'bZZZZZZZZ;

endmodule
