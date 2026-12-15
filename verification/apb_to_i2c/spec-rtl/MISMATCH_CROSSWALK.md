# Spec-and-RTL mismatch crosswalk

The [issue register](../../../README.md) is the single source for confirmed issue descriptions. Entries below map generated hypotheses to it or record why the hypothesis remains open. The [property results](formal_results.csv) carry per-property triage and sampled trace excerpts.

| Hypothesis | Disposition or canonical issue |
| --- | --- |
| MM-1 | **I2C-02**. The focused mode-held TX-start probe was unreachable. |
| MM-2 | **I2C-01**. The focused integrated RX-write probe was unreachable. |
| MM-3 | **I2C-05**. Wrong counter enable/source in RX byte progression. |
| MM-4 | **I2C-06**. Final RX response backtracks before the timing match. |
| MM-5 | RX NACK case-arm omission is visible in RTL. RX NACK was unreachable in the tested integration, so recovery behavior was not reproduced. |
| MM-6 | RX evaluates TX-owned RESPONSE. The exact RX ACK contract and sample timing remain open. |
| MM-7 | TX NACK exit and setup thresholds differ. Integrated TX NACK was unreachable. |
| MM-8 | TX NACK drive logic uses the RX counter. No integrated retry waveform activated. |
| MM-9 | The final response asserts pop without inspecting RESPONSE at the timing match. The simultaneous final-byte NACK case was unreachable. |
| MM-10 | The retry threshold multiplication can truncate in its 12-bit context. Large-divisor retry behavior was not exercised. |
| MM-11 | **I2C-07**. Permanent line drivers cause contention in a resolved four-state fixture. |
| MM-12 | **I2C-S1**. Combinational self-reference and stale unconsumed next-count value. |
| MM-13 | **I2C-03**. Integrated TX boundary inconsistency and corroborating isolated FIFO tests. Integrated RX cases remain blocked by I2C-01. |
| MM-14 | **I2C-04**. Depth-4099 timeout wrap witness and directed reproduction. |
| MM-15 | **I2C-08**. The RX timer runs while the core indicates error mode and RX stays IDLE. |
| MM-16 | Zero timeout can hold TX in IDLE while its serial datapath remains active. The blocked-output contract is open. |
| MM-17 | **I2C-09** for unsolicited START in RTL-active mode. The RX-full case remains blocked by I2C-01. |
| MM-18 | RX assembly data has no reset assignment and is X in the directed reset test. Its required reset value is open. |
| MM-19 | Small-divisor arithmetic and waveform candidates need a legal divisor range and timing contract. |
| MM-20 | ACK sample updates reference timer conditions without an explicit high-SCL guard. The late external release waveform was not reproduced at the integrated boundary. |
| MM-21 | **I2C-Q1**. Unsupported-register directions have different ready behavior. The required response is open. |
| MM-22 | Byte fields use low-to-high internal indices. The intended wire/data map and RX capture windows remain open. |
| MM-23 | TX full-at-15 was confirmed. The required usable capacity is open. |
| MM-24 | Full TX writes and empty RX reads can complete without an error. The full/empty access policy is open. |
| MM-25 | **I2C-Q1** for the unimplemented-address branch. Eventual error completion is an open policy candidate. |
| MM-26 | The enable phase observations are available, but the qualifier polarity and phase contract remain open. Physical release is tracked as **I2C-07**. |
| MM-27 | Timeout saturation and recovery policy remain open. Counter width and wrap below a 4096 threshold are tracked as **I2C-04**. |
| MM-28 | Live mode changes are observable. Mid-frame reconfiguration behavior is open. A specific double-pop under a lowered divisor has not been established. |
| MM-29 | Reset drives SDA and SCL low in the fixture. Exact reset and idle values are open. Continuous error-mode PSLVERR matches the design specification. Physical drive behavior is tracked as **I2C-07**. |
| MM-30 | Stale empty-TX values were observed under the quiescence candidate. Illegal-state recovery did not activate; redundant APB ternaries preserve connectivity. |
| MM-31 | A persistent-NACK retry/abort contract is open, and integrated TX NACK did not activate. |
