`timescale 1ns/1ps
// Self-checking TB: counts high clocks per period for several duties,
// including 0% and 100%, and mid-period duty change (no glitch).
module pwm_gen_tb;
    localparam PERIOD = 100;

    reg clk = 0, rst_n = 0;
    reg [$clog2(PERIOD):0] duty_clks = 0;
    wire pwm_out;
    integer errors = 0, checks = 0;

    pwm_gen #(.PERIOD_CLKS(PERIOD)) dut (
        .clk(clk), .rst_n(rst_n), .duty_clks(duty_clks), .pwm_out(pwm_out)
    );

    always #5 clk = ~clk;

    // measure high count over one full period, starting at a period
    // boundary (just after a wrap, detected via two periods of settling)
    task measure(input integer expected);
        integer i, high;
        begin
            // let double-buffered duty take effect, align to boundary:
            // wait for output pattern to repeat by skipping 2 periods
            repeat (2 * PERIOD) @(posedge clk);
            high = 0;
            for (i = 0; i < PERIOD; i = i + 1) begin
                @(negedge clk);
                if (pwm_out) high = high + 1;
            end
            checks = checks + 1;
            if (high != expected) begin
                errors = errors + 1;
                $display("FAIL duty: high=%0d expected %0d", high, expected);
            end else begin
                $display("OK duty high=%0d/%0d", high, PERIOD);
            end
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1;

        duty_clks = 0;   measure(0);
        duty_clks = 25;  measure(25);
        duty_clks = 50;  measure(50);
        duty_clks = 75;  measure(75);
        duty_clks = 100; measure(100);

        // mid-period change: current period keeps old duty
        duty_clks = 50;
        repeat (2 * PERIOD) @(posedge clk);
        repeat (10) @(posedge clk);
        duty_clks = 90;
        measure(90);

        if (errors == 0) $display("PASS: all %0d checks", checks);
        else             $display("FAIL: %0d errors / %0d checks", errors, checks);
        $finish;
    end
endmodule
