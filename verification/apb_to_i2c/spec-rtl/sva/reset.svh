  // V-RST-1 / P175 / no MM tag
  // Source §4.6, §7
  // Corner case IDs none
  // Signals PRESETn, RESET_N
  // Intent Active-low PRESETn=0 asserts RESET_N=1 in the same cycle, and PRESETn=1 deasserts RESET_N=0 in the same cycle.
  a_V_RST_1_P175: assert property (@(posedge PCLK)
    RESET_N == !PRESETn && tx_reset == RESET_N && rx_reset == RESET_N);

  // V-RST-2 / P126 / no MM tag
  // Source §4.6, §7
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT
  // Intent When PRESETn=0 at posedge PCLK, APB configuration register REGISTER_CONFIG (DUT_APB.INTERNAL_I2C_REGISTER_CONFIG) and timeout register TIMEOUT_CONFIG (DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT) are reset on that clock edge.
  a_V_RST_2_P126: assert property (@(posedge PCLK)
    !PRESETn |=> REGISTER_CONFIG == 0 && TIMEOUT_CONFIG == 0);

  // V-RST-3 / P33 / no MM tag
  // Source §4.6, §5.3, §7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, TX_F_EMPTY, RX_F_EMPTY, TX_F_FULL, RX_F_FULL, INT_TX, INT_RX
  // Intent When PRESETn=0 (RESET_N=1) at posedge PCLK, DUT_FIFO_TX and DUT_FIFO_RX reset wr_ptr, rd_ptr, and counter to 0 on that clock edge, asserting TX_F_EMPTY, RX_F_EMPTY, INT_TX, and INT_RX and deasserting TX_F_FULL and RX_F_FULL.
  a_V_RST_3_P33: assert property (@(posedge PCLK)
    !PRESETn |=> fifo_tx_reset_ok && fifo_rx_reset_ok);

  // V-RST-4 / P189 / no MM tag
  // Source §4.6, §7
  // Corner case IDs none
  // Signals PCLK, PRESETn, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.RESPONSE, IDLE
  // Intent When PRESETn=0 at posedge PCLK, TX and RX control state machines (DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx) return to IDLE, TX_RD_EN (fifo_tx_rd_en) and RX_WRITE_ENA (fifo_rx_wr_en) deassert to 0, and timing, byte-group, and timeout counters reset on that clock edge.
  a_V_RST_4_P189: assert property (@(posedge PCLK)
    !PRESETn |=> !tx_active && !rx_active && !TX_RD_EN && !RX_WRITE_ENA && {core_count_send_data,core_count_receive_data,core_count_timeout,core_count_tx,core_count_rx} == 0);

  // V-RST-5 / P127 / no MM tag
  // Source §4.1, §4.6
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RX_WRITE_ENA, IDLE
  // Intent After PRESETn deasserts to 1 and before software programs REGISTER_CONFIG to a transfer mode, neither TX nor RX starts a serial transfer and neither TX_RD_EN nor RX_WRITE_ENA asserts.
  a_V_RST_5_P127: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !saw_config |-> !tx_active && !rx_active && !TX_RD_EN && !RX_WRITE_ENA);
