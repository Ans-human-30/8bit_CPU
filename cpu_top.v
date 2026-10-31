//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------
//-- Title       : Top-Level Module (Motherboard) for 8-bit SAP-1 CPU
//-- File        : cpu_top.v
//-- Author      : Nihit Kumar Singh
//-- Version     : 2.0
//-------------------------------------------------------------------------------------------------
//-- Description:
//-- This is the structural top-level module that integrates all sub-components of 
//-- the 8-bit von Neumann SAP-1 CPU architecture. It instantiates and wires together 
//-- the Program Counter, MAR, RAM, Instruction Register, Control Unit (FSM), 
//-- Accumulator, Data Register (Register B), ALU, and Output Register.
//--
//-- The architecture routes data primarily through a shared 8-bit 'main_bus'. 
//-- To prevent bus collisions (multiple drivers), all modules writing to the bus 
//-- utilize tri-state buffers, tightly orchestrated by the Control Unit. 
//-- Additionally, continuous private data paths bypass the main bus to feed the 
//-- ALU directly from the Accumulator and Data Register.
//-------------------------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------------

module cpu_top
(
    input  wire clk,            // Master clock from FPGA
    input  wire rst,            // Master reset from FPGA

    output wire [7:0] out_cpu   // Final output to 8 LEDs
);

    // Main Data Bus
    wire [7:0] main_bus;        // Shared 8-bit bus connecting all modules
    
    // Dedicated Data Paths (Bypassing the main bus)
    wire [3:0] mar_to_mem;      // 4-bit address from MAR to RAM
    wire [3:0] ir_to_cu_opcode; // 4-bit opcode from IR to Control Unit
    wire [7:0] acc_to_alu;      // 8-bit continuous feed from Accumulator to ALU
    wire [7:0] regb_to_alu;     // 8-bit continuous feed from Data Reg to ALU
    
    // ALU Status Flags
    wire z_flag_wire;           // Zero flag from ALU to CU
    wire c_flag_wire;           // Carry flag from ALU to CU
    
    // Control Unit Signals (The FSM Outputs)
    wire mem_read_sig;          // Tells RAM to read data
    wire mem_write_sig;         // Tells RAM to write data
    wire ir_load_sig;           // Loads the Instruction Register from the bus
    wire ir_out_sig;            // Tells IR to output the operand to the bus
    wire regA_load_sig;         // Loads the Accumulator from the bus
    wire regA_out_sig;          // Tells the Accumulator to output to the bus
    wire regB_load_sig;         // Loads the Data Register from the bus
    wire pc_inc_sig;            // Increments the Program Counter
    wire pc_load_sig;           // Loads a new address into the PC (for jumps)
    wire pc_out_sig;            // Tells PC to output its count to the bus
    wire [2:0] alu_sel_sig;     // Selects the ALU operation (ADD, SUB, etc.)
    wire alu_out_sig;           // Tells ALU to output its result to the bus
    wire mar_load_sig;          // Loads an address into the Memory Address Register
    wire out_load_sig;          // Loads the Output Register to display results


    PC u_PC
    (
        .clk(clk),
        .rst(rst),
        .PC_Inc(pc_inc_sig),
        .PC_Load(pc_load_sig),
        .PC_Out(pc_out_sig),
        .bus_data(main_bus),
        .address(main_bus)
    );

    MAR u_MAR
    (
        .clk(clk),
        .rst(rst),
        .MAR_load(mar_load_sig),
        .bus_data(main_bus),
        .address(mar_to_mem)
    );

    memory u_RAM
    (
        .clk(clk),
        .mem_read(mem_read_sig),
        .mem_write(mem_write_sig),
        .address(mar_to_mem),
        .bus_data(main_bus),
        .data_out(main_bus)
    );

    IR u_IR
    (
        .clk(clk),
        .rst(rst),
        .IR_load(ir_load_sig),
        .IR_out(ir_out_sig),
        .bus_data(main_bus),
        .opcode(ir_to_cu_opcode),
        .operand(main_bus)
    );

    control_unit u_CU
    (
        .clk(clk),
        .rst(rst),
        .opcode(ir_to_cu_opcode),
        .z_flag(z_flag_wire),
        .c_flag(c_flag_wire),
        .mem_read(mem_read_sig),
        .mem_write(mem_write_sig),
        .IR_load(ir_load_sig),
        .IR_out(ir_out_sig),
        .RegA_load(regA_load_sig),
        .RegA_out(regA_out_sig),
        .RegB_load(regB_load_sig),
        .PC_Inc(pc_inc_sig),
        .PC_Load(pc_load_sig),
        .PC_Out(pc_out_sig),
        .ALU_Sel(alu_sel_sig),
        .ALU_out(alu_out_sig),
        .MAR_load(mar_load_sig),
        .OUT_load(out_load_sig)
    );

    accumulator u_Accumulator
    (
        .clk(clk),
        .rst(rst),
        .RegA_load(regA_load_sig),
        .RegA_out(regA_out_sig),
        .bus_data(main_bus),
        .data_out(main_bus),
        .alu_feed(acc_to_alu)
    );

    data_register u_DataReg
    (
        .clk(clk),
        .rst(rst),
        .RegB_load(regB_load_sig),
        .bus_data(main_bus),
        .data_out(regb_to_alu)
    );

    ALU u_ALU
    (
        .rst(rst),
        .ALU_out(alu_out_sig),
        .ALU_Sel(alu_sel_sig),
        .RegA_data(acc_to_alu),
        .RegB_data(regb_to_alu),
        .ALU_output(main_bus),
        .z_flag(z_flag_wire),
        .c_flag(c_flag_wire)
    );

    out_reg u_OutputReg
    (
        .clk(clk),
        .rst(rst),
        .OUT_load(out_load_sig),
        .bus_data(main_bus),
        .data_out(out_cpu)
    );

endmodule
