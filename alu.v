module ALU
(
    input rst,                      //reset
    input [2:0] ALU_Sel,            //from the control unit
    input [7:0] RegA_data,          //from accumulator
    input [7:0] RegB_data,          //from data register

    output reg [7:0] ALU_output,    //to the data bus
    output reg z_flag,              //zero flag
    output reg c_flag               //carry flag
);



endmodule
