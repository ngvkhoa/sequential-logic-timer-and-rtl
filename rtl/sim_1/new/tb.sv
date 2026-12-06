`timescale 1ns / 1ps

module tb_sec_timer_bin;

    logic        clk = 0;
    logic        rst_n;
    logic        mode;
    logic        btn_inc;
    logic        run_pause;
    logic [13:0] count_bin;
    logic        time_up;

    // 100 clk = 1s (tick_1hz), 5 clk = 0.05s (tick_20hz)
    sec_timer_bin #(.CLK_FREQ(100)) dut (.*);

    always #5 clk = ~clk; // Clock 100MHz

    initial begin
        // 1. Reset
        rst_n = 0; mode = 0; btn_inc = 0; run_pause = 0;
        #30 rst_n = 1;

        btn_inc = 1;
        #250 btn_inc = 0;

        #50 mode = 1; run_pause = 1;
        #2000;

        run_pause = 0;
        #1500;

        run_pause = 1;
        #4000;

        $stop;
    end

endmodule