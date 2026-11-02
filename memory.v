//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : RAM / Memory Module for 8-bit SAP-1 CPU
//-- File        : memory.v
//-- Author      : Anshuman Srivastava
//-- Version     : 1.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- This module implements a 16-byte (16x8-bit) Random Access Memory (RAM) 
//-- block for the SAP-1 architecture[cite: 8]. It utilizes a 4-bit address bus 
//-- provided by the Memory Address Register (MAR)[cite: 8].
//--
//-- Write operations are synchronous: data from the main bus is latched into 
//-- the memory array on the positive clock edge when mem_write is active[cite: 8]. 
//-- Read operations are combinational: data is routed to the main bus through 
//-- a tri-state buffer, driving the bus only when mem_read is active to 
//-- prevent data collisions[cite: 8].
//--
//-- The memory array is initialized at compile-time via the $readmemb system 
//-- task, which loads the CPU instructions from an external "program.txt" 
//-- file into the FPGA's power-on state[cite: 8].
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module memory
(
    input clk,                  //clock
    input mem_read,             //from control unit
    input mem_write,            //from control unit
    input [3:0] address,        //from MAR
    input [7:0] bus_data,       //from data bus

    output wire [7:0]data_out    //to the data bus
);

    reg [7:0] internal_data [0:15];     //data in the memory

    initial begin
        $readmemb("Programs/program.txt", internal_data);
    end

    always @(posedge clk) begin
        if(mem_write) begin
            internal_data[address] <= bus_data;
        end
    end

    // Tri-state buffer: Disconnects RAM from bus when not reading
    assign data_out = (mem_read) ? internal_data[address] : 8'bZZZZZZZZ;

endmodule
