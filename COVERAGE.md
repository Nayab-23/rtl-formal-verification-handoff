# Formal verification coverage and limits

## Current assertion runs

| Suite and profile | Proven | Falsified | Vacuous | Inconclusive |
| --- | ---: | ---: | ---: | ---: |
| APB-to-I2C corner-case baseline | 113 | 26 | 28 | 6 |
| UART-to-bus corner-case baseline, AW=16 | 46 | 89 | 2 | 11 |
| UART-to-bus serialized corner-case run, AW=16 | 49 | 78 | 10 | 11 |
| APB-to-I2C spec-and-RTL, APB-agent plus refined | 127 | 78 | 20 | 54 |

The spec-and-RTL suite reached 77 explicit covers, proved 19 unreachable, and left 20 inconclusive. These cover counts exclude antecedent activation covers. Earlier suites and targeted profiles remain available in the [evidence index](verification/). The assertion counts apply to each checker and environment. Several properties can flag the same root cause.

## Established coverage

| Design | Scenario | Interpretation |
| --- | --- | --- |
| UART | Auto-increment crossing `0xFFFF` to `0x0000` | The earlier `COV-19` reached depth 14 at `AW=16`. |
| UART | 255- and 256-byte binary writes | The earlier focused held-address, immediate-grant witnesses reached depths 1041 and 1045. Some later long-transfer variants remained inconclusive. The focused witnesses apply to the exercised commands. |
| UART | 100-clock input pacing with malformed commands, delayed grant and ACK overlap | Rate-matched formal evidence and directed simulation reproduced the concrete observations in the [issue register](README.md). Input pacing and overlap policy affect interpretation. |
| APB-to-I2C | TX FIFO empty/full/drain and pointer wrap | The earlier baseline reached `COV-18` at depth 59 and `COV-19` at depth 72. These broader witnesses can include mode changes. |
| APB-to-I2C | Concurrent TX FIFO operations | The earlier baseline reached simultaneous read/write. The spec-and-RTL suite and isolated FIFO fixture identified empty/full occupancy errors. |
| APB-to-I2C | RX FIFO delivery and documented TX start | The focused reachability run found any RX FIFO write and an eligible TX start in documented mode `10` unreachable. Mode-held full-frame covers also found the corresponding blockage. |
| APB-to-I2C | TX/RX NACK states | Both integrated activation probes were proved unreachable in the reported model. Retry-path code observations have a different evidence scope. |

## What remains open

- The integrated APB-to-I2C proof does not include a separately controlled resolved peer driver. A four-state fixture reproduces line contention. End-to-end framing and relative-divisor comparisons still require suitable peer stimulus.
- Access response policy, retry termination, divisor validity, reset payload values, live configuration behavior, and some UART overlap rules remain specification decisions. The issue register separates them from confirmed defects.
- A shared canonical property preserves traceability to generated plan variants. Exact equivalence of every shared variant remains unverified.
- Vacuity, unreachability, and solver timeouts have separate dispositions in the normalized result tables. SVA eventual progress obligations remain unbounded. Search budgets apply to the formal engine.

[APB-to-I2C results](verification/apb_to_i2c/spec-rtl/formal_results.csv) · [UART corner-case results](verification/uart2bus/corner-case-rerun/formal_results.csv) · [Handoff](README.md)
