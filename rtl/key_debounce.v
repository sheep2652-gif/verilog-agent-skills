// Key debounce: two-flop synchronizer + stability counter.
// key_out follows key_in only after it stays stable for DEBOUNCE_CLKS
// clocks (e.g. 50 MHz * 20 ms = 1_000_000). key_pulse is a one-clock
// pulse on the debounced rising edge (press, for active-high keys).
module key_debounce #(
    parameter DEBOUNCE_CLKS = 1_000_000
) (
    input  wire clk,
    input  wire rst_n,
    input  wire key_in,
    output reg  key_out,
    output reg  key_pulse
);
    localparam CNT_WIDTH = $clog2(DEBOUNCE_CLKS);

    reg sync1, sync2;
    reg [CNT_WIDTH-1:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync1 <= 1'b0;
            sync2 <= 1'b0;
        end else begin
            sync1 <= key_in;
            sync2 <= sync1;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt       <= 0;
            key_out   <= 1'b0;
            key_pulse <= 1'b0;
        end else begin
            key_pulse <= 1'b0;
            if (sync2 == key_out) begin
                cnt <= 0;
            end else if (cnt == DEBOUNCE_CLKS - 1) begin
                cnt     <= 0;
                key_out <= sync2;
                if (sync2)
                    key_pulse <= 1'b1;
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
endmodule
