# apb_to_i2c environment assumptions

Draft generated from Stage 0 call 3 for review.

## ENV-1 · clock

PCLK is a single free-running periodic clock shared by the APB interface, both FIFOs, and the internal I2C control block, and all top-level APB and reset inputs are referenced to the rising edge of PCLK.

Specification source §3, §6.2, §7.

Applies to all checks.

## ENV-2 · reset_init

Every proof starts with active-low PRESETn asserted LOW (0) across at least one rising PCLK edge long enough to clear APB configuration and timeout registers, TX/RX FIFO pointers and counters, and I2C TX/RX control state before transitioning HIGH (1); PRESETn may be re-asserted LOW later unless restricted by a check precondition.

Specification source §3, §4.6, §7.

Applies to all checks.

## ENV-3 · precondition

After the initial start-up reset deassertion, PRESETn remains HIGH (1) for the remainder of the checked operation.

Specification source §4.6, §7.

Applies to V-APB-1, V-APB-2, V-APB-3, V-APB-4, V-APB-5, V-APB-6, V-APB-7, V-CFG-1, V-CFG-2, V-CFG-3, V-CFG-4, V-CFG-5, V-FIFO-1, V-FIFO-2, V-FIFO-3, V-FIFO-4, V-FIFO-5, V-FIFO-6, V-FIFO-7, V-STAT-1, V-STAT-2, V-STAT-3, V-STAT-4, V-TX-1, V-TX-2, V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-TX-7, V-RX-1, V-RX-2, V-RX-3, V-RX-4, V-RX-5, V-RX-6, V-I2C-1, V-I2C-2, V-I2C-3, V-I2C-4, V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-1, V-CC-2, V-CC-3, V-CC-4, V-CC-5, V-CC-6, V-CC-7, V-CC-8, V-CC-9, V-CC-10, V-CC-11, V-CC-12, V-CC-13, V-CC-14, V-CC-15, V-CC-16, V-CC-17, V-CC-18, V-CC-19, V-CC-20, V-CC-21, V-CC-24, V-CC-25, V-CC-26, V-CC-27, V-CC-28, V-CC-29, V-CC-30.

## ENV-4 · environment

While PRESETn is HIGH (1), PENABLE is LOW (0) on the first rising PCLK edge after reset deassertion and whenever PSELx is LOW (0); on the rising PCLK edge after a setup phase (PSELx=1 and PENABLE=0), PSELx stays HIGH (1) and PENABLE rises to HIGH (1); and on the rising PCLK edge after a completed access phase (PSELx=1, PENABLE=1, and PREADY=1), PENABLE falls to LOW (0) while PSELx either falls to 0 (idle) or remains 1 (back-to-back setup phase).

Specification source AMBA APB (APB1); §3.1, §5.2.

Applies to all checks.

## ENV-5 · environment

While PRESETn is HIGH (1), from an APB setup phase (PSELx=1, PENABLE=0) through the access phase (PSELx=1, PENABLE=1) until PREADY is HIGH (1) on a rising PCLK edge, PSELx, PADDR, PWRITE, and (when PWRITE=1) PWDATA hold their values unchanged, and while PSELx=1, PENABLE=1, and PREADY=0, PENABLE also remains HIGH (1).

Specification source AMBA APB (APB2); §3.1, §4.1.

Applies to all checks.

## ENV-6 · device_model

External board-level I2C wiring provides pull-ups so undriven SDA and SCL resolve to HIGH (1), and the external I2C peer uses open-drain drive (only pulling LOW (0) or releasing to high-Z, never driving HIGH against a controller-driven LOW, and releasing SDA whenever SDA_ENABLE indicates i2c is actively driving SDA).

Specification source §3, §5.4, §8; I2C (UM10204) (I2C1); Q10, Q18.

Applies to all checks.

## ENV-7 · device_model

During TX mode, whenever i2c releases SDA in a byte response phase to sample acknowledge, the external I2C peer drives SDA to either 0 (ACK) or 1 (released/NACK) while SCL is LOW (0) and holds SDA stable throughout the entire interval that SCL is HIGH (1).

Specification source §4.3, §5.4; I2C (UM10204) (I2C3, I2C4, I2C6); Q18.

Applies to all checks.

## ENV-8 · device_model

During RX mode, whenever i2c is not actively driving SDA (and not actively driving SCL per SCL_ENABLE when externally clocked), the external I2C peer presents valid I2C serial frames on SDA (and SCL if externally clocked): START is a HIGH-to-LOW transition on SDA while SCL is HIGH, STOP is a LOW-to-HIGH transition on SDA while SCL is HIGH, and during CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, and response phases SDA transitions only while SCL is LOW and holds stable while SCL is HIGH.

Specification source §4.4, §5.4; I2C (UM10204) (I2C2, I2C3, I2C4); Q16, Q19.

Applies to all checks.

## ENV-9 · fairness

During TX transfers, the external I2C peer does not drive NACK (SDA=1) indefinitely across consecutive retry attempts; it eventually drives ACK (SDA=0) during byte response phases so queued TX words can complete.

Specification source §4.3; I2C (UM10204) (I2C4, I2C6); Q15.

Applies to V-E2E-4, V-CC-14, V-CC-16, V-CC-27.

## ENV-10 · configuration

After initial PRESETn deassertion to HIGH (1), APB software writes the configuration register (0x0000_0008) and timeout register (0x0000_000C) before issuing TX data writes (0x0000_0000) or initiating serial RX transfers.

Specification source §4.6.

Applies to V-TX-1, V-RX-1, V-RX-2, V-RX-3, V-I2C-2, V-I2C-3, V-E2E-1, V-E2E-2, V-E2E-4, V-CC-14, V-CC-15, V-CC-16, V-CC-27, V-CC-28.

## ENV-11 · configuration

For TX-mode proof runs, software programs 0x0000_0008 with PWDATA[1:0]=2'b10 (TX mode) and issues no further APB writes to 0x0000_0008 or 0x0000_000C while the checked TX transfer sequence is active.

Specification source §4.1, §4.3, §4.6.

Applies to V-TX-1, V-TX-2, V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-I2C-2, V-I2C-3, V-E2E-1, V-E2E-4, V-CC-14, V-CC-16, V-CC-27.

## ENV-12 · configuration

For RX-mode proof runs, software programs 0x0000_0008 with PWDATA[1:0]=2'b01 (RX mode) and issues no further APB writes to 0x0000_0008 while the checked RX transfer sequence is active.

Specification source §4.1, §4.4, §4.6.

Applies to V-RX-1, V-RX-2, V-RX-3, V-E2E-2, V-CC-15, V-CC-28.

## ENV-13 · configuration

For normal TX and RX functional and completion proof runs (excluding extreme-value corner checks), software programs 0x0000_0008 with a non-zero timing divisor in PWDATA[13:2] (1..4095, structure: count_send_data, count_receive_data, 12 bits) and 0x0000_000C with a timeout value in PWDATA[13:0] that permits TX transfer start progression from IDLE.

Specification source §4.1, §4.3, §4.5, §5.4; structure: DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_timeout; Q7, Q9, Q22.

Applies to V-TX-1, V-TX-3, V-TX-4, V-TX-5, V-RX-1, V-RX-2, V-RX-3, V-I2C-2, V-I2C-3, V-E2E-1, V-E2E-2, V-E2E-4, V-CC-14, V-CC-15, V-CC-16, V-CC-27, V-CC-28.

## ENV-14 · precondition

Whenever PSELx is HIGH (1), (PADDR, PWRITE) selects only one of the four implemented APB operations: write (PWRITE=1) to 0x0000_0000, 0x0000_0008, or 0x0000_000C, or read (PWRITE=0) from 0x0000_0004.

Specification source §3.1, §4.1, §8.

Applies to V-E2E-1, V-E2E-2, V-E2E-3, V-E2E-4, V-CC-1, V-CC-4, V-CC-7, V-CC-13, V-CC-14, V-CC-16, V-CC-19, V-CC-22, V-CC-23, V-CC-24, V-CC-26, V-CC-27, V-CC-28.

## ENV-15 · precondition

During every TX byte response phase when i2c releases SDA to sample acknowledge, the external I2C peer drives SDA LOW (0, ACK) while SCL is HIGH (1).

Specification source §4.3; I2C (UM10204) (I2C4, I2C6); Q15.

Applies to V-TX-1, V-E2E-1.

## ENV-16 · precondition

During TX mode (when SCL_ENABLE indicates i2c is driving SCL), the external I2C peer leaves SCL released (high-Z) and does not pull SCL LOW for slave clock stretching.

Specification source §4.3, §5.4; I2C (UM10204) (I2C5); Q15, Q20.

Applies to V-TX-1, V-TX-2, V-TX-3, V-TX-4, V-TX-5, V-TX-6, V-I2C-2, V-I2C-3, V-E2E-1, V-E2E-4, V-CC-1, V-CC-14, V-CC-16, V-CC-22, V-CC-27.

## ENV-17 · precondition

While INT_RX is HIGH (1, indicating RX FIFO empty), the APB master does not issue an APB read transfer to 0x0000_0004 (PSELx=1, PWRITE=0, PADDR=0x0000_0004).

Specification source §3.1, §4.2, §4.5; Q4.

Applies to V-E2E-2, V-E2E-3, V-CC-4, V-CC-7, V-CC-19.

## ENV-18 · precondition

After programming TX configuration and timeout, the APB master issues between 1 and 15 accepted APB writes to 0x0000_0000 (within the provisional 15-entry TX FIFO depth) and then issues no further APB writes to 0x0000_0000 until INT_TX asserts HIGH (1).

Specification source §4.1, §4.3, §4.6, §5.3, §8; Q2, Q23.

Applies to V-E2E-4.

## ENV-19 · precondition

Between consecutive cycles in which INT_TX is HIGH (1, TX FIFO empty), the APB master issues at most 15 accepted APB writes to 0x0000_0000 (preventing TX FIFO overflow beyond the provisional 15-entry depth).

Specification source §3.1, §4.5, §5.3, §8; Q2, Q3, Q23.

Applies to V-E2E-1, V-CC-14, V-CC-16, V-CC-19, V-CC-27.
