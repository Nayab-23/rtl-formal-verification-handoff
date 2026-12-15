# apb_to_i2c environment assumptions (spec + RTL pipeline)

Draft generated from Stage 0 call 3 for review.

## ENV-1 · clock

PCLK is the single free-running rising-edge clock driving all sequential logic in i2c, toggling continuously without clock gating.

Specification source §3, §5.2, §6.2, §7.

Applies to all checks.

## ENV-2 · reset_init

PRESETn is asserted LOW (0) at the start of every proof across at least one rising edge of PCLK to reset APB registers, FIFOs, and I2C control state, then deasserts HIGH (1), and may be reasserted LOW in later cycles.

Specification source §3, §4.6, §7.

Applies to all checks.

## ENV-3 · precondition

After initial reset deassertion completes, PRESETn remains HIGH (1) on every subsequent cycle so active APB, FIFO, TX, and RX operations are not interrupted by a mid-run reset.

Specification source §4.6, §7.

Applies to V-APB-1, V-APB-2, V-APB-3, V-APB-4, V-APB-5, V-APB-6, V-APB-7, V-APB-8, V-APB-9, V-APB-10, V-FIFO-1, V-FIFO-2, V-FIFO-3, V-FIFO-4, V-FIFO-5, V-FIFO-6, V-TX-1, V-TX-2, V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-TX-7, V-TX-8, V-TX-9, V-TX-10, V-RX-1, V-RX-2, V-RX-3, V-RX-4, V-RX-5, V-RX-6, V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-1, V-CC-2, V-CC-3, V-CC-4, V-CC-5, V-CC-6, V-CC-7, V-CC-8, V-CC-9, V-CC-10, V-CC-11, V-CC-12, V-CC-13, V-CC-14, V-CC-15, V-CC-16, V-CC-17, V-CC-18, V-CC-19, V-CC-20, V-CC-21, V-CC-24, V-CC-25, V-CC-26, V-CC-27, V-CC-28, V-CC-29, V-CC-30, V-CC-31, V-CC-32, V-CC-33, V-MM-1, V-MM-2, V-MM-3, V-MM-4, V-MM-5, V-MM-6, V-MM-7, V-MM-8, V-MM-9, V-MM-10, V-MM-11, V-MM-12, V-MM-13, V-MM-14, V-MM-15, V-MM-16, V-MM-17, V-MM-19, V-MM-20, V-MM-21, V-MM-22, V-MM-23, V-MM-24, V-MM-25, V-MM-26, V-MM-27, V-MM-28, V-MM-30, V-MM-31, COV-2, COV-3, COV-4, COV-5, COV-6, COV-7, COV-8, COV-9, COV-10, COV-11, COV-12, COV-13, COV-14, COV-15, COV-16, COV-17, COV-18, COV-19, COV-20, COV-21, COV-22, COV-23, COV-24, COV-25, COV-26, COV-27, COV-28, COV-29, COV-30, COV-33, COV-34, COV-35, COV-36, COV-37, COV-38, COV-39, COV-40, COV-41, COV-42, COV-43, COV-44, COV-45, COV-46, COV-48.

## ENV-4 · environment

While PRESETn is HIGH (1), APB phase transitions obey AMBA APB: on the first cycle after reset or whenever PSELx rises from 0 to 1, PENABLE is 0 (Setup phase); from Setup (PSELx==1 && PENABLE==0) the next cycle is Access (PSELx==1 && PENABLE==1); while in Access with PREADY==0 both PSELx and PENABLE remain 1; and on the cycle after Access completes (PSELx==1 && PENABLE==1 && PREADY==1), PENABLE is 0.

Specification source AMBA APB Protocol Specification, §3, §3.1.

Applies to all checks.

## ENV-5 · environment

While PRESETn is HIGH (1), during an APB Setup phase (PSELx==1 && PENABLE==0) and during any Access wait cycle (PSELx==1 && PENABLE==1 && PREADY==0), PADDR and PWRITE hold their values unchanged on the next rising edge of PCLK, and when PWRITE==1 then PWDATA also holds its value unchanged until PREADY==1 completes the transfer.

Specification source AMBA APB Protocol Specification, §3.1.

Applies to all checks.

## ENV-6 · precondition

Whenever an APB transfer selects this peripheral (PSELx==1), PADDR and PWRITE select only one of the four implemented operations: (PADDR==32'h0000_0000 && PWRITE==1'b1), (PADDR==32'h0000_0004 && PWRITE==1'b0), (PADDR==32'h0000_0008 && PWRITE==1'b1), or (PADDR==32'h0000_000C && PWRITE==1'b1).

Specification source §3.1, §4.1, §8.

Applies to V-E2E-1, V-E2E-2, V-CC-12, V-CC-15, V-CC-18, V-CC-22, V-CC-23, V-CC-27, COV-2, COV-3, COV-4, COV-21, COV-24, COV-27.

## ENV-7 · configuration

After reset deassertion, software issues APB writes to 0x0000_0008 (configuration) and 0x0000_000C (timeout) before issuing TX writes to 0x0000_0000 or RX reads from 0x0000_0004, and does not issue an APB write to 0x0000_0008 between an I2C START condition and its corresponding STOP condition on SDA and SCL.

Specification source §4.6.

Applies to V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-TX-7, V-TX-8, V-RX-2, V-RX-3, V-RX-4, V-RX-5, V-E2E-1, V-E2E-2, V-CC-3, V-CC-9, V-CC-13, V-CC-14, V-CC-15, V-CC-18, V-CC-26, V-CC-28, V-CC-30, V-MM-2, V-MM-3, V-MM-4, V-MM-5, V-MM-6, V-MM-7, V-MM-8, V-MM-9, V-MM-10, V-MM-19, V-MM-20, V-MM-22, COV-5, COV-6, COV-12, COV-18, COV-22, COV-23, COV-35, COV-37, COV-44, COV-45, COV-46, COV-48.

## ENV-8 · precondition

When software programs the timeout register via an APB write to 0x0000_000C for normal TX operation, PWDATA[13:0] is driven to a non-zero value so TX start progression is not immediately blocked by a zero timeout threshold.

Specification source §4.1, §4.5, §4.6.

Applies to V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-TX-7, V-TX-8, V-E2E-1, V-CC-3, V-CC-9, V-CC-13, V-CC-15, V-CC-18, V-CC-22, V-CC-26, V-CC-27, V-CC-28, COV-5, COV-12, COV-22, COV-35, COV-37.

## ENV-9 · device_model

During an active TX frame on SDA and SCL (in TX mode 2'b10), the external I2C slave releases SDA during START, all 8 data bits of each byte, inter-byte delays, restarts, and STOP (open-drain pull-up HIGH when undriven), and during each 9th-bit acknowledge phase drives either ACK (0) or NACK (releases SDA to 1), holding SDA stable throughout SCL HIGH and changing or releasing SDA only while SCL is LOW.

Specification source I2C-bus Specification (UM10204), §3, §4.3, §5.4, §8.

Applies to V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-TX-7, V-TX-8, V-E2E-1, V-CC-3, V-CC-9, V-CC-13, V-CC-15, V-CC-18, V-CC-22, V-CC-26, V-CC-27, V-CC-28, V-CC-29, V-CC-33, V-MM-7, V-MM-8, V-MM-9, V-MM-10, V-MM-11, V-MM-19, V-MM-20, V-MM-22, V-MM-31, COV-5, COV-12, COV-22, COV-35, COV-37, COV-38, COV-42, COV-48.

## ENV-10 · device_model

During an active TX frame (between START and STOP while in TX mode 2'b10), no external I2C device pulls SCL LOW (no clock stretching) or initiates conflicting multi-master arbitration on SDA.

Specification source §4.3, §8, I2C-bus Specification (UM10204).

Applies to V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-TX-7, V-TX-8, V-E2E-1, V-CC-3, V-CC-9, V-CC-13, V-CC-15, V-CC-18, V-CC-22, V-CC-26, V-CC-27, V-CC-28, V-CC-29, V-CC-33, V-MM-7, V-MM-8, V-MM-9, V-MM-10, V-MM-11, V-MM-19, V-MM-20, V-MM-22, V-MM-31, COV-5, COV-12, COV-22, COV-35, COV-37, COV-38, COV-42, COV-48.

## ENV-11 · device_model

In RX mode (mode 2'b01), whenever the external I2C master sends a serial frame on SDA and SCL, it starts with an I2C START condition (SDA HIGH-to-LOW while SCL is HIGH), clocks four 8-bit bytes each followed by a 9th-bit acknowledge pulse while changing SDA only when SCL is LOW and holding SDA stable whenever SCL is HIGH, and ends with an I2C STOP condition (SDA LOW-to-HIGH while SCL is HIGH); between frames SDA and SCL remain bus-idle HIGH unless another START begins.

Specification source I2C-bus Specification (UM10204), §4.4.

Applies to V-RX-2, V-RX-3, V-RX-4, V-RX-5, V-E2E-2, V-E2E-3, V-CC-5, V-CC-9, V-CC-14, V-CC-18, V-CC-19, V-CC-23, V-CC-25, V-CC-27, V-CC-30, V-CC-33, V-MM-2, V-MM-3, V-MM-4, V-MM-5, V-MM-6, V-MM-11, V-MM-17, V-MM-19, V-MM-22, COV-6, COV-14, COV-23, COV-28, COV-32, COV-34, COV-39, COV-42, COV-44, COV-45, COV-46, COV-47, COV-48.

## ENV-12 · device_model

During an active RX frame in RX mode (2'b01), the external I2C master paces SCL bit periods, SCL HIGH sampling intervals, and inter-byte spacing compatibly with the timing divisor programmed via PWDATA[13:2] at APB address 0x0000_0008 so that SCL is HIGH during each bit's receive sampling window.

Specification source §4.1, §4.4, §5.4.

Applies to V-RX-2, V-RX-3, V-RX-5, V-E2E-2, V-E2E-3, V-CC-9, V-CC-14, V-CC-18, V-CC-19, V-CC-23, V-CC-25, V-CC-27, V-MM-2, V-MM-3, V-MM-4, V-MM-22, COV-6, COV-23, COV-44, COV-45, COV-46, COV-48.

## ENV-13 · fairness

During TX mode acknowledge phases on SDA and SCL, the external I2C slave eventually responds with ACK (SDA==0 while SCL==1) rather than returning NACK indefinitely.

Specification source §4.3, §4.5, I2C-bus Specification (UM10204).

Applies to V-E2E-1, V-CC-22, V-CC-27, V-CC-28.

## ENV-14 · fairness

While no I2C frame is active on SDA and SCL (bus idle between STOP and the next START), external I2C devices eventually release SDA and SCL HIGH (1) so an externally held low bus does not block TX start indefinitely.

Specification source §4.3, §4.5.

Applies to V-E2E-1, V-CC-22, V-CC-27.

## ENV-15 · fairness

After a mid-transfer PRESETn=0 assertion deasserts back to HIGH (1), PRESETn eventually remains HIGH (1) long enough without further reassertions for the subsequent recovery transfer to complete.

Specification source §4.6, §7.

Applies to V-CC-22.

## ENV-16 · fairness

Once the external I2C master initiates an RX frame with a START condition on SDA and SCL in RX mode (2'b01), it eventually clocks all remaining bits of the 4-byte frame and issues a STOP condition rather than stalling SCL indefinitely.

Specification source I2C-bus Specification (UM10204), §4.4, §4.5.

Applies to V-E2E-2, V-CC-27.

## ENV-17 · fairness

Whenever INT_RX is LOW (0, indicating the RX FIFO is non-empty), the external APB master eventually initiates an APB read transfer to address 0x0000_0004 (PSELx==1, PWRITE==0, PADDR==32'h0000_0004, progressing through Setup to Access with PENABLE==1).

Specification source §3.1, §4.2, §4.5.

Applies to V-E2E-2.
