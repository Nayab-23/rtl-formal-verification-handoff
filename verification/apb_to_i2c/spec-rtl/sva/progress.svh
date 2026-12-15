  // V-E2E-1 / P88 / no MM tag
  // Source §4.2, §4.3, §5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PADDR, PWRITE, PSELx, PENABLE, PWDATA, PREADY, REGISTER_CONFIG, TX_F_FULL, TX_RD_EN, TX_DATA_OUT, SDA, SCL, DUT_FIFO_TX.counter
  // Intent Every 32-bit word pushed by an accepted APB write to 0x0000_0000 (while TX_F_FULL==0) in TX mode (DATA_CONFIG_REG[1:0]==2'b10) with non-blocking timeout and an acknowledging I2C slave eventually produces exactly one complete 4-byte I2C serial frame on SDA and SCL carrying all 32 bits unchanged in FIFO order, and pops DUT_FIFO_TX exactly once.
  // DEPENDS ON open Vplan wording
  // Uses a captured independent FIFO slot and verifies ordered pop/frame markers. Per-bit MSB-first is the explicit candidate; exact external peer ACK and a fully resolved frame scoreboard are separate.
  a_V_E2E_1_P88: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_enqueue_progress);

  // V-E2E-1 / P88 / no MM tag
  // Source §4.2, §4.3, §5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PADDR, PWRITE, PSELx, PENABLE, PWDATA, PREADY, REGISTER_CONFIG, TX_F_FULL, TX_RD_EN, TX_DATA_OUT, SDA, SCL, DUT_FIFO_TX.counter
  // Intent Every 32-bit word pushed by an accepted APB write to 0x0000_0000 (while TX_F_FULL==0) in TX mode (DATA_CONFIG_REG[1:0]==2'b10) with non-blocking timeout and an acknowledging I2C slave eventually produces exactly one complete 4-byte I2C serial frame on SDA and SCL carrying all 32 bits unchanged in FIFO order, and pops DUT_FIFO_TX exactly once.
  // DEPENDS ON open Vplan wording
  // Uses a captured independent FIFO slot and verifies ordered pop/frame markers. Per-bit MSB-first is the explicit candidate; exact external peer ACK and a fully resolved frame scoreboard are separate.
  a_V_E2E_1_P88_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid |-> tx_ordered && tx_frame_open && tx_final_ack);

  // V-E2E-1 / P88 / no MM tag
  // Source §4.2, §4.3, §5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PADDR, PWRITE, PSELx, PENABLE, PWDATA, PREADY, REGISTER_CONFIG, TX_F_FULL, TX_RD_EN, TX_DATA_OUT, SDA, SCL, DUT_FIFO_TX.counter
  // Intent Every 32-bit word pushed by an accepted APB write to 0x0000_0000 (while TX_F_FULL==0) in TX mode (DATA_CONFIG_REG[1:0]==2'b10) with non-blocking timeout and an acknowledging I2C slave eventually produces exactly one complete 4-byte I2C serial frame on SDA and SCL carrying all 32 bits unchanged in FIFO order, and pops DUT_FIFO_TX exactly once.
  // DEPENDS ON open Vplan wording
  // Uses a captured independent FIFO slot and verifies ordered pop/frame markers. Per-bit MSB-first is the explicit candidate; exact external peer ACK and a fully resolved frame scoreboard are separate.
  a_V_E2E_1_P88_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL |-> SDA == current_tx_word[tx_msb_index]);

  // V-E2E-4 / P110 / no MM tag
  // Source §4.1, §4.5
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RX_WRITE_ENA, error, PSLVERR, IDLE
  // Intent While REGISTER_CONFIG[1:0] is 2'b00 (idle) or 2'b11 (error) and both FSMs are in IDLE, neither TX nor RX initiates a serial transfer, TX_RD_EN and RX_WRITE_ENA never assert, and in 2'b11 ERROR and PSLVERR remain asserted.
  a_V_E2E_4_P110: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode inside {2'd0,2'd3} && !tx_active && !rx_active |=> !tx_active && !rx_active && !TX_RD_EN && !RX_WRITE_ENA);

  // V-E2E-4 / P110 / no MM tag
  // Source §4.1, §4.5
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RX_WRITE_ENA, error, PSLVERR, IDLE
  // Intent While REGISTER_CONFIG[1:0] is 2'b00 (idle) or 2'b11 (error) and both FSMs are in IDLE, neither TX nor RX initiates a serial transfer, TX_RD_EN and RX_WRITE_ENA never assert, and in 2'b11 ERROR and PSLVERR remain asserted.
  a_V_E2E_4_P110_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 |-> core_ERROR && PSLVERR);
