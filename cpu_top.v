module cpu_top(
    input wire clk,
    input wire rst,
    output wire [7:0] out_cpu
);
wire [7:0] w_bus; // creating an 8 bit bus,
                    //which will be the backbone of the different 
                    //components of the CPU and connect them all together
// instantiating every single CPU component;
// The RAM will have to be filled with the necessary instructions and data before hand.

// a lot of wires will need to be made to connect control unit output to respective input ports to their other modules . Be careful during error analysis
wire write,read,insload,insout,accload,accout,dataregload,pcinr,pcload,pcout, aluout , marload, outload;
wire [2:0] sel;
wire adr;
PC pc1(.clk(clk),.rst(rst),.PC_INC(pcinr),.PC_Load(pcload),.bus_data(w_bus),.address(w_bus)); // being careful during initializing because the first output 
                                             // of program counter is the LSB ( 4 bit ) of the bus data
                                             // t = 0 rst will be high t =1 rst will be dropped
                                             // therefore, actual work starts from the second posedge after the
                                             // address has been initalised to 0000 [RAM]
wire memaddr;
MAR mar1(.clk(clk),.rst(rst),.MAR_load(marload),.bus_data(w_bus),.address(memaddr));//



memory ram1(.clk(clk),.rst(rst),.mem_read(read),.mem_write(write),.address(memaddr),.bus_data(w_bus),.data_out(w_bus)); // found where opr is going

wire opcode;

IR ir1(.clk(clk),.rst(rst),.IR_load(insload),.bus_data(w_bus),.opcode(opcode),.operand(w_bus)); // done also can you point out where is the operand output 
                                                                                                // is going // not sure 

wire zflag,cflag;
control_unit cu1(
.clk(clk),.rst(rst),.opcode(opcode),.z_flag(zflag),.c_flag(cflag),.mem_read(read),.mem_write(write),.IR_load(insload),
.IR_out(insout),.RegA_load(accload),.RegA_out(accout),.RegB_load(dataregload),.PC_Inc(pcinr),.PC_Load(pcload),.PC_Out(pcout),.ALU_Sel(sel),
.ALU_out(aluout),.MAR_load(marload),.OUT_load(outload)
); // done

wire aluin1,aluin2;
accumulator acc1(.clk(clk),.rst(rst),.load(accload),.bus_data(w_bus),.data_out(aluin1)); // done


data_register rb1(.clk(clk),.rst(rst),.load(dataregload),.bus_data(w_bus),.data_out(aluin2)); // done for now


ALU alu1(.rst(rst),.ALU_Sel(sel),.RegA_data(aluin1),.RegB_data(aluin2),.ALU_output(alout),.z_flag(zflag),.c_floag(cflag)); // done


out_reg out1(.clk(clk),.rst(rst),.OUT_load(outload),.bus_data(w_bus),.data_out(out_cpu)); // done for now


endmodule
