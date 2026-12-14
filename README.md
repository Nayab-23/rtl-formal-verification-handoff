# RTL design issues from formal verification

This handoff covers the supplied APB-to-I2C controller and the UART-to-bus parser. It combines the latest VC Formal results with the archived UART baseline and follow-up. All three UART packages contain byte-identical `uart_parser.v` and were checked at `AW=16`. The tests observe the parser’s byte and bus interfaces. The UART link itself is outside that test boundary. [RTL revision hashes](evidence/rtl_sha256.txt)

## Benchmark sources

- **APB-to-I2C** is `apb_to_i2c` from AssertLLM2, with top module `i2c`. All four tested RTL files match the benchmark's base sources byte for byte. [AssertLLM2 APB-to-I2C at the verified revision](https://github.com/hkust-zhiyao/AssertLLM2/tree/9c481ca98fa0a78f248fcf2022127ab80f1e02df/designs/COMMUNICATION_CONTROLLER/apb_to_i2c)
- **UART-to-bus** is `uart` from the original AssertLLM repository. The tested `uart_parser.v` matches the benchmark source byte for byte. The parser was elaborated at `AW=16`. [AssertLLM UART at the verified revision](https://github.com/hkust-zhiyao/AssertLLM/tree/ffa78709657308d603f83e1434a34396b77a9631/rtl/uart)

[Formal verification coverage and limits](COVERAGE.md)

## Reproduced functional issues

| ID | Expected behavior | Observed behavior and impact | Evidence |
| --- | --- | --- | --- |
| I2C-01 | Received words should enter the RX FIFO for APB readback at `0x4` (spec §§4.2, 4.4, 8). | `module_i2c.v` assigns `fifo_rx_wr_en` low at reset, STOP, and in the default branch. There is no assignment that raises it. After reset the FIFO receives no write, so software cannot read received words from it. If RX readback is in scope for this release, it is blocked. | `module_i2c.v` lines 2571, 3342, 3346. `COV-17`, `COV-20`, and the `fifo_rx_wr_en` cover are unreachable. [I2C formal results](evidence/i2c_formal_results.csv) |
| I2C-02 | Mode `01` selects receive and mode `10` selects transmit (spec §§4.1, 4.3–4.4). | With a TX word queued and the timeout set to 100, writing configuration `0x41` selects RX mode and starts the TX state machine. After a separate reset, configuration `0x42` selects TX mode and starts the RX state machine. Both results were reproduced through the top-level APB interface. The IDLE-to-START conditions use the opposite mode encodings from the spec. | `module_i2c.v` lines 228, 2055. `V-TX-2` and `V-RX-4` falsified. [Directed test](repro/i2c_repro.sv) · [Log](evidence/i2c_repro.log) |
| UART-01 | Binary NOP with ACK disabled emits no UART response (spec §§4.3, 4.3.3). | Sending `00 00` emits `5A` despite the clear ACK bit. Extra bytes can be mistaken for responses to later commands. | `uart_parser.v` lines 537–543. `V-BIN-10` and `V-E2E-5` falsified. [Rate-matched waveform](evidence/waveforms/RateSilentNopSendsAck.fsdb) |
| UART-02 | Text READ requires whitespace after `R` or `r` (spec §4.2.1). | Sending `R1<CR>` issues a bus read at address `0x0001`. The parser accepts a command that violates the documented grammar. | `uart_parser.v` lines 190–199. [Rate-matched waveform](evidence/waveforms/RateMissingSeparatorRead.fsdb) |
| UART-03 | An invalid character in a text argument should trigger end-of-line recovery without executing the malformed request (spec §4.2.3). | Sending `R 1!` issues a bus read at `0x0001` before CR or LF. The parser moves into recovery and still issues the read. A malformed command can therefore access the bus. | `uart_parser.v` lines 203–212 and 441–443. `V-ERR-1` falsified. [Rate-matched waveform](evidence/waveforms/RateMalformedAddressRead.fsdb) |

The UART observations above reproduced with 100 clocks between incoming bytes. The same directed suite reproduced the UART observations below. [UART directed test](repro/uart_rate_repro.sv) · [Simulation log](evidence/uart_rate_repro.log)

## Reproduced behavior needing a contract decision

| ID | Observation | Decision for the design owner | Evidence |
| --- | --- | --- | --- |
| I2C-Q1 | An APB read of the write-only timeout register at `0xC` asserts `PREADY`. | What should unsupported access directions return for `PREADY` and `PSLVERR`? The plan leaves this open as Q6. | `apb.v` line 123. `V-APB-9` falsified at depth 2. [Directed log](evidence/i2c_repro.log) |
| UART-Q1 | If bus grant stays low across two Binary WRITE payloads, pending byte `11` is overwritten by `22`. The observed write strobe carries `22`. | Is a new payload legal while the previous write awaits grant? If allowed, define buffering or a detectable rejection. | [Rate-matched waveform](evidence/waveforms/RateOverwrittenWrite.fsdb) |
| UART-Q2 | An ACK-enabled Binary WRITE sends `5A` while the final bus write still awaits grant. The directed simulation puts the ACK 100 clocks before the write strobe. | Does ACK mean the last payload byte was received, or that its bus write completed? The specification refers to both final payload reception and command completion. | `V-BIN-16` and `V-E2E-4` falsified. [Rate-matched waveform](evidence/waveforms/RateAckBeforeWriteGrant.fsdb) |
| UART-Q3 | An ACK-enabled Binary NOP received during a four-byte Text READ response loses its ACK. The directed simulation waits through the end of text TX and still observes no ACK. | Is command overlap legal while the transmitter is busy? If allowed, define how an ACK is queued or how rejection is reported. | [Rate-matched waveform](evidence/waveforms/RateNopDuringTextTx.fsdb) |
| UART-Q4 | During binary address collection, internal `addr_param` can change while `new_rx_data` is low. The two binary address register updates are gated by parser state. | Is stability of this internal register required between RX strobes? Check for an externally incorrect bus address before treating the internal change as a protocol bug. | `uart_parser.v` lines 381–384. [Baseline waveform](evidence/waveforms/UnstrobedAddressChange.fsdb) |

## Remaining formal counterexamples

- **I2C TX FIFO and serial controls.** `V-FIFO-5` and plan 212 flagged FIFO ordering or readback expectations. `V-TX-11` flagged a FIFO pop outside its expected mode or occupancy. `V-CFG-5` and plan 253 flagged idle or inactive-mode behavior. `V-LINE-2` flagged idle line behavior and depends on how the external pull-ups and peer are modeled. These checks remain trace-review items. [All nine I2C counterexamples with plan text](evidence/i2c_counterexample_traceability.csv)
- **UART completion, arbitration, reset, and internal checks.** The latest suite has 59 falsified assertions, including binary READ and WRITE end-to-end checks. These include repeated obligations and open expectations about grant timing, NOP frame length, address wrap, and internal signals. See the per-check data and historical comparison for triage. [Latest counterexample plans](evidence/uart_counterexample_traceability.csv) · [Historical comparison](evidence/uart_historical_formal_comparison.csv)
- **I2C reachability.** Eleven covers reached in the baseline and became unreachable with their selected environment constraints enabled. The RX FIFO finding above is supported by the RTL assignment itself. [I2C formal results](evidence/i2c_formal_results.csv)

## Run the directed tests

From the unpacked handoff folder, set `RTL_ROOT` to the folder containing `sva_package_apb_to_i2c` and `sva_package_uart2bus`. The RTL hashes identify the tested revisions.

```sh
scratch=$(mktemp -d)
iverilog -g2012 -s i2c_repro -o "$scratch/i2c" \
  repro/i2c_repro.sv "$RTL_ROOT"/sva_package_apb_to_i2c/rtl/*.v
vvp "$scratch/i2c"
iverilog -g2012 -s rate_repro -o "$scratch/uart" \
  repro/uart_rate_repro.sv "$RTL_ROOT"/sva_package_uart2bus/rtl/uart_parser.v
vvp "$scratch/uart"
```

[UART rate safety report](evidence/uart_rate_safety_report.txt) · [UART targeted write-witness report](evidence/uart_rate_write_report.txt) · [Latest UART formal results](evidence/uart_formal_results.csv)
