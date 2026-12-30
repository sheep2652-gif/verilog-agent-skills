`timescale 1ns/1ps
// Self-checking TB: decodes the serial line at mid-bit and compares.
module uart_tx_tb;
    localparam CLKS_PER_BIT = 10;
    localparam CLK_PERIOD = 10;

    reg clk = 0, rst_n = 0, tx_start = 0;
    reg [7:0] tx_data = 0;
    wire tx, tx_busy, tx_done;
    integer errors = 0, checks = 0;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk(clk), .rst_n(rst_n), .tx_start(tx_start),
        .tx_data(tx_data), .tx(tx), .tx_busy(tx_busy), .tx_done(tx_done)
    );

    always #(CLK_PERIOD/2) clk = ~clk;

    task send_and_check(input [7:0] data);
        reg [7:0] rx;
        integer i;
        begin
            wait (!tx_busy);
            @(negedge clk); tx_data = data; tx_start = 1;
            @(negedge clk); tx_start = 0;
            // wait for start bit falling edge, then sample mid-bit
            wait (tx == 0);
            #(CLK_PERIOD * CLKS_PER_BIT / 2);
            checks = checks + 1;
            if (tx !== 1'b0) begin errors = errors + 1; $display("FAIL start bit"); end
            for (i = 0; i < 8; i = i + 1) begin
                #(CLK_PERIOD * CLKS_PER_BIT);
                rx[i] = tx;
            end
            #(CLK_PERIOD * CLKS_PER_BIT);
            checks = checks + 1;
            if (tx !== 1'b1) begin errors = errors + 1; $display("FAIL stop bit"); end
            checks = checks + 1;
            if (rx !== data) begin
                errors = errors + 1;
                $display("FAIL data: sent %h got %h", data, rx);
            end else begin
                $display("OK sent %h", data);
            end
            wait (tx_done);
            checks = checks + 1;
            if (tx_busy) begin errors = errors + 1; $display("FAIL busy after done"); end
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1;
        checks = checks + 1;
        if (tx !== 1'b1) begin errors = errors + 1; $display("FAIL idle not high"); end
        send_and_check(8'hA5);
        send_and_check(8'h00);
        send_and_check(8'hFF);
        send_and_check(8'h3C);
        if (errors == 0) $display("PASS: all %0d checks", checks);
        else             $display("FAIL: %0d errors / %0d checks", errors, checks);
        $finish;
    end
endmodule
