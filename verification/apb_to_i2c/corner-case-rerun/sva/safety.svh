  // Plan V-CFG-1. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG.
  // Intent: When an APB write to 0x0000_0008 is accepted (PSELx=1, PENABLE=1, PWRITE=1, PADDR=0x0000_0008, PREADY=1) on a rising edge of PCLK while PRESETn=1, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG (REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG) updates to PWDATA[13:0] from the next clock edge.
  a_V_CFG_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write |=> REGISTER_CONFIG == $past(PWDATA[13:0]) && apb_INTERNAL_I2C_REGISTER_CONFIG == REGISTER_CONFIG && core_DATA_CONFIG_REG == REGISTER_CONFIG);

  // Plan V-CFG-2. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX.
  // Intent: When an APB write to 0x0000_000C is accepted (PSELx=1, PENABLE=1, PWRITE=1, PADDR=0x0000_000C, PREADY=1) on a rising edge of PCLK while PRESETn=1, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT (TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX) updates to PWDATA[13:0] from the next clock edge.
  a_V_CFG_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write |=> TIMEOUT_CONFIG == $past(PWDATA[13:0]) && apb_INTERNAL_I2C_REGISTER_TIMEOUT == TIMEOUT_CONFIG && core_TIMEOUT_TX == TIMEOUT_CONFIG);

  // Plan V-CFG-3. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: While PRESETn=1, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG retains its value on every rising PCLK edge without an accepted APB write to 0x0000_0008, and DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT retains its value on every rising PCLK edge without an accepted APB write to 0x0000_000C.
  a_V_CFG_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !cfg_write |=> $stable(REGISTER_CONFIG));

  // Plan V-CFG-3. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: While PRESETn=1, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG retains its value on every rising PCLK edge without an accepted APB write to 0x0000_0008, and DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT retains its value on every rising PCLK edge without an accepted APB write to 0x0000_000C.
  a_V_CFG_3_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !timeout_write |=> $stable(TIMEOUT_CONFIG));

  // Plan V-CFG-4. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: During TX and RX serial phases, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[13:2] is compared against DUT_I2C_INTERNAL_RX_TX.count_send_data in TX mode and DUT_I2C_INTERNAL_RX_TX.count_receive_data in RX mode to govern per-phase serial timing.
  a_V_CFG_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && core_count_send_data != divisor |=> $stable(core_state_tx));

  // Plan V-CFG-4. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: During TX and RX serial phases, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[13:2] is compared against DUT_I2C_INTERNAL_RX_TX.count_send_data in TX mode and DUT_I2C_INTERNAL_RX_TX.count_receive_data in RX mode to govern per-phase serial timing.
  a_V_CFG_4_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && core_count_receive_data != divisor |=> $stable(core_state_rx));

  // Plan V-CFG-5. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, IDLE.
  // Intent: When DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b00 (idle mode) and the state machines are in IDLE, no new TX transfer starts from IDLE, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en is never asserted, and no new RX transfer starts from IDLE.
  a_V_CFG_5_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active |=> !tx_active && !rx_active && !core_fifo_tx_rd_en);

  // Plan V-STAT-1. Corner cases none.
  // Referenced plan signals: INT_TX, DUT_APB.TX_EMPTY, tx_empty, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, TX_F_EMPTY, DUT_FIFO_TX.f_empty.
  // Intent: INT_TX combinationally mirrors DUT_APB.TX_EMPTY (tx_empty, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, TX_F_EMPTY, DUT_FIFO_TX.f_empty) as a level status signal in the same cycle.
  a_V_STAT_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_TX == apb_INT_TX && INT_TX == apb_TX_EMPTY && INT_TX == tx_empty && INT_TX == core_TX_EMPTY && INT_TX == tx_f_empty);

  // Plan V-STAT-2. Corner cases none.
  // Referenced plan signals: INT_RX, DUT_APB.RX_EMPTY, rx_empty, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, RX_F_EMPTY, DUT_FIFO_RX.f_empty.
  // Intent: INT_RX combinationally mirrors DUT_APB.RX_EMPTY (rx_empty, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, RX_F_EMPTY, DUT_FIFO_RX.f_empty) as a level status signal in the same cycle.
  a_V_STAT_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_RX == apb_INT_RX && INT_RX == apb_RX_EMPTY && INT_RX == rx_empty && INT_RX == core_RX_EMPTY && INT_RX == rx_f_empty);

  // Plan V-STAT-3. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.ERROR, error, DUT_APB.ERROR, PSLVERR.
  // Intent: Whenever DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] equals 2'b11 (error mode), DUT_I2C_INTERNAL_RX_TX.ERROR (error, DUT_APB.ERROR) is asserted high and propagates combinationally to PSLVERR=1 in the same cycle.
  a_V_STAT_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 |-> core_ERROR && error && apb_ERROR && PSLVERR);

  // Plan V-STAT-4. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.ERROR, error, DUT_APB.ERROR, PSLVERR.
  // Intent: Whenever DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b00, 2'b01, or 2'b10, DUT_I2C_INTERNAL_RX_TX.ERROR and PSLVERR are low in the same cycle.
  a_V_STAT_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 3 |-> !core_ERROR && !error && !apb_ERROR && !PSLVERR);
