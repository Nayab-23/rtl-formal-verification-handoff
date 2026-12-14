# Formal verification coverage and limits

The runs reached long UART transactions and TX FIFO boundaries in APB-to-I2C. The strongest coverage gap is I2C receive readback. The supplied RTL never raises the RX FIFO write-enable, so any scenario that depends on the FIFO containing a received word is unreachable after reset.

| Design | Scenario reached | VC Formal evidence |
| --- | --- | --- |
| UART-to-bus parser | An auto-incrementing transaction at `0xFFFF` followed by one at `0x0000` | `COV-19`, depth 14 |
| UART-to-bus parser | Complete 255- and 256-byte binary writes | `COV-18` at depth 1,041 and `COV-17` at depth 1,045 |
| UART-to-bus parser | A delayed grant across two write payloads, and an ACK-enabled NOP arriving during an active text response | Archived rate-matched formal witnesses, independently reproduced in directed simulation |
| APB-to-I2C | TX FIFO from empty to full and back to empty, plus write and read pointer wrap | Baseline `COV-18` at depth 59 and `COV-19` at depth 72 |
| APB-to-I2C | Simultaneous TX FIFO read and write | `COV-24` reached at depth 33 in the baseline and was unreachable in the TX configuration profile |

The two long UART witnesses used legal held-address writes with immediate grant. They establish that those transfer lengths can complete. Arbitrary combinations of long transfers, bus stalls, command overlap, and reset remain outside what those two witnesses establish.

For I2C, 11 covers reached in the baseline and became unreachable with their selected environment constraints enabled. The baseline witnesses establish reachability under the baseline model. The environment and peer-model limitations matter when interpreting serial phase coverage. In particular, the tests did not exercise end-to-end receive readback or subsequent RX FIFO corner cases.

A cover witness shows that a specific scenario is possible. The proof and counterexample results for individual assertions are recorded separately in the evidence files.

[UART formal results](evidence/uart_formal_results.csv) · [I2C formal results](evidence/i2c_formal_results.csv) · [UART simulation log](evidence/uart_rate_repro.log) · [Issue report](README.md)
