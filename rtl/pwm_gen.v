// PWM generator. Period = PERIOD_CLKS clocks; duty set by duty_clks
// (number of high clocks per period, 0..PERIOD_CLKS). duty_clks is
// double-buffered: a new value takes effect at the next period boundary,
// so the output never glitches mid-period.
module pwm_gen #(
    parameter PERIOD_CLKS = 1000
) (
    input  wire                          clk,
    input  wire                          rst_n,
    input  wire [$clog2(PERIOD_CLKS):0]  duty_clks,
    output reg                           pwm_out
);
    localparam CNT_WIDTH = $clog2(PERIOD_CLKS);

    reg [CNT_WIDTH-1:0]      cnt;
    reg [$clog2(PERIOD_CLKS):0] duty_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt     <= 0;
            duty_r  <= 0;
            pwm_out <= 1'b0;
        end else begin
            if (cnt == PERIOD_CLKS - 1) begin
                cnt    <= 0;
                duty_r <= duty_clks;
            end else begin
                cnt <= cnt + 1'b1;
            end
            pwm_out <= (cnt < duty_r);
        end
    end
endmodule
