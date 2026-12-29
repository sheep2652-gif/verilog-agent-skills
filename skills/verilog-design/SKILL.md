# Verilog Design Skill

Use when writing, reviewing, or debugging synthesizable Verilog/SystemVerilog RTL.

## Rules

1. Sequential logic: non-blocking assignments (`<=`) in clocked always blocks. Combinational: blocking (`=`) with complete sensitivity (`always @*`) and default assignments to avoid latches.
2. One clock domain per module unless explicitly a CDC design; synchronize crossings with 2-flop synchronizers or async FIFOs.
3. Reset: state polarity and sync/async explicitly; reset control signals, not datapath registers unless required.
4. FSMs: separate state register, next-state logic, and output logic. Moore outputs depend only on state — remember the output changes one cycle after the input that caused the transition.
5. FIFO full/empty: use an extra pointer bit; full when write pointer wraps to read pointer with MSB differing.

## Verification workflow

1. Write a self-checking testbench with a scoreboard/queue model before declaring done.
2. Sample outputs after the clock edge (e.g. `#1` after `@(posedge clk)`), not exactly at it — sampling at the edge reads pre-update values.
3. Run simulation (Icarus Verilog: `iverilog` + `vvp`) and report pass/fail counts honestly.
4. Check corner cases: reset mid-operation, full/empty boundaries, back-to-back transactions.
