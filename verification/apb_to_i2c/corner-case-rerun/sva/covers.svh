  // Activation for V-RST-2, a_V_RST_2_1.
  act_a_V_RST_2_1: cover property (@(posedge PCLK)
    !PRESETn);

  // Activation for V-RST-3, a_V_RST_3_1.
  act_a_V_RST_3_1: cover property (@(posedge PCLK)
    !PRESETn);

  // Activation for V-RST-4, a_V_RST_4_1.
  act_a_V_RST_4_1: cover property (@(posedge PCLK)
    !PRESETn);

  // Activation for V-FIFO-1, a_V_FIFO_1_1.
  act_a_V_FIFO_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && !tx_rd_en);

  // Activation for V-FIFO-1, a_V_FIFO_1_2.
  act_a_V_FIFO_1_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && !tx_wr_en);

  // Activation for V-FIFO-2, a_V_FIFO_2_1.
  act_a_V_FIFO_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && !rx_rd_en);

  // Activation for V-FIFO-2, a_V_FIFO_2_2.
  act_a_V_FIFO_2_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && !rx_wr_en);

  // Activation for V-FIFO-5, a_V_FIFO_5_1.
  act_a_V_FIFO_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en);

  // Activation for V-FIFO-5, a_V_FIFO_5_2.
  act_a_V_FIFO_5_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en);

  // Activation for V-CFG-1, a_V_CFG_1_1.
  act_a_V_CFG_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write);

  // Activation for V-CFG-2, a_V_CFG_2_1.
  act_a_V_CFG_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write);

  // Activation for V-CFG-3, a_V_CFG_3_1.
  act_a_V_CFG_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !cfg_write);

  // Activation for V-CFG-3, a_V_CFG_3_2.
  act_a_V_CFG_3_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !timeout_write);

  // Activation for V-CFG-4, a_V_CFG_4_1.
  act_a_V_CFG_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && core_count_send_data != divisor);

  // Activation for V-CFG-4, a_V_CFG_4_2.
  act_a_V_CFG_4_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && core_count_receive_data != divisor);

  // Activation for V-CFG-5, a_V_CFG_5_1.
  act_a_V_CFG_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active);

  // Activation for V-STAT-3, a_V_STAT_3_1.
  act_a_V_STAT_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3);

  // Activation for V-STAT-4, a_V_STAT_4_1.
  act_a_V_STAT_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 3);

  // Activation for V-APB-1, a_V_APB_1_1.
  act_a_V_APB_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal);

  // Activation for V-APB-2, a_V_APB_2_1.
  act_a_V_APB_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase);

  // Activation for V-APB-2, a_V_APB_2_2.
  act_a_V_APB_2_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase);

  // Activation for V-APB-3, a_V_APB_3_1.
  act_a_V_APB_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr);

  // Activation for V-APB-4, a_V_APB_4_1.
  act_a_V_APB_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA);

  // Activation for V-APB-5, a_V_APB_5_1.
  act_a_V_APB_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && rx_addr);

  // Activation for V-APB-6, a_V_APB_6_1.
  act_a_V_APB_6_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RD_EN);

  // Activation for V-APB-7, a_V_APB_7_1.
  act_a_V_APB_7_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr);

  // Activation for V-I2C-1, a_V_I2C_1_1.
  act_a_V_I2C_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits);

  // Activation for V-I2C-1, a_V_I2C_1_2.
  act_a_V_I2C_1_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_active);

  // Activation for V-I2C-2, a_V_I2C_2_1.
  act_a_V_I2C_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_start));

  // Activation for V-I2C-2, a_V_I2C_2_2.
  act_a_V_I2C_2_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_stop));

  // Activation for V-I2C-3, a_V_I2C_3_1.
  act_a_V_I2C_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && SDA_ENABLE && SCL_ENABLE && SCL && $past(SCL));

  // Activation for V-TX-2, a_V_TX_2_1.
  act_a_V_TX_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_f_empty);

  // Activation for V-TX-3, a_V_TX_3_1.
  act_a_V_TX_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL);

  // Activation for V-TX-4, a_V_TX_4_1.
  act_a_V_TX_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_response_complete && core_RESPONSE);

  // Activation for V-TX-5, a_V_TX_5_1.
  act_a_V_TX_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && core_fifo_tx_rd_en);

  // Activation for V-TX-6, a_V_TX_6_1.
  act_a_V_TX_6_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && timeout_count <= core_TIMEOUT_TX && !SDA && !SCL);

  // Activation for V-TX-6, a_V_TX_6_2.
  act_a_V_TX_6_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && timeout_count >= core_TIMEOUT_TX);

  // Activation for V-TX-7, a_V_TX_7_1.
  act_a_V_TX_7_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL && SDA_ENABLE);

  // Activation for V-RX-2, a_V_RX_2_1.
  act_a_V_RX_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && SCL && core_count_receive_data == divisor);

  // Activation for V-RX-3, a_V_RX_3_1.
  act_a_V_RX_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_response_complete && core_RESPONSE);

  // Activation for V-RX-4, a_V_RX_4_1.
  act_a_V_RX_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active);

  // Activation for V-RX-6, a_V_RX_6_1.
  act_a_V_RX_6_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && SCL && core_count_receive_data == divisor);

  // Activation for V-TX-1, a_V_TX_1_1.
  act_a_V_TX_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_eligible);

  // Activation for V-TX-1, a_V_TX_1_2.
  act_a_V_TX_1_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active);

  // Activation for V-RX-1, a_V_RX_1_1.
  act_a_V_RX_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(rx_active));

  // Activation for V-RX-5, a_V_RX_5_1.
  act_a_V_RX_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP));

  // Activation for V-E2E-1, a_V_E2E_1_1.
  act_a_V_E2E_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid);

  // Activation for V-E2E-1, a_V_E2E_1_2.
  act_a_V_E2E_1_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_push_valid);

  // Activation for V-E2E-2, a_V_E2E_2_1.
  act_a_V_E2E_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP));

  // Activation for V-E2E-2, a_V_E2E_2_2.
  act_a_V_E2E_2_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid);

  // Activation for V-E2E-3, a_V_E2E_3_1.
  act_a_V_E2E_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid);

  // Activation for V-E2E-3, a_V_E2E_3_2.
  act_a_V_E2E_3_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && !rx_wr_en);

  // Activation for V-E2E-4, a_V_E2E_4_1.
  act_a_V_E2E_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending);

  // Activation for V-CC-1, a_V_CC_1_1.
  act_a_V_CC_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid);

  // Activation for V-CC-1, a_V_CC_1_2.
  act_a_V_CC_1_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 14 && tx_push_valid && !tx_rd_en);

  // Activation for V-CC-1, a_V_CC_1_3.
  act_a_V_CC_1_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && tx_pop_valid && !tx_wr_en);

  // Activation for V-CC-2, a_V_CC_2_1.
  act_a_V_CC_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && !tx_rd_en);

  // Activation for V-CC-3, a_V_CC_3_1.
  act_a_V_CC_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_rd_en && !tx_wr_en);

  // Activation for V-CC-4, a_V_CC_4_1.
  act_a_V_CC_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 14 && rx_push_valid && !rx_rd_en);

  // Activation for V-CC-4, a_V_CC_4_2.
  act_a_V_CC_4_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid);

  // Activation for V-CC-4, a_V_CC_4_3.
  act_a_V_CC_4_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && rx_pop_valid && !rx_wr_en);

  // Activation for V-CC-5, a_V_CC_5_1.
  act_a_V_CC_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && rx_wr_en && !rx_rd_en);

  // Activation for V-CC-6, a_V_CC_6_1.
  act_a_V_CC_6_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_rd_en && !rx_wr_en);

  // Activation for V-CC-7, a_V_CC_7_1.
  act_a_V_CC_7_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && tx_wr_ptr == 15);

  // Activation for V-CC-7, a_V_CC_7_2.
  act_a_V_CC_7_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_rd_ptr == 15);

  // Activation for V-CC-7, a_V_CC_7_3.
  act_a_V_CC_7_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && rx_wr_ptr == 15);

  // Activation for V-CC-7, a_V_CC_7_4.
  act_a_V_CC_7_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && rx_rd_ptr == 15);

  // Activation for V-CC-8, a_V_CC_8_1.
  act_a_V_CC_8_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && tx_bits && core_count_send_data == 4095);

  // Activation for V-CC-8, a_V_CC_8_2.
  act_a_V_CC_8_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && rx_bits && core_count_receive_data == 4095);

  // Activation for V-CC-9, a_V_CC_9_1.
  act_a_V_CC_9_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && core_count_timeout == 4095 && core_TIMEOUT_TX >= 4095);

  // Activation for V-CC-10, a_V_CC_10_1.
  act_a_V_CC_10_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && core_count_tx == 3);

  // Activation for V-CC-10, a_V_CC_10_2.
  act_a_V_CC_10_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && core_count_rx == 3);

  // Activation for V-CC-11, a_V_CC_11_1.
  act_a_V_CC_11_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd1,12'd4095} && tx_bits && core_count_send_data == divisor);

  // Activation for V-CC-11, a_V_CC_11_2.
  act_a_V_CC_11_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd1,12'd4095} && rx_bits && core_count_receive_data == divisor);

  // Activation for V-CC-12, a_V_CC_12_1.
  act_a_V_CC_12_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending && !tx_active && core_TIMEOUT_TX inside {14'd0,14'd1,14'd4095,14'd16383});

  // Activation for V-CC-13, a_V_CC_13_1.
  act_a_V_CC_13_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal);

  // Activation for V-CC-14, a_V_CC_14_1.
  act_a_V_CC_14_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_counter > 1);

  // Activation for V-CC-15, a_V_CC_15_1.
  act_a_V_CC_15_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && core_state_rx == STOP) ##1 (mode == 1 && rx_active && core_state_rx != STOP));

  // Activation for V-CC-16, a_V_CC_16_1.
  act_a_V_CC_16_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && accepted && tx_addr && !tx_f_full);

  // Activation for V-CC-17, a_V_CC_17_1.
  act_a_V_CC_17_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && core_RESPONSE) ##[1:$] (mode == 2 && tx_ack && core_RESPONSE));

  // Activation for V-CC-17, a_V_CC_17_2.
  act_a_V_CC_17_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && !SCL);

  // Activation for V-CC-18, a_V_CC_18_1.
  act_a_V_CC_18_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal);

  // Activation for V-CC-18, a_V_CC_18_2.
  act_a_V_CC_18_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal);

  // Activation for V-CC-19, a_V_CC_19_1.
  act_a_V_CC_19_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_push_valid);

  // Activation for V-CC-19, a_V_CC_19_2.
  act_a_V_CC_19_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_bits && rx_pop_valid);

  // Activation for V-CC-20, a_V_CC_20_1.
  act_a_V_CC_20_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && mode != PWDATA[1:0]);

  // Activation for V-CC-21, a_V_CC_21_1.
  act_a_V_CC_21_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active));

  // Activation for V-CC-21, a_V_CC_21_2.
  act_a_V_CC_21_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write && !tx_active);

  // Activation for V-CC-22, a_V_CC_22_1.
  act_a_V_CC_22_1: cover property (@(posedge PCLK)
    (PRESETn && tx_active && tx_pending) ##1 !PRESETn);

  // Activation for V-CC-23, a_V_CC_23_1.
  act_a_V_CC_23_1: cover property (@(posedge PCLK)
    (PRESETn && (rx_active || access_phase)) ##1 !PRESETn);

  // Activation for V-CC-24, a_V_CC_24_1.
  act_a_V_CC_24_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en);

  // Activation for V-CC-24, a_V_CC_24_2.
  act_a_V_CC_24_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en);

  // Activation for V-CC-24, a_V_CC_24_3.
  act_a_V_CC_24_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_empty);

  // Activation for V-CC-24, a_V_CC_24_4.
  act_a_V_CC_24_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty);

  // Activation for V-CC-24, a_V_CC_24_5.
  act_a_V_CC_24_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_full);

  // Activation for V-CC-24, a_V_CC_24_6.
  act_a_V_CC_24_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full);

  // Activation for V-CC-25, a_V_CC_25_1.
  act_a_V_CC_25_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] != mode && (tx_rd_en || rx_wr_en));

  // Activation for V-CC-26, a_V_CC_26_1.
  act_a_V_CC_26_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && mode == 3 && PWDATA[1:0] != 3);

  // Activation for V-CC-27, a_V_CC_27_1.
  act_a_V_CC_27_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_response_complete && core_RESPONSE) ##1 (core_state_tx == NACK));

  // Activation for V-CC-28, a_V_CC_28_1.
  act_a_V_CC_28_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_response_complete && core_RESPONSE) ##1 (core_state_rx inside {NACK,DELAY_BYTES}));

  // Activation for V-CC-29, a_V_CC_29_1.
  act_a_V_CC_29_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && $rose(tx_pending));

  // Activation for V-CC-30, a_V_CC_30_1.
  act_a_V_CC_30_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && |PWDATA[31:14]);

  // Activation for V-CC-30, a_V_CC_30_2.
  act_a_V_CC_30_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write && |PWDATA[31:14]);

  // Plan COV-1. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WR_ENA, DUT_FIFO_TX.f_empty, INT_TX.
  // Intent: An accepted APB write to 0x0000_0000 asserts PREADY and DUT_APB.WR_ENA, pushes PWDATA into DUT_FIFO_TX, and deasserts DUT_FIFO_TX.f_empty and INT_TX from 1 to 0.
  c_COV_1_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_f_empty && accepted && tx_addr) ##1 (!tx_f_empty && !INT_TX && tx_data_out == $past(PWDATA)));

  // Plan COV-2. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA, DUT_APB.RD_ENA, DUT_FIFO_RX.data_out.
  // Intent: An accepted APB read from 0x0000_0004 asserts PREADY and DUT_APB.RD_ENA and returns a valid 32-bit RX FIFO word on PRDATA.
  c_COV_2_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && rx_addr && rx_pop_valid && PRDATA == rx_data_out));

  // Plan COV-3. Corner cases none.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, PREADY, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX.
  // Intent: Accepted APB writes to 0x0000_0008 and 0x0000_000C program all four operating modes (2'b00 idle, 2'b01 RX, 2'b10 TX, 2'b11 error), a non-zero timing divisor in DATA_CONFIG_REG[13:2], and a non-zero TIMEOUT_TX value.
  c_COV_3_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 0) ##[1:$] (cfg_write && PWDATA[1:0] == 1) ##[1:$] (cfg_write && PWDATA[1:0] == 2) ##[1:$] (cfg_write && PWDATA[1:0] == 3) ##[1:$] timeout_write);

  // Plan COV-4. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, SDA, SCL, SDA_ENABLE, SCL_ENABLE, IDLE, START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, response state, STOP.
  // Intent: A complete TX transfer in TX mode (DATA_CONFIG_REG[1:0]=2'b10) visits IDLE, START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, each response state with ACK, asserts fifo_tx_rd_en, visits STOP, returns to IDLE, and exercises SDA_ENABLE and SCL_ENABLE.
  // Interpretation: The first cover observes phase order after starting in the configured scenario and allows mode changes. The second requires mode 10 throughout the complete frame and pop.
  c_COV_4_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !tx_active && tx_pending) ##[1:$] tx_phases ##[0:$] tx_pop_valid);

  // Plan COV-4. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, SDA, SCL, SDA_ENABLE, SCL_ENABLE, IDLE, START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, response state, STOP.
  // Intent: A complete TX transfer in TX mode (DATA_CONFIG_REG[1:0]=2'b10) visits IDLE, START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, each response state with ACK, asserts fifo_tx_rd_en, visits STOP, returns to IDLE, and exercises SDA_ENABLE and SCL_ENABLE.
  // Interpretation: The first cover observes phase order after starting in the configured scenario and allows mode changes. The second requires mode 10 throughout the complete frame and pop.
  c_COV_4_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2) throughout ((!tx_active && tx_pending) ##[1:$] tx_phases ##[0:$] tx_pop_valid));

  // Plan COV-5. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, SDA, SCL, IDLE, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, response state.
  // Intent: A complete RX transfer in RX mode (DATA_CONFIG_REG[1:0]=2'b01) visits IDLE, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, and response states, assembling a non-zero 32-bit word on DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in.
  // Interpretation: The first cover observes phase order and push after starting in RX mode. The second requires RX mode throughout the complete frame and push.
  c_COV_5_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && !rx_active) ##[1:$] rx_phases ##[0:$] rx_push_valid);

  // Plan COV-5. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, SDA, SCL, IDLE, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, response state.
  // Intent: A complete RX transfer in RX mode (DATA_CONFIG_REG[1:0]=2'b01) visits IDLE, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, and response states, assembling a non-zero 32-bit word on DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in.
  // Interpretation: The first cover observes phase order and push after starting in RX mode. The second requires RX mode throughout the complete frame and push.
  c_COV_5_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1) throughout (!rx_active ##[1:$] rx_phases ##[0:$] rx_push_valid));

  // Plan COV-6. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_FIFO_RX.f_empty, INT_RX.
  // Intent: DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en asserts to push an assembled 32-bit word into DUT_FIFO_RX, deasserting DUT_FIFO_RX.f_empty and INT_RX from 1 to 0.
  c_COV_6_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_push_valid && rx_f_empty) ##1 (!rx_f_empty && !INT_RX));

  // Plan COV-7. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR.
  // Intent: Error mode (DATA_CONFIG_REG[1:0]=2'b11) is reached with DUT_I2C_INTERNAL_RX_TX.ERROR=1 and PSLVERR=1 asserted.
  c_COV_7_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && core_ERROR && PSLVERR);

  // Plan COV-8. Corner cases none.
  // Referenced plan signals: PRESETn, RESET_N, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_APB.WR_ENA.
  // Intent: PRESETn is asserted low (driving RESET_N=1) and then deasserted high (RESET_N=0), followed by configuration writes to 0x0000_0008 and 0x0000_000C and a TX FIFO push at 0x0000_0000.
  c_COV_8_1: cover property (@(posedge PCLK)
    (!PRESETn && RESET_N) ##1 (PRESETn && !RESET_N) ##[1:$] cfg_write ##[1:$] timeout_write);

  // Plan COV-9. Corner cases CC-1.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, INT_TX.
  // Intent: DUT_FIFO_TX is filled with 15 APB writes at 0x0000_0000 until counter==15 and f_full==1, then completely drained by 15 TX pops until counter==0, f_empty==1, and INT_TX==1.
  c_COV_9_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty ##[1:$] tx_f_full ##[1:$] (tx_f_empty && INT_TX));

  // Plan COV-10. Corner cases CC-2.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, DUT_FIFO_TX.f_full, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr.
  // Intent: DUT_FIFO_TX holds 15 entries (counter==15, f_full==1) and an additional APB write to 0x0000_0000 is requested with no concurrent TX pop.
  c_COV_10_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && access_phase && tx_addr && !tx_rd_en);

  // Plan COV-11. Corner cases CC-3.
  // Referenced plan signals: DUT_FIFO_TX.f_empty, DUT_FIFO_TX.counter, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en.
  // Intent: DUT_FIFO_TX is empty (counter==0, f_empty==1) while DUT_FIFO_TX.rd_en (DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en) is asserted.
  c_COV_11_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_rd_en);

  // Plan COV-12. Corner cases CC-4.
  // Referenced plan signals: DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, INT_RX, PRDATA.
  // Intent: DUT_FIFO_RX is filled to counter==15 (f_full==1) without APB reads and then drained via 15 APB reads at 0x0000_0004 until counter==0, f_empty==1, and INT_RX==1.
  c_COV_12_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty ##[1:$] rx_f_full ##[1:$] (rx_f_empty && INT_RX));

  // Plan COV-13. Corner cases CC-5.
  // Referenced plan signals: DUT_FIFO_RX.f_full, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en.
  // Intent: DUT_FIFO_RX holds 15 entries (counter==15, f_full==1) and one additional write is requested via DUT_FIFO_RX.wr_en with no concurrent APB read.
  c_COV_13_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && rx_wr_en && !rx_rd_en);

  // Plan COV-14. Corner cases CC-6.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.counter, DUT_FIFO_RX.rd_ptr.
  // Intent: DUT_FIFO_RX is empty (counter==0, f_empty==1) and an APB read to 0x0000_0004 is requested.
  c_COV_14_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && access_phase && rx_addr);

  // Plan COV-15. Corner cases CC-7.
  // Referenced plan signals: DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr.
  // Intent: More than 16 pushes and pops execute through DUT_FIFO_TX and DUT_FIFO_RX so wr_ptr and rd_ptr reach 15 and wrap back to 0.
  c_COV_15_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push_valid && tx_wr_ptr == 15) ##1 (tx_wr_ptr == 0) ##[1:$] (tx_pop_valid && tx_rd_ptr == 15) ##1 (tx_rd_ptr == 0));

  // Plan COV-15. Corner cases CC-7.
  // Referenced plan signals: DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr.
  // Intent: More than 16 pushes and pops execute through DUT_FIFO_TX and DUT_FIFO_RX so wr_ptr and rd_ptr reach 15 and wrap back to 0.
  c_COV_15_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_push_valid && rx_wr_ptr == 15) ##1 (rx_wr_ptr == 0) ##[1:$] (rx_pop_valid && rx_rd_ptr == 15) ##1 (rx_rd_ptr == 0));

  // Plan COV-16. Corner cases CC-8.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data.
  // Intent: DATA_CONFIG_REG[13:2] is programmed to 4095 and TX/RX serial phases advance so count_send_data and count_receive_data reach 4095 and step past.
  c_COV_16_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && tx_bits && core_count_send_data == 4095);

  // Plan COV-16. Corner cases CC-8.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data.
  // Intent: DATA_CONFIG_REG[13:2] is programmed to 4095 and TX/RX serial phases advance so count_send_data and count_receive_data reach 4095 and step past.
  c_COV_16_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && rx_bits && core_count_receive_data == 4095);

  // Plan COV-17. Corner cases CC-9.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: TIMEOUT_TX is programmed to 4095 or a 14-bit value greater than 4095 while TX stays in IDLE and count_timeout increments to 4095 and steps once more.
  c_COV_17_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && core_count_timeout == 4095 && core_TIMEOUT_TX == 4095);

  // Plan COV-17. Corner cases CC-9.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: TIMEOUT_TX is programmed to 4095 or a 14-bit value greater than 4095 while TX stays in IDLE and count_timeout increments to 4095 and steps once more.
  c_COV_17_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && core_count_timeout == 4095 && core_TIMEOUT_TX > 4095);

  // Plan COV-18. Corner cases CC-10.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: Byte-group progression counters count_tx and count_rx each reach values 0, 1, 2, and 3 across the four byte phases and step after value 3 or upon NACK retry.
  c_COV_18_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_bits && core_count_tx == 0) ##[1:$] (tx_bits && core_count_tx == 1) ##[1:$] (tx_bits && core_count_tx == 2) ##[1:$] (tx_bits && core_count_tx == 3));

  // Plan COV-18. Corner cases CC-10.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: Byte-group progression counters count_tx and count_rx each reach values 0, 1, 2, and 3 across the four byte phases and step after value 3 or upon NACK retry.
  c_COV_18_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_bits && core_count_rx == 0) ##[1:$] (rx_bits && core_count_rx == 1) ##[1:$] (rx_bits && core_count_rx == 2) ##[1:$] (rx_bits && core_count_rx == 3));

  // Plan COV-19. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL.
  // Intent: TX and RX serial transfers are initiated with DATA_CONFIG_REG[13:2] set to 0, to 1, and to 4095 (12'hFFF).
  c_COV_19_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_start && divisor == 0);

  // Plan COV-19. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL.
  // Intent: TX and RX serial transfers are initiated with DATA_CONFIG_REG[13:2] set to 0, to 1, and to 4095 (12'hFFF).
  c_COV_19_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_start && divisor == 1);

  // Plan COV-19. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL.
  // Intent: TX and RX serial transfers are initiated with DATA_CONFIG_REG[13:2] set to 0, to 1, and to 4095 (12'hFFF).
  c_COV_19_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_start && divisor == 4095);

  // Plan COV-19. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL.
  // Intent: TX and RX serial transfers are initiated with DATA_CONFIG_REG[13:2] set to 0, to 1, and to 4095 (12'hFFF).
  c_COV_19_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(rx_active) && divisor == 0);

  // Plan COV-19. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL.
  // Intent: TX and RX serial transfers are initiated with DATA_CONFIG_REG[13:2] set to 0, to 1, and to 4095 (12'hFFF).
  c_COV_19_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(rx_active) && divisor == 1);

  // Plan COV-19. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL.
  // Intent: TX and RX serial transfers are initiated with DATA_CONFIG_REG[13:2] set to 0, to 1, and to 4095 (12'hFFF).
  c_COV_19_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(rx_active) && divisor == 4095);

  // Plan COV-20. Corner cases CC-12.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.f_empty.
  // Intent: TX mode is entered with non-empty DUT_FIFO_TX while TIMEOUT_TX is programmed to 0, 1, 4095, and 16383 (14'h3FFF).
  c_COV_20_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending && core_TIMEOUT_TX == 0);

  // Plan COV-20. Corner cases CC-12.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.f_empty.
  // Intent: TX mode is entered with non-empty DUT_FIFO_TX while TIMEOUT_TX is programmed to 0, 1, 4095, and 16383 (14'h3FFF).
  c_COV_20_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending && core_TIMEOUT_TX == 1);

  // Plan COV-20. Corner cases CC-12.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.f_empty.
  // Intent: TX mode is entered with non-empty DUT_FIFO_TX while TIMEOUT_TX is programmed to 0, 1, 4095, and 16383 (14'h3FFF).
  c_COV_20_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending && core_TIMEOUT_TX == 4095);

  // Plan COV-20. Corner cases CC-12.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.f_empty.
  // Intent: TX mode is entered with non-empty DUT_FIFO_TX while TIMEOUT_TX is programmed to 0, 1, 4095, and 16383 (14'h3FFF).
  c_COV_20_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending && core_TIMEOUT_TX == 16383);

  // Plan COV-21. Corner cases CC-13.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: Back-to-back APB transfers execute with no idle cycle between them across consecutive 0x0 writes, consecutive 0x4 reads, and mixed 0x8 -> 0xC -> 0x0 -> 0x4 sequences.
  c_COV_21_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && tx_addr) ##1 setup_phase ##1 (accepted && tx_addr));

  // Plan COV-21. Corner cases CC-13.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: Back-to-back APB transfers execute with no idle cycle between them across consecutive 0x0 writes, consecutive 0x4 reads, and mixed 0x8 -> 0xC -> 0x0 -> 0x4 sequences.
  c_COV_21_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && rx_addr) ##1 setup_phase ##1 (accepted && rx_addr));

  // Plan COV-21. Corner cases CC-13.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: Back-to-back APB transfers execute with no idle cycle between them across consecutive 0x0 writes, consecutive 0x4 reads, and mixed 0x8 -> 0xC -> 0x0 -> 0x4 sequences.
  c_COV_21_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write ##1 setup_phase ##1 timeout_write ##1 setup_phase ##1 (accepted && tx_addr) ##1 setup_phase ##1 (accepted && rx_addr));

  // Plan COV-22. Corner cases CC-14.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL.
  // Intent: Two or more 32-bit entries are queued in DUT_FIFO_TX in TX mode so after the first entry asserts fifo_tx_rd_en the controller proceeds directly to transmit the second entry.
  c_COV_22_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_pop_valid && tx_counter > 1) ##[1:$] tx_phases ##[0:$] tx_pop_valid);

  // Plan COV-23. Corner cases CC-15.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, SDA, SCL.
  // Intent: In RX mode, a second 32-bit I2C frame arrives immediately after the first frame completes STOP/IDLE with no idle gap.
  c_COV_23_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && core_state_rx == STOP) ##1 (!rx_active) ##1 (mode == 1 && rx_active) ##[1:$] rx_push_valid);

  // Plan COV-24. Corner cases CC-16.
  // Referenced plan signals: PADDR, PWRITE, PREADY, DUT_APB.WR_ENA, DUT_FIFO_TX.counter, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL.
  // Intent: An accepted APB write to 0x0000_0000 pushes a new word into DUT_FIFO_TX while DUT_I2C_INTERNAL_RX_TX.state_tx is actively serializing an earlier TX entry on SDA/SCL.
  c_COV_24_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_push_valid);

  // Plan COV-25. Corner cases CC-17.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: During active TX and RX transfers, the remote I2C device repeatedly drives NACK on SDA in response states and holds SCL LOW (clock stretching).
  c_COV_25_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && SDA) ##[1:$] (tx_ack && SDA && !SCL));

  // Plan COV-25. Corner cases CC-17.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: During active TX and RX transfers, the remote I2C device repeatedly drives NACK on SDA in response states and holds SCL LOW (clock stretching).
  c_COV_25_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_ack && SDA) ##[1:$] (rx_ack && SDA && !SCL));

  // Plan COV-26. Corner cases CC-18.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, DUT_APB.WR_ENA, DUT_APB.RD_ENA.
  // Intent: APB accesses occur to an unimplemented address outside {0x0, 0x4, 0x8, 0xC} and with unsupported PWRITE direction (read from 0x0/0x8/0xC, write to 0x4).
  c_COV_26_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !(PADDR inside {32'h0,32'h4,32'h8,32'hc}));

  // Plan COV-26. Corner cases CC-18.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, DUT_APB.WR_ENA, DUT_APB.RD_ENA.
  // Intent: APB accesses occur to an unimplemented address outside {0x0, 0x4, 0x8, 0xC} and with unsupported PWRITE direction (read from 0x0/0x8/0xC, write to 0x4).
  c_COV_26_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal && PADDR inside {32'h0,32'h4,32'h8,32'hc});

  // Plan COV-27. Corner cases CC-19.
  // Referenced plan signals: PADDR, PWRITE, PREADY, DUT_APB.RD_ENA, DUT_APB.WR_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: APB reads at 0x0000_0004 are interleaved with active RX serial reception, and APB writes at 0x0000_0000 are interleaved with active TX serial transmission.
  c_COV_27_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && accepted && tx_addr);

  // Plan COV-27. Corner cases CC-19.
  // Referenced plan signals: PADDR, PWRITE, PREADY, DUT_APB.RD_ENA, DUT_APB.WR_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: APB reads at 0x0000_0004 are interleaved with active RX serial reception, and APB writes at 0x0000_0000 are interleaved with active TX serial transmission.
  c_COV_27_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_bits && accepted && rx_addr);

  // Plan COV-28. Corner cases CC-20.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, PSLVERR.
  // Intent: An APB write to 0x0000_0008 changes DATA_CONFIG_REG[1:0] (TX to idle, TX to RX, RX to TX, and active TX/RX to error mode 2'b11) while a TX or RX transfer is in progress.
  c_COV_28_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && mode == 2 && cfg_write && PWDATA[1:0] == 0);

  // Plan COV-28. Corner cases CC-20.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, PSLVERR.
  // Intent: An APB write to 0x0000_0008 changes DATA_CONFIG_REG[1:0] (TX to idle, TX to RX, RX to TX, and active TX/RX to error mode 2'b11) while a TX or RX transfer is in progress.
  c_COV_28_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && mode == 2 && cfg_write && PWDATA[1:0] == 1);

  // Plan COV-28. Corner cases CC-20.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, PSLVERR.
  // Intent: An APB write to 0x0000_0008 changes DATA_CONFIG_REG[1:0] (TX to idle, TX to RX, RX to TX, and active TX/RX to error mode 2'b11) while a TX or RX transfer is in progress.
  c_COV_28_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_active && mode == 1 && cfg_write && PWDATA[1:0] == 2);

  // Plan COV-28. Corner cases CC-20.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, PSLVERR.
  // Intent: An APB write to 0x0000_0008 changes DATA_CONFIG_REG[1:0] (TX to idle, TX to RX, RX to TX, and active TX/RX to error mode 2'b11) while a TX or RX transfer is in progress.
  c_COV_28_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_active || rx_active) && cfg_write && PWDATA[1:0] == 3);

  // Plan COV-29. Corner cases CC-21.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_timeout.
  // Intent: An APB write to 0x0000_0008 modifies DATA_CONFIG_REG[13:2] or to 0x0000_000C modifies TIMEOUT_TX while a TX/RX serial transfer or TX IDLE timeout count is active.
  c_COV_29_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_active || rx_active) && cfg_write && divisor != PWDATA[13:2]);

  // Plan COV-29. Corner cases CC-21.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_timeout.
  // Intent: An APB write to 0x0000_0008 modifies DATA_CONFIG_REG[13:2] or to 0x0000_000C modifies TIMEOUT_TX while a TX/RX serial transfer or TX IDLE timeout count is active.
  c_COV_29_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && timeout_write && core_TIMEOUT_TX != PWDATA[13:0]);

  // Plan COV-30. Corner cases CC-22.
  // Referenced plan signals: PRESETn, RESET_N, DUT_FIFO_TX.counter, DUT_I2C_INTERNAL_RX_TX.state_tx, INT_TX, SDA, SCL.
  // Intent: PRESETn=0 is asserted mid-way through an active TX transfer with non-empty DUT_FIFO_TX, then deasserted, followed by reprogramming and executing a normal TX transfer.
  c_COV_30_1: cover property (@(posedge PCLK)
    (PRESETn && tx_active && tx_pending) ##1 !PRESETn ##[1:$] (PRESETn && cfg_write) ##[1:$] (PRESETn && timeout_write) ##[1:$] (PRESETn && tx_push_valid) ##[1:$] (PRESETn && tx_pop_valid));

  // Plan COV-31. Corner cases CC-23.
  // Referenced plan signals: PRESETn, RESET_N, PSELx, PENABLE, PREADY, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.state_rx, INT_RX.
  // Intent: PRESETn=0 is asserted mid-way through an active RX transfer and during an active APB access phase (PSELx=1, PENABLE=1), then deasserted, followed by normal APB and RX/TX operation.
  c_COV_31_1: cover property (@(posedge PCLK)
    (PRESETn && rx_active) ##1 !PRESETn ##[1:$] (PRESETn && accepted && legal));

  // Plan COV-31. Corner cases CC-23.
  // Referenced plan signals: PRESETn, RESET_N, PSELx, PENABLE, PREADY, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.state_rx, INT_RX.
  // Intent: PRESETn=0 is asserted mid-way through an active RX transfer and during an active APB access phase (PSELx=1, PENABLE=1), then deasserted, followed by normal APB and RX/TX operation.
  c_COV_31_2: cover property (@(posedge PCLK)
    (PRESETn && access_phase) ##1 !PRESETn ##[1:$] (PRESETn && accepted && legal));

  // Plan COV-32. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter.
  // Intent: wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX and in DUT_FIFO_RX at counter==0, counter in 1..14, and counter==15.
  c_COV_32_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_empty);

  // Plan COV-32. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter.
  // Intent: wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX and in DUT_FIFO_RX at counter==0, counter in 1..14, and counter==15.
  c_COV_32_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_full);

  // Plan COV-32. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter.
  // Intent: wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX and in DUT_FIFO_RX at counter==0, counter in 1..14, and counter==15.
  c_COV_32_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_empty && !tx_f_full);

  // Plan COV-32. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter.
  // Intent: wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX and in DUT_FIFO_RX at counter==0, counter in 1..14, and counter==15.
  c_COV_32_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty);

  // Plan COV-32. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter.
  // Intent: wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX and in DUT_FIFO_RX at counter==0, counter in 1..14, and counter==15.
  c_COV_32_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full);

  // Plan COV-32. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter.
  // Intent: wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX and in DUT_FIFO_RX at counter==0, counter in 1..14, and counter==15.
  c_COV_32_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && !rx_f_empty && !rx_f_full);

  // Plan COV-33. Corner cases CC-25.
  // Referenced plan signals: PCLK, PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, PSLVERR.
  // Intent: An accepted APB write to 0x0000_0008 changing mode completes on the exact same PCLK edge that TX asserts fifo_tx_rd_en or reaches its TIMEOUT_TX threshold.
  c_COV_33_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] != mode && tx_rd_en);

  // Plan COV-33. Corner cases CC-25.
  // Referenced plan signals: PCLK, PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, PSLVERR.
  // Intent: An accepted APB write to 0x0000_0008 changing mode completes on the exact same PCLK edge that TX asserts fifo_tx_rd_en or reaches its TIMEOUT_TX threshold.
  c_COV_33_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] != mode && rx_wr_en);

  // Plan COV-34. Corner cases CC-26.
  // Referenced plan signals: DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: DATA_CONFIG_REG[1:0] is programmed to 2'b11 (asserting ERROR and PSLVERR) and then reprogrammed to 2'b00, 2'b10, or 2'b01 to execute a normal TX or RX operation without reset.
  c_COV_34_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 3 && PSLVERR) ##[1:$] (cfg_write && PWDATA[1:0] != 3) ##1 !PSLVERR ##[1:$] (tx_active || rx_active));

  // Plan COV-35. Corner cases CC-27.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, NACK.
  // Intent: NACK is sampled in a TX byte response state so state_tx enters the NACK retry path, followed by ACK on retry to complete the transfer, assert fifo_tx_rd_en, and finish a subsequent normal TX transfer.
  c_COV_35_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && core_RESPONSE) ##[1:$] (core_state_tx == NACK) ##[1:$] (tx_ack && !core_RESPONSE) ##[1:$] tx_pop_valid);

  // Plan COV-36. Corner cases CC-28.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_rx, delay, NACK, STOP, IDLE.
  // Intent: NACK is sampled in an RX response state so state_rx branches through delay or NACK handling to STOP/IDLE, followed by a subsequent normal RX transfer.
  c_COV_36_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_ack && core_RESPONSE) ##[1:$] (core_state_rx inside {NACK,DELAY_BYTES}) ##[1:$] (core_state_rx inside {STOP,IDLE}) ##[1:$] rx_phases);

  // Plan COV-37. Corner cases CC-29.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: In TX mode IDLE, count_timeout approaches and reaches TIMEOUT_TX while DUT_FIFO_TX transitions from empty to non-empty before, at, and after the timeout threshold.
  c_COV_37_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && $rose(tx_pending) && timeout_count + 14'd1 == core_TIMEOUT_TX);

  // Plan COV-37. Corner cases CC-29.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: In TX mode IDLE, count_timeout approaches and reaches TIMEOUT_TX while DUT_FIFO_TX transitions from empty to non-empty before, at, and after the timeout threshold.
  c_COV_37_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && $rose(tx_pending) && timeout_count == core_TIMEOUT_TX);

  // Plan COV-38. Corner cases CC-30.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, PREADY, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: Accepted APB writes to 0x0000_0008 and 0x0000_000C execute with non-zero bits in PWDATA[31:14].
  c_COV_38_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && |PWDATA[31:14]);

  // Plan COV-38. Corner cases CC-30.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, PREADY, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: Accepted APB writes to 0x0000_0008 and 0x0000_000C execute with non-zero bits in PWDATA[31:14].
  c_COV_38_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write && |PWDATA[31:14]);

  // Activation for NL-8, a_NL_8_1.
  act_a_NL_8_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3);

  // Activation for NL-9, a_NL_9_1.
  act_a_NL_9_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Plan NL-10. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR.
  // Intent: [cover] in i2c, that while PRESETn is high and the APB bus is idle with PSELx low and PENABLE low, DUT_I2C_INTERNAL_RX_TX.ERROR and PSLVERR are both high in the same cycle happens. Signals: PRESETn, PSELx, PENABLE, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR. Source: spec 3.1, 4.5, 5.2, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_NL_10_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !PSELx && !PENABLE && core_ERROR && PSLVERR);

  // Plan NL-59. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, INT_RX.
  // Intent: [cover] in apb, that while PRESETn is high, RX_EMPTY and INT_RX transition together from 1 to 0 and later from 0 to 1, happens. Signals: PRESETn, RX_EMPTY, INT_RX. Source: spec 3.1, 4.5, 5.2, 6.1. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_NL_59_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ($fell(apb_RX_EMPTY) && !apb_INT_RX) ##[1:$] ($rose(apb_RX_EMPTY) && apb_INT_RX));

  // Activation for NL-63, a_NL_63_1.
  act_a_NL_63_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (INT_TX && !TX_RD_EN && accepted && tx_addr));

  // Activation for NL-64, a_NL_64_1.
  act_a_NL_64_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (INT_TX && !access_phase && tx_addr));

  // Plan NL-82. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_FIFO_RX.f_empty, PADDR, PSELx, PENABLE, PWRITE, PREADY, PRDATA.
  // Intent: [cover] in i2c, that while PRESETn is high and DUT_FIFO_RX.f_empty is low, two back-to-back accepted APB reads at PADDR equal to 0x0000_0004 with PSELx remaining high across consecutive transfers complete with PREADY high and return consecutive RX FIFO words on PRDATA happens. Signals: PRESETn, DUT_FIFO_RX.f_empty, PADDR, PSELx, PENABLE, PWRITE, PREADY, PRDATA. Source: spec 3.1, 5.2, AMBA APB. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_NL_82_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && rx_pop_valid && PRDATA == rx_data_out) ##1 setup_phase ##1 (accepted && rx_pop_valid && PRDATA == rx_data_out && rx_rd_ptr == $past(rx_rd_ptr,2) + 4'd1));

  // Activation for NL-105, a_NL_105_1.
  act_a_NL_105_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal);

  // Activation for NL-161, a_NL_161_1.
  act_a_NL_161_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active);

  // Activation for NL-170, a_NL_170_1.
  act_a_NL_170_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Activation for NL-172, a_NL_172_1.
  act_a_NL_172_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_RX_EMPTY && rx_wr_en && !rx_rd_en);

  // Activation for NL-173, a_NL_173_1.
  act_a_NL_173_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && accepted && rx_addr && !rx_wr_en);

  // Activation for NL-174, a_NL_174_1.
  act_a_NL_174_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_RX_EMPTY && rx_push_valid);

  // Plan NL-175. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_APB.RX_EMPTY, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, INT_RX, DUT_FIFO_RX.f_empty.
  // Intent: [cover] in i2c, that after reset deassertion while PRESETn remains HIGH, DUT_APB.RX_EMPTY, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, INT_RX, and DUT_FIFO_RX.f_empty are all HIGH together happens. Signals: PRESETn, DUT_APB.RX_EMPTY, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, INT_RX, DUT_FIFO_RX.f_empty. Source: spec 3, 4.5, 4.6, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  c_NL_175_1: cover property (@(posedge PCLK)
    $rose(PRESETn) && apb_RX_EMPTY && core_RX_EMPTY && INT_RX && rx_f_empty);

  // Plan NL-176. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, INT_RX, PSELx.
  // Intent: [cover] in apb, that while PRESETn is HIGH, RX_EMPTY is observed both HIGH and LOW with INT_RX matching RX_EMPTY in the same cycle while PSELx is LOW happens. Signals: PRESETn, RX_EMPTY, INT_RX, PSELx. Source: spec 3, 3.1, 4.5, 5.2, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_NL_176_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx && apb_RX_EMPTY && apb_INT_RX) ##[1:$] (!PSELx && !apb_RX_EMPTY && !apb_INT_RX));

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && core_RX_EMPTY && core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !core_RX_EMPTY && !core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_RX_EMPTY && core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !core_RX_EMPTY && !core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && core_RX_EMPTY && core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !core_RX_EMPTY && !core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_7: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && core_RX_EMPTY && core_fifo_rx_f_empty);

  // Plan NL-177. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [cover] in module_i2c, that while PRESETn is HIGH, RX_EMPTY and fifo_rx_f_empty are observed both HIGH and LOW across the configured modes of DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11) happens. Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  c_NL_177_8: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !core_RX_EMPTY && !core_fifo_rx_f_empty);

  // Activation for NL-204, a_NL_204_1.
  act_a_NL_204_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active);

  // Activation for NL-223, a_NL_223_1.
  act_a_NL_223_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL_ENABLE && core_count_send_data == divisor);

  // Plan NL-224. Corner cases none.
  // Referenced plan signals: PRESETn, PCLK, SDA, SCL, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: [cover] in i2c, that in RX mode (DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0]=2'b01) while PRESETn is HIGH (1), DUT_I2C_INTERNAL_RX_TX.state_rx progresses through CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* while sampling SDA and SCL with SCL_ENABLE reflecting RX mode drive-control selection happens. Signals: PRESETn, PCLK, SDA, SCL, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12, ENV-13. Check: none.
  c_NL_224_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && SCL_ENABLE && !rx_active) ##[1:$] rx_phases);

  // Plan NL-225. Corner cases none.
  // Referenced plan signals: PRESETn, PCLK, SCL_ENABLE, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: [cover] in i2c, that while DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b10, DUT_FIFO_TX.f_empty is LOW (0), and DUT_I2C_INTERNAL_RX_TX.state_tx is mid-transfer (in START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, NACK, or STOP) with SCL_ENABLE active, PRESETn is asserted LOW (0) across a rising PCLK edge and later deasserts HIGH (1) happens. Signals: PRESETn, PCLK, SCL_ENABLE, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx. Source: spec 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-14, ENV-16. Check: none.
  c_NL_225_1: cover property (@(posedge PCLK)
    (PRESETn && mode == 2 && tx_active && !tx_f_empty && SCL_ENABLE) ##1 !PRESETn ##1 (PRESETn && reset_ok && fifo_tx_reset_ok));

  // Activation for NL-270, a_NL_270_1.
  act_a_NL_270_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active);

  // Activation for NL-271, a_NL_271_1.
  act_a_NL_271_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && !$past(tx_ack));

  // Plan NL-272. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in.
  // Intent: [cover] in i2c, that while PRESETn is high (1) and DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b01, DUT_I2C_INTERNAL_RX_TX.state_rx samples SDA and SCL across CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, and response state to assemble DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in while SDA_ENABLE and SCL_ENABLE are observed happens. Signals: PCLK, PRESETn, SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in. Source: spec 4.4, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12, ENV-13. Check: none.
  // Interpretation: Observes changed assembly data and complete phase sequence. Exact sampling across all 32 bits is a separate contract.
  c_NL_272_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_bits && SCL && $changed(RX_DATA_IN)) ##[1:$] rx_phases);

  // Plan NL-273. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, SDA_ENABLE, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: [cover] in i2c, that while DUT_I2C_INTERNAL_RX_TX.state_tx is mid-way through START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, NACK, or STOP with DUT_FIFO_TX.f_empty low and SDA_ENABLE active, PRESETn is asserted low (0) and later returns high (1) on rising PCLK edges happens. Signals: PCLK, PRESETn, SDA_ENABLE, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.state_tx. Source: spec 4.6, 5.4, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  c_NL_273_1: cover property (@(posedge PCLK)
    (PRESETn && tx_active && !tx_f_empty && SDA_ENABLE) ##1 !PRESETn ##1 (PRESETn && reset_ok && fifo_tx_reset_ok));

  // Activation for NL-277, a_NL_277_1.
  act_a_NL_277_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_tx_f_empty);

  // Activation for NL-278, a_NL_278_1.
  act_a_NL_278_1: cover property (@(posedge PCLK)
    $rose(PRESETn) && !TX_WRITE_ENA);

  // Activation for NL-279, a_NL_279_1.
  act_a_NL_279_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_TX_EMPTY && accepted && tx_addr && !TX_RD_EN);

  // Activation for NL-280, a_NL_280_1.
  act_a_NL_280_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && TX_RD_EN && !TX_WRITE_ENA);

  // Activation for NL-281, a_NL_281_1.
  act_a_NL_281_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && core_TX_EMPTY && core_fifo_tx_f_empty);

  // Plan NL-283. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, TX_EMPTY, INT_TX.
  // Intent: [cover] in apb, that while PRESETn is high and PSELx is low, TX_EMPTY and INT_TX are observed both high and low happens. Signals: PRESETn, PSELx, TX_EMPTY, INT_TX. Source: spec 3.1, 4.5, 5.2, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_NL_283_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx && apb_TX_EMPTY && apb_INT_TX) ##[1:$] (!PSELx && !apb_TX_EMPTY && !apb_INT_TX));

  // Activation for NL-285, a_NL_285_1.
  act_a_NL_285_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr);

  // Activation for NL-287, a_NL_287_1.
  act_a_NL_287_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && tx_addr && !tx_f_full);

  // Activation for NL-288, a_NL_288_1.
  act_a_NL_288_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    setup_phase && tx_addr);

  // Activation for NL-289, a_NL_289_1.
  act_a_NL_289_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !(access_phase && tx_addr));

  // Activation for NL-290, a_NL_290_1.
  act_a_NL_290_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Plan NL-292. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WRITE_DATA_ON_TX, DUT_FIFO_TX.f_full.
  // Intent: [cover] in i2c, that two back-to-back accepted APB writes to 0x0000_0000 separated by a setup cycle with PSELx equal to 1 and PENABLE equal to 0 transfer two distinct 32-bit PWDATA values onto DUT_APB.WRITE_DATA_ON_TX while DUT_FIFO_TX.f_full is 0 happens. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WRITE_DATA_ON_TX, DUT_FIFO_TX.f_full. Source: spec 3.1, 4.1, 4.2, AMBA APB. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_NL_292_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && tx_addr && !tx_f_full && apb_WRITE_DATA_ON_TX == PWDATA) ##1 setup_phase ##1 (accepted && tx_addr && !tx_f_full && apb_WRITE_DATA_ON_TX == PWDATA && PWDATA != $past(PWDATA,2)));

  // Plan NL-293. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, WR_ENA, WRITE_DATA_ON_TX.
  // Intent: [cover] in apb, that an accepted APB write to 0x0000_0008 with WR_ENA low is followed by an accepted APB write to 0x0000_0000 with a different PWDATA value where WR_ENA is high and WRITE_DATA_ON_TX equals PWDATA happens. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, WR_ENA, WRITE_DATA_ON_TX. Source: spec 3.1, 4.1, 4.6, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_NL_293_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && !apb_WR_ENA) ##1 setup_phase ##1 (accepted && tx_addr && apb_WR_ENA && apb_WRITE_DATA_ON_TX == PWDATA && PWDATA != $past(PWDATA,2)));

  // Activation for NL-312, a_NL_312_1.
  act_a_NL_312_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Activation for NL-313, a_NL_313_1.
  act_a_NL_313_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active);

  // Plan NL-317. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, count_receive_data, state_rx, SCL, SDA.
  // Intent: [cover] in module_i2c, that with PRESETn high, DATA_CONFIG_REG[1:0] set to 2'b01 (RX mode), and a non-zero DATA_CONFIG_REG[13:2] divisor, count_receive_data matches DATA_CONFIG_REG[13:2] and state_rx advances through CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* phases happens. Signals: PCLK, PRESETn, DATA_CONFIG_REG, count_receive_data, state_rx, SCL, SDA. Source: spec 4.1, 4.4, 5.4. Env: ENV-1, ENV-2, ENV-6, ENV-8, ENV-10, ENV-12, ENV-13. Check: none.
  c_NL_317_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && divisor != 0 && core_count_receive_data == divisor) ##[1:$] rx_phases);

  // Activation for NL-323, a_NL_323_1.
  act_a_NL_323_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Activation for NL-324, a_NL_324_1.
  act_a_NL_324_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active);

  // Plan NL-326. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, state_rx, count_rx, count_receive_data, SDA, SCL, fifo_rx_data_in.
  // Intent: [cover] in module_i2c, that with PRESETn high and DATA_CONFIG_REG[1:0] equal to 2'b01, state_rx progresses through CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* phases with count_rx advancing across all four byte groups, count_receive_data gating SDA sampling against DATA_CONFIG_REG[13:2] and SCL, and a 32-bit word being assembled on fifo_rx_data_in happens. Signals: PRESETn, DATA_CONFIG_REG, state_rx, count_rx, count_receive_data, SDA, SCL, fifo_rx_data_in. Source: spec 4.2, 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12, ENV-13. Check: none.
  c_NL_326_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && core_count_rx == 0 && rx_bits) ##[1:$] (rx_bits && core_count_rx == 1) ##[1:$] (rx_bits && core_count_rx == 2) ##[1:$] (rx_bits && core_count_rx == 3));

  // Plan NL-327. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, state_rx, count_rx, RESPONSE, SDA, SCL.
  // Intent: [cover] in module_i2c, that while PRESETn is high and DATA_CONFIG_REG[1:0] is 2'b01, an RX byte response phase samples NACK on SDA into RESPONSE while count_rx is active and state_rx branches through delay or NACK handling before STOP or IDLE happens. Signals: PRESETn, DATA_CONFIG_REG, state_rx, count_rx, RESPONSE, SDA, SCL. Source: spec 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12, ENV-13. Check: none.
  c_NL_327_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_ack && SDA && core_RESPONSE) ##[1:$] (core_state_rx inside {NACK,DELAY_BYTES}) ##[1:$] (core_state_rx inside {STOP,IDLE}));

  // Plan NL-336. Corner cases none.
  // Referenced plan signals: DATA_CONFIG_REG, fifo_tx_f_empty, state_tx, count_send_data.
  // Intent: [cover] in module_i2c, that in TX mode (DATA_CONFIG_REG[1:0] is 2'b10) with fifo_tx_f_empty low, state_tx leaves IDLE and advances through START and a data byte phase while count_send_data progresses against a non-zero DATA_CONFIG_REG[13:2] divisor. Signals: DATA_CONFIG_REG, fifo_tx_f_empty, state_tx, count_send_data. Source: spec 4.1, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  c_NL_336_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_eligible ##[1:$] (mode == 2 && tx_start) ##[1:$] (mode == 2 && tx_bits && divisor != 0 && $changed(core_count_send_data)));

  // Plan NL-337. Corner cases none.
  // Referenced plan signals: DATA_CONFIG_REG, SDA, RESPONSE, state_tx, count_send_data, count_tx.
  // Intent: [cover] in module_i2c, that in TX mode (DATA_CONFIG_REG[1:0] is 2'b10), SDA is sampled high into RESPONSE during a TX byte response state and state_tx enters NACK while count_send_data and count_tx govern retry progression. Signals: DATA_CONFIG_REG, SDA, RESPONSE, state_tx, count_send_data, count_tx. Source: spec 4.3, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  c_NL_337_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && SDA && core_RESPONSE) ##[1:$] (core_state_tx == NACK));

  // Activation for NL-338, a_NL_338_1.
  act_a_NL_338_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Activation for NL-339, a_NL_339_1.
  act_a_NL_339_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active);

  // Activation for NL-348, a_NL_348_1.
  act_a_NL_348_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Plan NL-354. Corner cases none.
  // Referenced plan signals: DATA_CONFIG_REG, fifo_tx_f_empty, count_timeout, TIMEOUT_TX, state_tx.
  // Intent: [cover] in module_i2c, that DATA_CONFIG_REG[1:0] is 2'b10, fifo_tx_f_empty is low, count_timeout is updated while state_tx is in IDLE, and state_tx transitions from IDLE to START after count_timeout compared against TIMEOUT_TX allows start progression happens. Signals: DATA_CONFIG_REG, fifo_tx_f_empty, count_timeout, TIMEOUT_TX, state_tx. Source: spec 4.3, 4.5, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-10, ENV-11, ENV-13. Check: none.
  c_NL_354_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_eligible && $changed(core_count_timeout)) ##[1:$] (mode == 2 && tx_start));

  // Activation for NL-364, a_NL_364_1.
  act_a_NL_364_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Plan NL-365. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, TIMEOUT_TX, fifo_tx_f_empty, count_timeout, state_tx, count_tx, RESPONSE, fifo_tx_rd_en, SDA, SCL.
  // Intent: [cover] in module_i2c, that with PRESETn HIGH and DATA_CONFIG_REG[1:0] equal to 2'b10, fifo_tx_f_empty is LOW and count_timeout against TIMEOUT_TX allows transfer start so state_tx leaves IDLE and count_tx progresses through all four TX byte phases with ACK sampled on SDA to STOP and fifo_tx_rd_en assertion happens. Signals: PRESETn, DATA_CONFIG_REG, TIMEOUT_TX, fifo_tx_f_empty, count_timeout, state_tx, count_tx, RESPONSE, fifo_tx_rd_en, SDA, SCL. Source: spec 4.3, 4.5, 5.4. Env: ENV-1, ENV-2, ENV-6, ENV-7, ENV-11, ENV-13. Check: none.
  c_NL_365_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_eligible ##[1:$] tx_phases);

  // Activation for NL-462, a_NL_462_1.
  act_a_NL_462_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active);

  // Plan NL-463. Corner cases none.
  // Referenced plan signals: PRESETn, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in.
  // Intent: [cover] in i2c, that in RX mode (DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b01), a NACK is captured in DUT_I2C_INTERNAL_RX_TX.RESPONSE during a response state causing DUT_I2C_INTERNAL_RX_TX.state_rx to branch through delay or NACK handling to STOP and IDLE, followed by a subsequent normal RX transfer assembling a 32-bit word on DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in happens. Signals: PRESETn, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in. Source: spec 4.4, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  c_NL_463_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_ack && SDA && core_RESPONSE) ##[1:$] (core_state_rx inside {NACK,DELAY_BYTES}) ##[1:$] (core_state_rx == STOP) ##[1:$] !rx_active);

  // Activation for NL-475, a_NL_475_1.
  act_a_NL_475_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Activation for NL-475, a_NL_475_2.
  act_a_NL_475_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active);

  // Activation for NL-486, a_NL_486_1.
  act_a_NL_486_1: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Activation for NL-487, a_NL_487_1.
  act_a_NL_487_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && mode inside {2'd1,2'd3});

  // Activation for NL-505, a_NL_505_1.
  act_a_NL_505_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase);

  // Activation for NL-566, a_NL_566_1.
  act_a_NL_566_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && mode inside {2'd1,2'd3});

  // Activation for NL-595, a_NL_595_1.
  act_a_NL_595_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase);

  // Plan NL-397. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, f_full, f_empty, counter.
  // Intent: [cover] in fifo, that while reset is 0, a write-only operation (wr_en high, rd_en low, f_full low) increments counter, an idle cycle (wr_en low, rd_en low) holds counter, and a read-only operation (wr_en low, rd_en high, f_empty low) decrements counter happens. Signals: reset, wr_en, rd_en, f_full, f_empty, counter. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2. Check: none.
  c_NL_397_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push_valid && !tx_rd_en) ##1 (tx_counter == $past(tx_counter) + 4'd1 && !tx_wr_en && !tx_rd_en) ##1 (tx_counter == $past(tx_counter) && tx_pop_valid && !tx_wr_en) ##1 (tx_counter == $past(tx_counter) - 4'd1));

  // Plan NL-397. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, f_full, f_empty, counter.
  // Intent: [cover] in fifo, that while reset is 0, a write-only operation (wr_en high, rd_en low, f_full low) increments counter, an idle cycle (wr_en low, rd_en low) holds counter, and a read-only operation (wr_en low, rd_en high, f_empty low) decrements counter happens. Signals: reset, wr_en, rd_en, f_full, f_empty, counter. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2. Check: none.
  c_NL_397_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_push_valid && !rx_rd_en) ##1 (rx_counter == $past(rx_counter) + 4'd1 && !rx_wr_en && !rx_rd_en) ##1 (rx_counter == $past(rx_counter) && rx_pop_valid && !rx_wr_en) ##1 (rx_counter == $past(rx_counter) - 4'd1));

  // Plan NL-409. Corner cases none.
  // Referenced plan signals: reset, rd_en, f_empty, counter, data_out, mem, rd_ptr.
  // Intent: [cover] in fifo, that while reset is low, a read occurs (rd_en is high) while the FIFO is non-empty (f_empty is low and counter is non-zero) with data_out equal to mem at rd_ptr happens. Signals: reset, rd_en, f_empty, counter, data_out, mem, rd_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  c_NL_409_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_counter != 0 && tx_data_out == tx_mem[{tx_rd_ptr,5'b0} +: 32]);

  // Plan NL-409. Corner cases none.
  // Referenced plan signals: reset, rd_en, f_empty, counter, data_out, mem, rd_ptr.
  // Intent: [cover] in fifo, that while reset is low, a read occurs (rd_en is high) while the FIFO is non-empty (f_empty is low and counter is non-zero) with data_out equal to mem at rd_ptr happens. Signals: reset, rd_en, f_empty, counter, data_out, mem, rd_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  c_NL_409_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && rx_counter != 0 && rx_data_out == rx_mem[{rx_rd_ptr,5'b0} +: 32]);

  // Activation for NL-415, a_NL_415_1.
  act_a_NL_415_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en);

  // Activation for NL-415, a_NL_415_2.
  act_a_NL_415_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_push_valid && !tx_rd_en);

  // Activation for NL-415, a_NL_415_3.
  act_a_NL_415_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && tx_pop_valid && !tx_wr_en);

  // Activation for NL-415, a_NL_415_4.
  act_a_NL_415_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en);

  // Activation for NL-415, a_NL_415_5.
  act_a_NL_415_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_push_valid && !rx_rd_en);

  // Activation for NL-415, a_NL_415_6.
  act_a_NL_415_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && rx_pop_valid && !rx_wr_en);

  // Plan NL-416. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [cover] in fifo, that while reset is 0, f_empty transitions from 1 to 0 on a write-only operation (wr_en is 1, rd_en is 0) and later transitions from 0 to 1 on a read-only operation (wr_en is 0, rd_en is 1) happens. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  c_NL_416_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_f_empty && tx_push_valid && !tx_rd_en) ##1 !tx_f_empty ##[1:$] (tx_counter == 1 && tx_pop_valid && !tx_wr_en) ##1 tx_f_empty);

  // Plan NL-416. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [cover] in fifo, that while reset is 0, f_empty transitions from 1 to 0 on a write-only operation (wr_en is 1, rd_en is 0) and later transitions from 0 to 1 on a read-only operation (wr_en is 0, rd_en is 1) happens. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  c_NL_416_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_f_empty && rx_push_valid && !rx_rd_en) ##1 !rx_f_empty ##[1:$] (rx_counter == 1 && rx_pop_valid && !rx_wr_en) ##1 rx_f_empty);

  // Plan NL-509. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, f_empty, rd_ptr.
  // Intent: [cover] in fifo, that while reset is low, a read-only operation (wr_en low and rd_en high) occurs while f_empty is low and rd_ptr advances on the next clock edge happens. Signals: reset, wr_en, rd_en, f_empty, rd_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2. Check: none.
  c_NL_509_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_pop_valid && !tx_wr_en) ##1 (tx_rd_ptr == $past(tx_rd_ptr) + 4'd1));

  // Plan NL-509. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, f_empty, rd_ptr.
  // Intent: [cover] in fifo, that while reset is low, a read-only operation (wr_en low and rd_en high) occurs while f_empty is low and rd_ptr advances on the next clock edge happens. Signals: reset, wr_en, rd_en, f_empty, rd_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2. Check: none.
  c_NL_509_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_pop_valid && !rx_wr_en) ##1 (rx_rd_ptr == $past(rx_rd_ptr) + 4'd1));

  // Plan NL-596. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, f_full, wr_ptr.
  // Intent: [cover] in fifo, that while reset is low (0), a write-only operation (wr_en high (1), rd_en low (0), f_full low (0)) occurs and wr_ptr increments by 1 on the next clock edge happens. Signals: reset, wr_en, rd_en, f_full, wr_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  c_NL_596_1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push_valid && !tx_rd_en) ##1 (tx_wr_ptr == $past(tx_wr_ptr) + 4'd1));

  // Plan NL-596. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, f_full, wr_ptr.
  // Intent: [cover] in fifo, that while reset is low (0), a write-only operation (wr_en high (1), rd_en low (0), f_full low (0)) occurs and wr_ptr increments by 1 on the next clock edge happens. Signals: reset, wr_en, rd_en, f_full, wr_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  c_NL_596_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_push_valid && !rx_rd_en) ##1 (rx_wr_ptr == $past(rx_wr_ptr) + 4'd1));
