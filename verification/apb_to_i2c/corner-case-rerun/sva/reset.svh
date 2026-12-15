  // Plan V-RST-1. Corner cases none.
  // Referenced plan signals: PRESETn, RESET_N, DUT_FIFO_TX.reset, DUT_FIFO_RX.reset.
  // Intent: RESET_N (DUT_FIFO_TX.reset and DUT_FIFO_RX.reset) equals the logical inverse of PRESETn in the same cycle (1 when PRESETn=0, 0 when PRESETn=1).
  a_V_RST_1_1: assert property (@(posedge PCLK)
    RESET_N == !PRESETn && tx_reset == RESET_N && rx_reset == RESET_N);

  // Plan V-RST-2. Corner cases none.
  // Referenced plan signals: PRESETn, RESET_N, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full, INT_TX, INT_RX.
  // Intent: When PRESETn=0 (RESET_N=1), DUT_FIFO_TX and DUT_FIFO_RX clear wr_ptr, rd_ptr, and counter to 0, asserting DUT_FIFO_TX.f_empty, DUT_FIFO_RX.f_empty, INT_TX, and INT_RX high and deasserting DUT_FIFO_TX.f_full and DUT_FIFO_RX.f_full low.
  a_V_RST_2_1: assert property (@(posedge PCLK)
    !PRESETn |=> fifo_tx_reset_ok && fifo_rx_reset_ok);

  // Plan V-RST-3. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, IDLE.
  // Intent: When PRESETn=0, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.state_tx, and DUT_I2C_INTERNAL_RX_TX.state_rx are reset so that both TX and RX control state machines are in IDLE.
  a_V_RST_3_1: assert property (@(posedge PCLK)
    !PRESETn |=> reset_ok);

  // Plan V-RST-4. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, RESET_N, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, SDA_ENABLE, SCL_ENABLE, SDA, SCL, PREADY.
  // Intent: 'Open: whether PRESETn and RESET_N are synchronous or asynchronous, which clock edge fifo uses, and the exact numeric reset values of DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, SDA_ENABLE, SCL_ENABLE, SDA, SCL, and PREADY under PRESETn=0 must be decided.'
  // Interpretation: RTL resets the sampled registers synchronously at posedge PCLK. Line and APB output reset policy remains open.
  a_V_RST_4_1: assert property (@(posedge PCLK)
    !PRESETn |=> reset_ok && core_count_send_data == 0 && core_count_receive_data == 0 && core_count_timeout == 0);
