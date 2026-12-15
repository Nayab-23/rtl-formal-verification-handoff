  // V-APB-7 / P64 / no MM tag
  // Source §3, §3.1, §5.2
  // Corner case IDs none
  // Signals PRDATA, RX_DATA_OUT, DUT_APB.READ_DATA_ON_RX, DUT_FIFO_RX.data_out
  // Intent PRDATA continuously equals DUT_APB.READ_DATA_ON_RX (RX_DATA_OUT / DUT_FIFO_RX.data_out) in the same cycle.
  a_V_APB_7_P64: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PRDATA == apb_READ_DATA_ON_RX && PRDATA == RX_DATA_OUT && RX_DATA_OUT == rx_data_out);

  // V-APB-8 / P107 / no MM tag
  // Source §3, §3.1, §4.1, §4.5, §5.2, §8
  // Corner case IDs none
  // Signals PSLVERR, error, DUT_I2C_INTERNAL_RX_TX.ERROR, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG
  // Intent PSLVERR equals error (DUT_I2C_INTERNAL_RX_TX.ERROR) in the same cycle, and error is 1 if and only if REGISTER_CONFIG[1:0] == 2'b11.
  a_V_APB_8_P107: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSLVERR == error && error == core_ERROR && core_ERROR == (mode == 3));

  // V-APB-9 / P34 / no MM tag
  // Source §3, §3.1, §4.5, §5.2, §8
  // Corner case IDs none
  // Signals INT_TX, INT_RX, tx_empty, rx_empty, TX_F_EMPTY, RX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY
  // Intent INT_TX continuously mirrors tx_empty (DUT_I2C_INTERNAL_RX_TX.TX_EMPTY and TX_F_EMPTY) as a level output in the same cycle, and INT_RX continuously mirrors rx_empty (DUT_I2C_INTERNAL_RX_TX.RX_EMPTY and RX_F_EMPTY) as a level output in the same cycle.
  a_V_APB_9_P34: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_TX == tx_empty && tx_empty == core_TX_EMPTY && core_TX_EMPTY == tx_f_empty && INT_RX == rx_empty && rx_empty == core_RX_EMPTY && core_RX_EMPTY == rx_f_empty);
