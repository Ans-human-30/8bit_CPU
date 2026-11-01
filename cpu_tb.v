`timescale 1ns/1ps

module cpu_tb;

    reg clk;
    reg rst;

    wire [7:0] out_cpu;

    cpu_top uut
    (
        .clk(clk),
        .rst(rst),
        .out_cpu(out_cpu)
    );

    always begin
        #5 clk = ~clk;                       // 100 MHz
    end

    initial begin
        clk = 0;
        rst = 1;

        $dumpfile("sap1_waveform.vcd");
        $dumpvars(0, cpu_tb);

        $monitor("Time: %0t ns | Reset: %b | CPU Output: 8'b%b (Dec: %0d)", $time, rst, out_cpu, out_cpu);

        #20;
        rst = 0;

        #500;

        $display("Simulation finished.");
        $finish;
    end
endmodule
