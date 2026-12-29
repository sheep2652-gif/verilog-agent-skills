# Verilog Agent Skills

Teach your AI coding agent (Codex / Claude Code / Cursor) to write **correct, synthesizable Verilog** — with verified RTL modules and self-checking testbenches, not just prompts.

## Why

LLMs write Verilog that looks right and fails in simulation: blocking/non-blocking mixups, latch inference, Moore/Mealy timing errors, FIFO full/empty off-by-ones. This repo pairs agent skills with simulation-verified reference modules so the agent checks its work.

## What's inside

- `skills/verilog-design/SKILL.md` — agent skill: design rules, common pitfalls, verification workflow
- `rtl/` — verified reference modules (sync FIFO, ...)
- `tb/` — self-checking testbenches for every module

## Quick start

```bash
# simulate the sync FIFO testbench with Icarus Verilog
iverilog -o fifo_tb tb/sync_fifo_tb.v rtl/sync_fifo.v && vvp fifo_tb
```

## Roadmap

- [x] Synchronous FIFO + self-checking TB
- [ ] UART TX/RX
- [ ] Key debounce
- [ ] PWM generator
- [ ] Seven-segment display driver
- [ ] Sequence detector (Moore/Mealy)

## License

MIT
