# uart2bus environment assumptions

Draft generated from Stage 0 call 3 for review.

## ENV-1 · clock

clock is the single free-running global clock for all synchronous logic in uart_parser, with no clock gating and no secondary clock domains.

Specification source §3.1, §7.

Applies to all checks.

## ENV-2 · reset_init

Active-high reset is asserted (1) at the start of the proof to initialize uart_parser, then deasserts to 0 and remains 0 for the remainder of the trace.

Specification source §3.1, §7.

Applies to V-BUS-1, V-BUS-2, V-BUS-3, V-BUS-4, V-BUS-5, V-BUS-6, V-BUS-7, V-BUS-8, V-BUS-9, V-TXT-1, V-TXT-2, V-TXT-3, V-TXT-4, V-TXT-5, V-TXT-6, V-TXT-7, V-TXT-8, V-TXT-9, V-TXT-10, V-TXT-11, V-BIN-1, V-BIN-2, V-BIN-3, V-BIN-4, V-BIN-5, V-BIN-6, V-BIN-7, V-BIN-8, V-BIN-9, V-TX-1, V-TX-2, V-TX-3, V-TX-4, V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-1, V-CC-2, V-CC-3, V-CC-4, V-CC-5, V-CC-6, V-CC-7, V-CC-8, V-CC-9, V-CC-10, V-CC-11, V-CC-12, V-CC-13, V-CC-14, V-CC-15, V-CC-16, V-CC-17, V-CC-18, V-CC-19, V-CC-20, V-CC-21, V-CC-22, V-CC-24, V-CC-25, V-CC-26, V-CC-27, V-CC-28, V-CC-29, V-CC-30, V-CC-31, V-CC-32, V-CC-33, V-CC-34, COV-1, COV-2, COV-3, COV-4, COV-5, COV-6, COV-7, COV-8, COV-9, COV-10, COV-11, COV-12, COV-13, COV-14, COV-15, COV-16, COV-17, COV-18, COV-19, COV-20, COV-21, COV-22, COV-23, COV-24, COV-25, COV-26, COV-28, COV-29, COV-30, COV-31, COV-32, COV-33, COV-34, COV-35, COV-36, COV-37, COV-38.

## ENV-3 · reset_init

Active-high reset may be asserted (1) at the start of the proof or reasserted (1) and deasserted (0) asynchronously at any cycle during operation, including mid-command, mid-bus-handshake, and mid-TX-response.

Specification source §3.1, §7.

Applies to V-RST-1, V-RST-2, V-RST-3, V-CC-23, COV-27.

## ENV-4 · device_model

While reset is asserted tx_busy is 0; while reset is deasserted, if tx_busy is 0 and new_tx_data is 0 on a clock edge then tx_busy remains 0 on the next clock edge, and if new_tx_data is 1 while tx_busy is 0 then tx_busy asserts to 1 from the next clock edge and remains 1 for at least one clock cycle before it may deassert to 0.

Specification source §3.3, §5.1, §5.3, §6.5, §7.

Applies to all checks.

## ENV-5 · fairness

Whenever int_req is asserted while reset is deasserted, int_gnt is eventually asserted.

Specification source §3.2, §8.

Applies to V-BIN-3, V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-6, V-CC-7, V-CC-8.

## ENV-6 · fairness

Whenever tx_busy is asserted while reset is deasserted, tx_busy eventually deasserts to 0.

Specification source §5.1, §5.3, §6.5.

Applies to V-TXT-7, V-BIN-3, V-BIN-5, V-E2E-1, V-E2E-3, V-E2E-4, V-CC-6, V-CC-7, V-CC-8, V-CC-33.

## ENV-7 · configuration

Module parameter AW is fixed to 16 (16-bit internal bus address width, int_address[15:0]) for all proof runs.

Specification source §1, §3.1; structure: parameter AW = 16.

Applies to all checks.

## ENV-8 · configuration

int_gnt is tied continuously high (1) for the entire proof run in the immediate-grant configuration.

Specification source §3.2.

Applies to V-BUS-8, COV-6.

## ENV-9 · precondition

new_rx_data is asserted for at most one clock cycle per received byte and is never asserted in two consecutive clock cycles.

Specification source §3.3, §5.1, §6.4.

Applies to V-TXT-1, V-TXT-3, V-TXT-4, V-TXT-5, V-TXT-6, V-TXT-7, V-TXT-8, V-TXT-9, V-TXT-10, V-BIN-1, V-BIN-2, V-BIN-3, V-BIN-4, V-BIN-5, V-BIN-6, V-BIN-7, V-BIN-8, V-BIN-9, V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-1, V-CC-2, V-CC-3, V-CC-4, V-CC-5, V-CC-6, V-CC-7, V-CC-8, V-CC-9, V-CC-10, V-CC-11, V-CC-12, V-CC-14, V-CC-15, V-CC-16, V-CC-17, V-CC-18, V-CC-19, V-CC-20, V-CC-21, V-CC-22, V-CC-24, V-CC-25, V-CC-26, V-CC-27, V-CC-28, V-CC-29, V-CC-30, V-CC-31, V-CC-32, V-CC-33, V-CC-34.

## ENV-10 · precondition

new_rx_data is not asserted while int_req is asserted and int_gnt is deasserted, so each pending bus read or write request is granted before the next received byte arrives.

Specification source §3.2, §4.3.2, §5.2.

Applies to V-TXT-6, V-TXT-8, V-BIN-3, V-BIN-6, V-BIN-7, V-BIN-8, V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-4, V-CC-6, V-CC-7, V-CC-8, V-CC-21, V-CC-32.

## ENV-11 · precondition

new_rx_data is not asserted while tx_busy or new_tx_data is asserted, nor between receiving Byte 5 (length) of a binary READ command and the deassertion of tx_busy after its final data or 0x5A ACK byte.

Specification source §4.2.1, §4.3.1, §5.3.

Applies to V-TXT-7, V-BIN-3, V-BIN-4, V-BIN-5, V-BIN-6, V-BIN-9, V-E2E-1, V-E2E-3, V-E2E-4, V-CC-6, V-CC-7, V-CC-8, V-CC-19, V-CC-21, V-CC-33.

## ENV-12 · precondition

On Byte 2 of a binary command (the first rx_data byte received with new_rx_data after 0x00 in IDLE), command type bits [5:4] are restricted to 00 (NOP), 01 (READ), or 10 (WRITE) and unused bits [7:6] and [3:2] are 0.

Specification source §4.3.

Applies to V-BIN-1, V-BIN-2, V-BIN-3, V-BIN-4, V-BIN-5, V-BIN-6, V-BIN-7, V-BIN-8, V-BIN-9, V-E2E-3, V-E2E-4, V-CC-4, V-CC-6, V-CC-7, V-CC-8, V-CC-19, V-CC-21, V-CC-32.

## ENV-13 · precondition

Text commands under test use valid field ordering and widths: text READ sends R or r, one or more spaces/tabs (0x20/0x09), 1 to 4 ASCII hex digits, and CR or LF (0x0D/0x0A); text WRITE sends W or w, a space/tab, 1 to 2 ASCII hex digits, a space/tab, 1 to 4 ASCII hex digits, and CR or LF, with no leading or trailing whitespace.

Specification source §4.2, §4.2.1, §4.2.2, §8; US-ASCII (ANSI X3.4); structure: addr_param, 16 bits; structure: data_param, 8 bits.

Applies to V-TXT-6, V-TXT-7, V-TXT-8, V-TXT-9, V-E2E-1, V-E2E-2, V-CC-33.

## ENV-14 · precondition

For auto-increment-enabled binary READ or WRITE commands (Byte 2 bit [1] = 0), the received 16-bit starting address {Byte 3, Byte 4} and transfer length N (N = 256 when Byte 5 = 0, else Byte 5) on rx_data with new_rx_data satisfy {Byte 3, Byte 4} + (N - 1) <= 0xFFFF.

Specification source §1, §3.1, §4.3, §5.2; structure: int_address, 16 bits.

Applies to V-BIN-7, V-E2E-3, V-E2E-4, V-CC-4.
