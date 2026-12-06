module sec_timer_bin #(
    parameter int CLK_FREQ = 100_000_000
)(
    input  logic        clk,
    input  logic        rst_n,
    input  logic        mode,       // 0: Set , 1: Run 
    input  logic        btn_inc,    
    input  logic        run_pause,  
    output logic [13:0] count_bin,  
    output logic        time_up     
);

    localparam int CNT_20HZ_MAX = (CLK_FREQ / 20) - 1;
    localparam int CNT_1HZ_MAX  = CLK_FREQ - 1;

    logic [$clog2(CLK_FREQ)-1:0] cnt_20hz, cnt_1hz;
    logic tick_20hz, tick_1hz;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt_20hz  <= '0;
            tick_20hz <= 1'b0;
        end else if (cnt_20hz == CNT_20HZ_MAX) begin
            cnt_20hz  <= '0;
            tick_20hz <= 1'b1;
        end else begin
            cnt_20hz  <= cnt_20hz + 1'b1;
            tick_20hz <= 1'b0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt_1hz  <= '0;
            tick_1hz <= 1'b0;
        end else if (cnt_1hz == CNT_1HZ_MAX) begin
            cnt_1hz  <= '0;
            tick_1hz <= 1'b1;
        end else begin
            cnt_1hz  <= cnt_1hz + 1'b1;
            tick_1hz <= 1'b0;
        end
    end

    assign time_up = (count_bin == 14'd0);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count_bin <= 14'd0;
        end else if (mode == 1'b0) begin
            if (tick_20hz && btn_inc) begin
                count_bin <= (count_bin == 14'd9999) ? 14'd0 : (count_bin + 14'd1);
            end
        end else begin
            if (tick_1hz && run_pause && !time_up) begin
                count_bin <= count_bin - 14'd1;
            end
        end
    end

endmodule