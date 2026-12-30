# Verilog Agent Skills

Teach your AI coding agent (Codex / Claude Code / Cursor) to write **correct, synthesizable Verilog** — with verified RTL modules and self-checking testbenches, not just prompts.

## Why

LLMs write Verilog that looks right and fails in simulation: blocking/non-blocking mixups, latch inference, Moore/Mealy timing errors, FIFO full/empty off-by-ones. This repo pairs agent skills with simulation-verified reference modules so the agent checks its work.

## What's inside

- `skills/verilog-design/SKILL.md` — agent skill: design rules, common pitfalls, verification workflow
- `rtl/` — verified reference modules
- `tb/` — self-checking testbenches for every module

## Modules

| Module | Description | TB checks |
|---|---|---|
| `rtl/sync_fifo.v` | Synchronous FIFO, extra-bit pointers for full/empty | data order, full/empty |
| `rtl/uart_tx.v` | UART transmitter, 8N1, parameterized clocks-per-bit | mid-bit decode of 4 bytes, start/stop bits |
| `rtl/key_debounce.v` | Two-flop synchronizer + stability counter, press pulse | bounce/glitch rejection, one pulse per press |
| `rtl/pwm_gen.v` | PWM with double-buffered duty (no mid-period glitch) | high-count at 0/25/50/75/100% duty |

## Quick start

```bash
# simulate any module's testbench with Icarus Verilog
iverilog -g2012 -o uart_tb tb/uart_tx_tb.v rtl/uart_tx.v && vvp uart_tb
```

## Roadmap

- [x] Synchronous FIFO + self-checking TB
- [x] UART TX (RX next)
- [x] Key debounce
- [x] PWM generator
- [ ] Seven-segment display driver
- [ ] Sequence detector (Moore/Mealy)

## License

MIT
