# Timer IP: 64-bit APB Timer

A 64-bit count-up timer with an APB slave interface, a programmable clock divider, a maskable interrupt and a debug halt mode, written in Verilog and verified with directed testcases.

Final project of the Fundamental IC Design and Verification course, IC Training Center Viet Nam (class IC36).

## Block Diagram

![Block diagram](docs/block_diagram.png)

## Features

- 64-bit up-counter, accessed as two 32-bit registers (`TDR0` low, `TDR1` high)
- APB slave: 12-bit address, 32-bit data, one wait state, byte strobes (`tim_pstrb`)
- Clock divider: count every 1, 2, 4, 8, 16, 32, 64, 128 or 256 clocks (`div_val` 0 to 8)
- Level interrupt on compare match, with enable mask and write-1-to-clear status
- Counter is cleared when `timer_en` changes from 1 to 0
- Debug halt: the counter and divider freeze while `dbg_mode` and `halt_req` are both 1
- `tim_pslverr` on `div_val` above 8, or on changing `div_en` / `div_val` while the timer runs (the write is discarded)

## Interface

| Signal | Width | Direction | Description |
|---|---|---|---|
| `sys_clk` | 1 | input | System clock |
| `sys_rst_n` | 1 | input | Asynchronous reset, active low |
| `tim_psel` | 1 | input | APB select |
| `tim_penable` | 1 | input | APB enable (access phase) |
| `tim_pwrite` | 1 | input | APB write (1) or read (0) |
| `tim_paddr` | 12 | input | APB address |
| `tim_pwdata` | 32 | input | APB write data |
| `tim_pstrb` | 4 | input | APB byte strobes |
| `tim_prdata` | 32 | output | APB read data |
| `tim_pready` | 1 | output | APB ready |
| `tim_pslverr` | 1 | output | APB error response |
| `tim_int` | 1 | output | Timer interrupt |
| `dbg_mode` | 1 | input | Debug mode |

## Register Map

| Offset | Name | Reset | Fields |
|---|---|---|---|
| `0x00` | TCR | `0x0000_0100` | `div_val[11:8]`, `div_en[1]`, `timer_en[0]` |
| `0x04` | TDR0 | `0x0000_0000` | Counter bits [31:0] |
| `0x08` | TDR1 | `0x0000_0000` | Counter bits [63:32] |
| `0x0C` | TCMP0 | `0xFFFF_FFFF` | Compare value [31:0] |
| `0x10` | TCMP1 | `0xFFFF_FFFF` | Compare value [63:32] |
| `0x14` | TIER | `0x0000_0000` | `int_en[0]` |
| `0x18` | TISR | `0x0000_0000` | `int_st[0]`, write 1 to clear |
| `0x1C` | THCSR | `0x0000_0000` | `halt_ack[1]` (read only), `halt_req[0]` |

Other addresses read as zero and ignore writes.

## Repository Structure

```
timer-ip-64bit/
├── rtl/
│   ├── timer_top.v          Top level
│   ├── apb_slave.v          APB handshake
│   ├── register.v           Register file and error check
│   ├── counter_control.v    Clock divider and halt control
│   ├── counter.v            64-bit counter
│   └── interrupt.v          Compare and interrupt
├── tb/test_bench.v          Testbench with APB tasks and checkers
├── testcases/               11 directed testcases
├── sim/                     Simulation scripts and pass/fail results
├── coverage/                Coverage summary
└── docs/                    Design specification, verification plan, block diagram
```

## Verification

| Testcase | Checks |
|---|---|
| `reg_init_chk` | Reset values |
| `reg_rw_chk` | Read/write of register fields |
| `reg_reserved_chk` | Reserved bits, reserved and unaligned addresses |
| `reg_byte_access` | Byte strobes |
| `apb_protocol_chk` | Incomplete and legal APB transfers |
| `apb_multiple_access` | Repeated accesses |
| `apb_pslverr_chk` | Illegal and protected `TCR` writes |
| `cnt_ctrl_chk` | Counter load, hold and clear |
| `cnt_counting_chk` | Divider settings and overflow |
| `cnt_halt_chk` | Debug halt |
| `interrupt_chk` | Compare match, mask and clear |

- Results: all 11 testcases pass, see [sim/result_pass.txt](sim/result_pass.txt).
- Code coverage (Questa): 100% on every RTL instance. The 83.17% total in [coverage/summary_report.txt](coverage/summary_report.txt) also counts the testbench.

Documents: [design specification](docs/Timer_IP_Design_Specification.pdf), [verification plan](docs/Timer_IP_Verification_Plan.pdf).

## How to Run

### Icarus Verilog (free)

```bash
cd sim
bash run_iverilog.sh
```

### Questa / ModelSim

```bash
cd sim
make TESTNAME=interrupt_chk all    # one testcase
csh run.csh                        # all testcases
csh run.csh cov                    # all testcases with coverage
csh report.csh                     # pass/fail table
```

## Author

Nguyen Hai Dang

- Electronics and Telecommunication — HCMUS
- Email: [dangkt2000@gmail.com](mailto:dangkt2000@gmail.com)
- LinkedIn: [linkedin.com/in/vipersa](https://www.linkedin.com/in/vipersa/)
- GitHub: [@vipersa007](https://github.com/vipersa007)
