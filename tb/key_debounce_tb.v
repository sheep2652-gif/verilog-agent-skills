`timescale 1ns/1ps
// Self-checking TB: bounce bursts must not toggle output; a stable
// press/release must, with exactly one pulse per press.
module key_debounce_tb;
    localparam DEBOUNCE_CLKS = 20;

    reg clk = 0, rst_n = 0, key_in = 0;
    wire key_out, key_pulse;
    integer errors = 0, checks = 0, pulses = 0;

    key_debounce #(.DEBOUNCE_CLKS(DEBOUNCE_CLKS)) dut (
        .clk(clk), .rst_n(rst_n), .key_in(key_in),
        .key_out(key_out), .key_pulse(key_pulse)
    );

    always #5 clk = ~clk;
    always @(posedge clk) if (key_pulse) pulses = pulses + 1;

    task expect_out(input expected, input [127:0] label);
        begin
            checks = checks + 1;
            if (key_out !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: key_out=%b expected %b", label, key_out, expected);
            end
        end
    endtask

    integer i;
    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (5) @(posedge clk);
        expect_out(0, "idle");

        // bounce burst: toggle every 3 clocks, never stable long enough
        for (i = 0; i < 10; i = i + 1) begin
            key_in = ~key_in;
            repeat (3) @(posedge clk);
        end
        key_in = 0;
        repeat (5) @(posedge clk);
        expect_out(0, "bounce rejected");
        checks = checks + 1;
        if (pulses != 0) begin errors = errors + 1; $display("FAIL pulse during bounce"); end

        // stable press
        key_in = 1;
        repeat (DEBOUNCE_CLKS + 10) @(posedge clk);
        expect_out(1, "stable press");
        checks = checks + 1;
        if (pulses != 1) begin errors = errors + 1; $display("FAIL pulses=%0d expected 1", pulses); end

        // short glitch low, must not release
        key_in = 0;
        repeat (5) @(posedge clk);
        key_in = 1;
        repeat (DEBOUNCE_CLKS + 10) @(posedge clk);
        expect_out(1, "glitch rejected");
        checks = checks + 1;
        if (pulses != 1) begin errors = errors + 1; $display("FAIL extra pulse pulses=%0d", pulses); end

        // stable release: no pulse
        key_in = 0;
        repeat (DEBOUNCE_CLKS + 10) @(posedge clk);
        expect_out(0, "stable release");
        checks = checks + 1;
        if (pulses != 1) begin errors = errors + 1; $display("FAIL pulse on release"); end

        if (errors == 0) $display("PASS: all %0d checks", checks);
        else             $display("FAIL: %0d errors / %0d checks", errors, checks);
        $finish;
    end
endmodule
