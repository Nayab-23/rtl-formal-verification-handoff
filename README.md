# AssertLLM RTL verification handoff

This handoff consolidates the generated assertions, formal results, and reproductions for APB-to-I2C and UART-to-bus. Each finding has one issue ID. Additional runs and counterexamples support the existing entry when they exercise the same behavior. The RTL was unchanged.

| Design | Verified source | Formal boundary |
| --- | --- | --- |
| APB-to-I2C | [AssertLLM2 benchmark at 9c481ca](https://github.com/hkust-zhiyao/AssertLLM2/tree/9c481ca98fa0a78f248fcf2022127ab80f1e02df/designs/COMMUNICATION_CONTROLLER/apb_to_i2c) | Top `i2c`, including both FIFOs and the serial core |
| UART-to-bus | [AssertLLM benchmark at ffa7870](https://github.com/hkust-zhiyao/AssertLLM/tree/ffa78709657308d603f83e1434a34396b77a9631/rtl/uart) | `uart_parser` at `AW=16`, which gives a 16-bit internal bus address. The serial link is outside the proof boundary. |

[RTL hashes](evidence/rtl_sha256.txt) · [Verification runs and SVA](verification/) · [Coverage and limits](COVERAGE.md)

## Confirmed functional defects

| ID | Expected and observed behavior | Evidence |
| --- | --- | --- |
| I2C-01 | Received words should enter the RX FIFO for APB readback at `0x4` (§§4.2, 4.4, 8). The core assigns `fifo_rx_wr_en` only zero. VC Formal found the write strobe unreachable after reset, blocking receive readback. | `module_i2c.v:2571,3342,3346`. [RX push reachability](verification/apb_to_i2c/spec-rtl/reports/refined.txt) |
| I2C-02 | Mode `10` selects TX and mode `01` selects RX (§§4.1, 4.3–4.4). With a queued TX word and an eligible timeout, mode `10` cannot take TX from IDLE to START. Mode `01` can start the TX engine, and mode `10` can start RX. | `module_i2c.v:199–228,2055–2076`. [Reachability](verification/apb_to_i2c/spec-rtl/reports/refined.txt) · [APB reproduction](evidence/i2c_spec_directed.log) |
| I2C-03 | Occupancy must correspond to accepted pointer advances (§5.3). Simultaneous read/write at empty advances only the write pointer while occupancy stays zero. At full it advances only the read pointer while occupancy stays 15. The acceptance policy itself remains open. The inconsistency occurs under the RTL’s own acceptance decisions. | `fifo.v:105–146`. [Empty trace](evidence/waveforms/i2c-concurrent-empty.vcd) · [Full trace](evidence/waveforms/i2c-concurrent-full.vcd) · [Isolated FIFO reproduction](evidence/i2c_spec_directed.log) |
| I2C-04 | The programmed timeout is 14 bits (§§4.1, 4.5, 6.3). With the threshold set to 4096, the 12-bit counter reaches 4095 and wraps to zero. The expiration policy at equality is a separate contract question. | `module_i2c.v:103,130,3367–3370`. [Depth-4099 counterexample](evidence/waveforms/i2c-timeout-wrap.vcd) · [Directed log](evidence/i2c_spec_directed.log) |
| I2C-05 | RX byte-group progression must track the current RX frame (§§4.4, 5.4). At RX group 1 in `DELAY_BYTES`, the update uses `count_tx`, so the RX group can remain at 1 instead of advancing to 2. | `module_i2c.v:3311–3315`. [Counterexample](evidence/waveforms/i2c-rx-byte-counter.vcd) |
| I2C-06 | The final RX response phase should complete its timing window (§4.4). While `RESPONSE_DATA1_1` is still waiting for its divisor match, the next state falls back to `RESPONSE_DATA0_1`. | `module_i2c.v:2491–2496`. [Counterexample](evidence/waveforms/i2c-rx-final-response-backtrack.vcd) |
| I2C-07 | The controller must release I2C lines where a peer owns the bus (§§3, 4.3–4.4). SDA and SCL have continuous logic-valued drivers. In a four-state fixture, the peer pulls SDA low while the controller drives high and the resulting line is X. | `module_i2c.v:199,202`. [Resolved-line reproduction](repro/i2c_spec_directed.sv) · [Log](evidence/i2c_spec_directed.log) |
| I2C-08 | Error mode must keep RX inactive (§§4.1, 4.4–4.5). With mode `11` and PSLVERR asserted, RX stays in IDLE while its receive timing counter advances. | `module_i2c.v:2587–2593`. [Counterexample](evidence/waveforms/i2c-error-rx-timer.vcd) |
| I2C-09 | Receive sequencing should begin on a bus START (§4.4). Under the RTL-selected RX mode, reset-low driver values let the RX FSM enter START with no SDA falling edge while SCL is high. This entry condition is separate from the mode decode in I2C-02. | `module_i2c.v:2055–2076,2570–2573`. [Counterexample](evidence/waveforms/i2c-unsolicited-rx-start.vcd) |
| UART-01 | Binary NOP with ACK disabled emits no response (§§4.3, 4.3.3). Sending `00 00` emits `5A`. | `uart_parser.v:537–543`. [Rate-matched waveform](evidence/waveforms/RateSilentNopSendsAck.fsdb) |
| UART-02 | Text READ requires whitespace after `R` or `r` (§4.2.1). Sending `R1<CR>` issues a bus read at address `0x0001`. | `uart_parser.v:190–199`. [Rate-matched waveform](evidence/waveforms/RateMissingSeparatorRead.fsdb) |
| UART-03 | Invalid text arguments should enter end-of-line recovery (§4.2.3). Sending `R 1!` enters recovery and also issues a read at `0x0001` before CR or LF. | `uart_parser.v:203–212,441–443`. [Rate-matched waveform](evidence/waveforms/RateMalformedAddressRead.fsdb) |

The RX counter and state witnesses diagnose downstream logic after the incorrect mode selection has let RX run. They do not establish that a complete frame is reachable in the documented receive mode.

## Structural findings and contract decisions

| ID | Observation and scope | Evidence |
| --- | --- | --- |
| I2C-S1 | The idle branch drives `w_counter` from itself. The isolated FIFO fixture showed next-count 2 with registered occupancy 1. This demonstrates combinational feedback and a stale internal value. The idle branch does not use that value to update occupancy. | `fifo.v:154–156`. [Waveform](evidence/waveforms/i2c-fifo-next-count-feedback.vcd) · [Directed log](evidence/i2c_spec_directed.log) |
| I2C-Q1 | APB reads of write-only registers at `0x8` and `0xC` complete with ready and no error. Reads at `0x0`, writes at `0x4`, and unimplemented addresses can stall. Define the unsupported-access policy. | `apb.v:117–129`. [Directed log](evidence/i2c_spec_directed.log) |
| UART-Q1 | The single pending write slot loses payload `11` when `22` arrives before grant or coincides with grant. A separate tied-high trace shows a new read-request condition delaying a pending read strobe. Define input pacing and request/grant priority. | [Stalled payload](evidence/waveforms/RateOverwrittenWrite.fsdb) · [Same-cycle payload and grant](evidence/waveforms/uart-payload-concurrent-grant.vcd) · [Tied-high grant](evidence/waveforms/uart-immediate-grant-priority.vcd) |
| UART-Q2 | An ACK-enabled binary WRITE can emit `5A` while the final write still awaits grant. Define whether ACK signals receipt of the last payload or completion of its bus write. | [Rate-matched waveform](evidence/waveforms/RateAckBeforeWriteGrant.fsdb) |
| UART-Q3 | An ACK-enabled NOP arriving during a text READ response loses its ACK. Define whether command overlap is allowed and how the parser should queue or reject it. | [Rate-matched waveform](evidence/waveforms/RateNopDuringTextTx.fsdb) |
| UART-Q4 | Internal `addr_param` can change during binary address collection while `new_rx_data` is low. Define the strobe contract and check bus-visible address effects before treating this internal change as a protocol defect. | `uart_parser.v:381–384`. [Waveform](evidence/waveforms/UnstrobedAddressChange.fsdb) |
| UART-Q5 | Reserved opcode `11` advances to the binary address-high state. The required rejection or recovery policy is open. | [Waveform](evidence/waveforms/uart-reserved-opcode.vcd) |

The [I2C mismatch crosswalk](verification/apb_to_i2c/spec-rtl/MISMATCH_CROSSWALK.md) maps all 31 plan hypotheses to these IDs or to a specific unresolved observation. Integrated TX and RX NACK probes were unreachable. The NACK-path code observations remain separate from reproduced failures.

## Reproduce and review

Run the benches with the upstream RTL files identified above. The I2C FIFO boundary and contention bench uses Icarus Verilog’s four-state line resolution. The UART bench uses 100 clocks between received bytes.

```sh
scratch=$(mktemp -d)
iverilog -g2012 -s apb_spec_directed -o "$scratch/i2c" \
  repro/i2c_spec_directed.sv "$I2C_RTL_DIR"/*.v
vvp "$scratch/i2c"
iverilog -g2012 -s rate_repro -o "$scratch/uart" \
  repro/uart_rate_repro.sv "$UART_RTL_DIR"/uart_parser.v
vvp "$scratch/uart"
```

[Original I2C directed test](repro/i2c_repro.sv) · [UART directed log](evidence/uart_rate_repro.log) · [Verification evidence index](verification/)

**Sign-off remains open.** The confirmed functional defects, missing independent I2C peer model, open protocol contracts, and inconclusive obligations are documented in the [coverage report](COVERAGE.md).
