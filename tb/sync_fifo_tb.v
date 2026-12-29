`timescale 1ns/1ps
module sync_fifo_tb;
    reg clk = 0, rst_n = 0, wr_en = 0, rd_en = 0;
    reg [7:0] din = 0;
    wire [7:0] dout;
    wire full, empty;
    integer i, errors = 0;

    sync_fifo #(.DATA_WIDTH(8), .DEPTH(16)) dut (
        .clk(clk), .rst_n(rst_n), .wr_en(wr_en), .din(din),
        .rd_en(rd_en), .dout(dout), .full(full), .empty(empty)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(posedge clk); #1 rst_n = 1;
        if (!empty) begin errors = errors + 1; $display("FAIL: not empty after reset"); end

        // fill 16 entries
        for (i = 0; i < 16; i = i + 1) begin
            @(posedge clk); #1 wr_en = 1; din = i;
        end
        @(posedge clk); #1 wr_en = 0;
        if (!full) begin errors = errors + 1; $display("FAIL: not full after 16 writes"); end

        // read back in order
        for (i = 0; i < 16; i = i + 1) begin
            @(posedge clk); #1 rd_en = 1;
            @(posedge clk); #1 rd_en = 0;
            if (dout !== i[7:0]) begin
                errors = errors + 1;
                $display("FAIL: expected %0d got %0d", i, dout);
            end
        end
        if (!empty) begin errors = errors + 1; $display("FAIL: not empty after drain"); end

        if (errors == 0) $display("PASS: all checks");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
