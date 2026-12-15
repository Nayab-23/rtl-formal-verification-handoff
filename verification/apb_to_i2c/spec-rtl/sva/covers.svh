  // Antecedent activation for V-MM-1.
  act_a_V_MM_1_P151: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ready_to_transmit && !rx_active);

  // Antecedent activation for V-MM-1.
  act_a_V_MM_1_P151_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !tx_active);

  // Antecedent activation for V-MM-2.
  act_a_V_MM_2_P36: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) && !rx_f_full);

  // Antecedent activation for V-MM-2.
  act_a_V_MM_2_P36_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid);

  // Antecedent activation for V-MM-3.
  act_a_V_MM_3_P600: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == DELAY_BYTES && core_count_rx == 1 && core_count_receive_data == divisor);

  // Antecedent activation for V-MM-4.
  act_a_V_MM_4_P152: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == ACK_D1 && core_count_receive_data != divisor);

  // Antecedent activation for V-MM-5.
  act_a_V_MM_5_P602: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == NACK && $rose(core_state_rx == NACK));

  // Antecedent activation for V-MM-6.
  act_a_V_MM_6_P199: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_ack && SCL && core_count_receive_data == divisor);

  // Antecedent activation for V-MM-7.
  act_a_V_MM_7_P417: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx inside {6'd2,6'd11,6'd20,6'd29});

  // Antecedent activation for V-MM-7.
  act_a_V_MM_7_P417_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd2);

  // Antecedent activation for V-MM-7.
  act_a_V_MM_7_P417_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd11);

  // Antecedent activation for V-MM-7.
  act_a_V_MM_7_P417_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd20);

  // Antecedent activation for V-MM-7.
  act_a_V_MM_7_P417_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd29);

  // Antecedent activation for V-MM-8.
  act_a_V_MM_8_P8: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor != 0 && $rose(core_state_tx == NACK));

  // Antecedent activation for V-MM-9.
  act_a_V_MM_9_P200: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == ACK_D1 && tx_response_complete && core_RESPONSE);

  // Antecedent activation for V-MM-9.
  act_a_V_MM_9_P200_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == ACK_D1 && tx_response_complete && core_RESPONSE && !TX_RD_EN);

  // Antecedent activation for V-MM-10.
  act_a_V_MM_10_P153: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && divisor >= 12'd2048 && {2'b0,core_count_send_data} < retry_ticks);

  // Antecedent activation for V-MM-11.
  act_a_V_MM_11_P9: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack);

  // Antecedent activation for V-MM-11.
  act_a_V_MM_11_P9_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_ack);

  // Antecedent activation for V-MM-12.
  act_a_V_MM_12_P710: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en);

  // Antecedent activation for V-MM-12.
  act_a_V_MM_12_P710_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en);

  // Antecedent activation for V-MM-13.
  act_a_V_MM_13_P279: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_empty);

  // Antecedent activation for V-MM-13.
  act_a_V_MM_13_P279_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_full);

  // Antecedent activation for V-MM-13.
  act_a_V_MM_13_P279_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty);

  // Antecedent activation for V-MM-13.
  act_a_V_MM_13_P279_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full);

  // Antecedent activation for V-MM-13.
  act_a_V_MM_13_P279_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_empty && !tx_f_full);

  // Antecedent activation for V-MM-13.
  act_a_V_MM_13_P279_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && !rx_f_empty && !rx_f_full);

  // Antecedent activation for V-MM-14.
  act_a_V_MM_14_P458: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG >= 14'd4096 && core_count_timeout == 12'hfff);

  // Antecedent activation for V-MM-15.
  act_a_V_MM_15_P22: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !rx_active);

  // Antecedent activation for V-MM-16.
  act_a_V_MM_16_P420: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && tx_pending && timeout_count >= TIMEOUT_CONFIG);

  // Antecedent activation for V-MM-17.
  act_a_V_MM_17_P24: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_active && (!bus_start || rx_f_full));

  // Antecedent activation for V-MM-17.
  act_a_V_MM_17_P24_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_active && !bus_start);

  // Antecedent activation for V-MM-18.
  act_a_V_MM_18_P218: cover property (@(posedge PCLK)
    !PRESETn);

  // Antecedent activation for V-MM-19.
  act_a_V_MM_19_P10: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor <= 3 && $rose(tx_start));

  // Antecedent activation for V-MM-19.
  act_a_V_MM_19_P10_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor <= 3 && $rose(tx_stop));

  // Antecedent activation for V-MM-19.
  act_a_V_MM_19_P10_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor <= 3 && $rose(rx_bits));

  // Antecedent activation for V-MM-20.
  act_a_V_MM_20_P11: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_ack && !tx_scl);

  // Antecedent activation for V-MM-20.
  act_a_V_MM_20_P11_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_ack && tx_scl);

  // Antecedent activation for V-MM-21.
  act_a_V_MM_21_P76: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !PWRITE && PADDR inside {32'h8,32'hc});

  // Antecedent activation for V-MM-21.
  act_a_V_MM_21_P76_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal && PREADY);

  // Antecedent activation for V-MM-22.
  act_a_V_MM_22_P220: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && SCL);

  // Antecedent activation for V-MM-22.
  act_a_V_MM_22_P220_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_bits && SCL && core_count_receive_data == divisor);

  // Antecedent activation for V-MM-23.
  act_a_V_MM_23_P263: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 15);

  // Antecedent activation for V-MM-23.
  act_a_V_MM_23_P263_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 15);

  // Antecedent activation for V-MM-24.
  act_a_V_MM_24_P77: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && ((tx_addr && tx_f_full) || (rx_addr && rx_f_empty)));

  // Antecedent activation for V-MM-25.
  act_a_V_MM_25_P97: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !(PADDR inside {32'h0,32'h4,32'h8,32'hc}));

  // Antecedent activation for V-MM-26.
  act_a_V_MM_26_P341: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits);

  // Antecedent activation for V-MM-26.
  act_a_V_MM_26_P341_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack);

  // Antecedent activation for V-MM-26.
  act_a_V_MM_26_P341_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits);

  // Antecedent activation for V-MM-27.
  act_a_V_MM_27_P324: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && timeout_count == TIMEOUT_CONFIG && TIMEOUT_CONFIG != 0);

  // Antecedent activation for V-MM-28.
  act_a_V_MM_28_P156: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active));

  // Antecedent activation for V-MM-29.
  act_a_V_MM_29_P12: cover property (@(posedge PCLK)
    !PRESETn);

  // Antecedent activation for V-MM-29.
  act_a_V_MM_29_P12_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3);

  // Antecedent activation for V-MM-30.
  act_a_V_MM_30_P13: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && tx_f_empty);

  // Antecedent activation for V-MM-30.
  act_a_V_MM_30_P13_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx > STOP);

  // Antecedent activation for V-MM-30.
  act_a_V_MM_30_P13_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx > STOP);

  // Antecedent activation for V-MM-31.
  act_a_V_MM_31_P119: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && core_RESPONSE) ##[1:$] (core_state_tx == NACK) ##[1:$] (tx_ack && core_RESPONSE));

  // Antecedent activation for V-RST-2.
  act_a_V_RST_2_P126: cover property (@(posedge PCLK)
    !PRESETn);

  // Antecedent activation for V-RST-3.
  act_a_V_RST_3_P33: cover property (@(posedge PCLK)
    !PRESETn);

  // Antecedent activation for V-RST-4.
  act_a_V_RST_4_P189: cover property (@(posedge PCLK)
    !PRESETn);

  // Antecedent activation for V-RST-5.
  act_a_V_RST_5_P127: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !saw_config);

  // Antecedent activation for V-APB-1.
  act_a_V_APB_1_P83: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal);

  // Antecedent activation for V-APB-2.
  act_a_V_APB_2_P84: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase);

  // Antecedent activation for V-APB-2.
  act_a_V_APB_2_P84_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase);

  // Antecedent activation for V-APB-3.
  act_a_V_APB_3_P475_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA);

  // Antecedent activation for V-APB-4.
  act_a_V_APB_4_P63_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RD_EN);

  // Antecedent activation for V-APB-5.
  act_a_V_APB_5_P85: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write);

  // Antecedent activation for V-APB-5.
  act_a_V_APB_5_P85_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !cfg_write);

  // Antecedent activation for V-APB-6.
  act_a_V_APB_6_P86: cover property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write);

  // Antecedent activation for V-APB-6.
  act_a_V_APB_6_P86_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !timeout_write);

  // Antecedent activation for V-APB-10.
  act_a_V_APB_10_P87: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write || timeout_write));

  // Antecedent activation for V-APB-10.
  act_a_V_APB_10_P87_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write);

  // Antecedent activation for V-APB-10.
  act_a_V_APB_10_P87_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write);

  // Antecedent activation for V-FIFO-3.
  act_a_V_FIFO_3_P209: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && !tx_rd_en);

  // Antecedent activation for V-FIFO-3.
  act_a_V_FIFO_3_P209_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && !tx_rd_en && tx_f_full);

  // Antecedent activation for V-FIFO-3.
  act_a_V_FIFO_3_P209_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && !rx_rd_en);

  // Antecedent activation for V-FIFO-3.
  act_a_V_FIFO_3_P209_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && !rx_rd_en && rx_f_full);

  // Antecedent activation for V-FIFO-4.
  act_a_V_FIFO_4_P242: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && !tx_wr_en);

  // Antecedent activation for V-FIFO-4.
  act_a_V_FIFO_4_P242_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_rd_en && !tx_wr_en && tx_f_empty);

  // Antecedent activation for V-FIFO-4.
  act_a_V_FIFO_4_P242_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && !rx_wr_en);

  // Antecedent activation for V-FIFO-4.
  act_a_V_FIFO_4_P242_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_rd_en && !rx_wr_en && rx_f_empty);

  // Antecedent activation for V-FIFO-5.
  act_a_V_FIFO_5_P229_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid);

  // Antecedent activation for V-FIFO-5.
  act_a_V_FIFO_5_P229_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid);

  // Antecedent activation for V-TX-1.
  act_a_V_TX_1_P132: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 2 && !tx_active);

  // Antecedent activation for V-TX-2.
  act_a_V_TX_2_P133: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ready_to_transmit);

  // Antecedent activation for V-TX-3.
  act_a_V_TX_3_P134: cover property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(tx_start));

  // Antecedent activation for V-TX-3.
  act_a_V_TX_3_P134_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && core_count_send_data != divisor);

  // Antecedent activation for V-TX-4.
  act_a_V_TX_4_P1: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_start));

  // Antecedent activation for V-TX-4.
  act_a_V_TX_4_P1_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_stop));

  // Antecedent activation for V-TX-5.
  act_a_V_TX_5_P2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL && $past(SCL));

  // Antecedent activation for V-TX-6.
  act_a_V_TX_6_P3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL);

  // Antecedent activation for V-TX-7.
  act_a_V_TX_7_P191: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && core_RESPONSE);

  // Antecedent activation for V-TX-7.
  act_a_V_TX_7_P191_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && !core_RESPONSE && core_state_tx != ACK_D1);

  // Antecedent activation for V-TX-7.
  act_a_V_TX_7_P191_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && !core_RESPONSE && core_state_tx == ACK_D1);

  // Antecedent activation for V-TX-8.
  act_a_V_TX_8_P192: cover property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RD_EN);

  // Antecedent activation for V-TX-8.
  act_a_V_TX_8_P192_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == ACK_D1 && tx_response_complete && !core_RESPONSE && tx_pending);

  // Antecedent activation for V-TX-9.
  act_a_V_TX_9_P135: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && tx_f_empty);

  // Antecedent activation for V-TX-10.
  act_a_V_TX_10_P450: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && timeout_count >= TIMEOUT_CONFIG);

  // Antecedent activation for V-RX-1.
  act_a_V_RX_1_P136: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active);

  // Antecedent activation for V-RX-2.
  act_a_V_RX_2_P137: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && bus_start && !rx_active && !rx_f_full);

  // Antecedent activation for V-RX-3.
  act_a_V_RX_3_P138: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && !SCL);

  // Antecedent activation for V-RX-3.
  act_a_V_RX_3_P138_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && SCL && core_count_receive_data == divisor);

  // Antecedent activation for V-RX-4.
  act_a_V_RX_4_P193: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && core_RESPONSE);

  // Antecedent activation for V-RX-4.
  act_a_V_RX_4_P193_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && !core_RESPONSE && core_state_rx != ACK_D1);

  // Antecedent activation for V-RX-4.
  act_a_V_RX_4_P193_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && !core_RESPONSE && core_state_rx == ACK_D1);

  // Antecedent activation for V-RX-5.
  act_a_V_RX_5_P66: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) && !rx_f_full);

  // Antecedent activation for V-E2E-1.
  act_a_V_E2E_1_P88_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid);

  // Antecedent activation for V-E2E-1.
  act_a_V_E2E_1_P88_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL);

  // Antecedent activation for V-E2E-4.
  act_a_V_E2E_4_P110: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode inside {2'd0,2'd3} && !tx_active && !rx_active);

  // Antecedent activation for V-E2E-4.
  act_a_V_E2E_4_P110_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3);

  // Antecedent activation for V-CC-1.
  act_a_V_CC_1_P90: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && access_phase && tx_addr && !tx_rd_en);

  // Antecedent activation for V-CC-1.
  act_a_V_CC_1_P90_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && !tx_rd_en);

  // Antecedent activation for V-CC-2.
  act_a_V_CC_2_P50: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 2 && tx_f_empty);

  // Antecedent activation for V-CC-3.
  act_a_V_CC_3_P51: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 14 && tx_push_valid && !tx_rd_en);

  // Antecedent activation for V-CC-3.
  act_a_V_CC_3_P51_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_pop_valid && !tx_wr_en);

  // Antecedent activation for V-CC-3.
  act_a_V_CC_3_P51_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && tx_pop_valid && !tx_wr_en);

  // Antecedent activation for V-CC-4.
  act_a_V_CC_4_P38: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && access_phase && rx_addr);

  // Antecedent activation for V-CC-4.
  act_a_V_CC_4_P38_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_rd_en && !rx_wr_en);

  // Antecedent activation for V-CC-5.
  act_a_V_CC_5_P259: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && mode == 1 && bus_start && !rx_rd_en);

  // Antecedent activation for V-CC-6.
  act_a_V_CC_6_P230: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && tx_wr_ptr == 15);

  // Antecedent activation for V-CC-6.
  act_a_V_CC_6_P230_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_rd_ptr == 15);

  // Antecedent activation for V-CC-6.
  act_a_V_CC_6_P230_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && rx_wr_ptr == 15);

  // Antecedent activation for V-CC-6.
  act_a_V_CC_6_P230_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && rx_rd_ptr == 15);

  // Antecedent activation for V-CC-7.
  act_a_V_CC_7_P312: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG >= 4096 && core_count_timeout == 4095);

  // Antecedent activation for V-CC-8.
  act_a_V_CC_8_P5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd1,12'd2,12'd3,12'd1366,12'd2048,12'd4095} && tx_bits && core_count_send_data == divisor);

  // Antecedent activation for V-CC-9.
  act_a_V_CC_9_P619: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && !core_RESPONSE);

  // Antecedent activation for V-CC-9.
  act_a_V_CC_9_P619_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && !core_RESPONSE);

  // Antecedent activation for V-CC-10.
  act_a_V_CC_10_P452: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && TIMEOUT_CONFIG inside {14'd0,14'd1,14'd4095,14'd16383});

  // Antecedent activation for V-CC-11.
  act_a_V_CC_11_P144: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd4095} && tx_bits && core_count_send_data == divisor);

  // Antecedent activation for V-CC-11.
  act_a_V_CC_11_P144_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd4095} && rx_bits && core_count_receive_data == divisor);

  // Antecedent activation for V-CC-12.
  act_a_V_CC_12_P72: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal);

  // Antecedent activation for V-CC-13.
  act_a_V_CC_13_P314: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_counter > 1);

  // Antecedent activation for V-CC-14.
  act_a_V_CC_14_P214: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && bus_stop && !rx_f_full) ##1 (mode == 1 && bus_start));

  // Antecedent activation for V-CC-15.
  act_a_V_CC_15_P93: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && access_phase && tx_addr && !tx_f_full);

  // Antecedent activation for V-CC-15.
  act_a_V_CC_15_P93_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_push_valid && !tx_rd_en);

  // Antecedent activation for V-CC-15.
  act_a_V_CC_15_P93_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && timeout_write);

  // Antecedent activation for V-CC-16.
  act_a_V_CC_16_P73: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal);

  // Antecedent activation for V-CC-16.
  act_a_V_CC_16_P73_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal);

  // Antecedent activation for V-CC-17.
  act_a_V_CC_17_P366: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && timeout_count >= TIMEOUT_CONFIG);

  // Antecedent activation for V-CC-18.
  act_a_V_CC_18_P75: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && tx_wr_en);

  // Antecedent activation for V-CC-18.
  act_a_V_CC_18_P75_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_active && rx_rd_en);

  // Antecedent activation for V-CC-19.
  act_a_V_CC_19_P146: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && SCL && (core_count_tx != 0 || core_RESPONSE != SDA));

  // Antecedent activation for V-CC-20.
  act_a_V_CC_20_P113: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && PWDATA[1:0] != mode);

  // Antecedent activation for V-CC-21.
  act_a_V_CC_21_P148: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && PWDATA[13:2] < divisor && (PWDATA[13:2] < core_count_send_data || PWDATA[13:2] < core_count_receive_data));

  // Antecedent activation for V-CC-21.
  act_a_V_CC_21_P148_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RD_EN);

  // Antecedent activation for V-CC-22.
  act_a_V_CC_22_P52: cover property (@(posedge PCLK)
    (PRESETn && tx_active && tx_pending) ##1 !PRESETn);

  // Antecedent activation for V-CC-23.
  act_a_V_CC_23_P39: cover property (@(posedge PCLK)
    (PRESETn && (rx_active || access_phase)) ##1 !PRESETn);

  // Antecedent activation for V-CC-23.
  act_a_V_CC_23_P39_2: cover property (@(posedge PCLK)
    (PRESETn && rx_active) ##1 !PRESETn);

  // Antecedent activation for V-CC-24.
  act_a_V_CC_24_P528: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en);

  // Antecedent activation for V-CC-25.
  act_a_V_CC_25_P244: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en);

  // Antecedent activation for V-CC-26.
  act_a_V_CC_26_P6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && tx_scl && !SDA) ##1 (tx_ack && !tx_scl && SDA));

  // Antecedent activation for V-CC-27.
  act_a_V_CC_27_P114: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3);

  // Antecedent activation for V-CC-27.
  act_a_V_CC_27_P114_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !rx_active && !tx_active);

  // Antecedent activation for V-CC-27.
  act_a_V_CC_27_P114_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && mode == 3 && PWDATA[1:0] != 3);

  // Antecedent activation for V-CC-28.
  act_a_V_CC_28_P196: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && core_RESPONSE);

  // Antecedent activation for V-CC-28.
  act_a_V_CC_28_P196_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_response_complete && core_RESPONSE) ##1 (core_state_tx == NACK));

  // Antecedent activation for V-CC-30.
  act_a_V_CC_30_P198: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && core_RESPONSE);

  // Antecedent activation for V-CC-32.
  act_a_V_CC_32_P319: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG inside {[14'd1:14'd4094]} && timeout_count == TIMEOUT_CONFIG);

  // COV-1 / P159 / no MM tag
  // Source §4.6, §7
  // Corner case IDs none
  // Signals PRESETn, RESET_N, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_FIFO_TX.counter, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, IDLE
  // Intent PRESETn asserts low (RESET_N=1) and deasserts high (RESET_N=0), resetting REGISTER_CONFIG, TIMEOUT_CONFIG, both FIFOs, and both I2C state machines to IDLE.
  c_COV_1_P159: cover property (@(posedge PCLK)
    (!PRESETn && RESET_N) ##1 (PRESETn && !RESET_N && reset_ok && fifo_tx_reset_ok && fifo_rx_reset_ok));

  // COV-2 / P99 / no MM tag
  // Source §3.1, §4.1, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, TX_WRITE_ENA, DUT_FIFO_TX.counter
  // Intent Complete an accepted APB write handshake at 0x0000_0000 (Setup phase then Access phase with PREADY=1 and TX_WRITE_ENA=1) pushing a non-zero 32-bit word into DUT_FIFO_TX.
  c_COV_2_P99: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (setup_phase && tx_addr) ##1 (accepted && tx_addr && TX_WRITE_ENA && tx_push_valid) ##1 !INT_TX);

  // COV-3 / P65 / no MM tag
  // Source §3.1, §4.1, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, PRDATA, DUT_FIFO_RX.counter
  // Intent Complete an accepted APB read handshake at 0x0000_0004 (Setup phase then Access phase with PREADY=1 and RX_RD_EN=1) reading a word onto PRDATA.
  c_COV_3_P65: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (setup_phase && rx_addr) ##1 (accepted && rx_addr && RX_RD_EN && rx_pop_valid && PRDATA == rx_data_out));

  // COV-4 / P101 / no MM tag
  // Source §3.1, §4.1
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, REGISTER_CONFIG, TIMEOUT_CONFIG
  // Intent Complete accepted APB writes to 0x0000_0008 and 0x0000_000C programming all four modes (2'b00, 2'b01, 2'b10, 2'b11) along with non-zero timing divisor and timeout threshold.
  c_COV_4_P101: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 0) ##[1:$] (cfg_write && PWDATA[1:0] == 1) ##[1:$] (cfg_write && PWDATA[1:0] == 2) ##[1:$] (cfg_write && PWDATA[1:0] == 3) ##[1:$] timeout_write);

  // COV-5 / P329 / no MM tag
  // Source §4.3
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, TX_RD_EN, SDA, SCL, IDLE, START, STOP
  // Intent Complete a full 4-byte TX serial frame reaching IDLE, START, CONTROLIN_1..8, RESPONSE_CIN, DELAY_BYTES, ADDRESS_1..8, RESPONSE_ADDRESS, DATA0_1..8, RESPONSE_DATA0_1, DATA1_1..8, RESPONSE_DATA1_1, STOP, and back to IDLE with TX_RD_EN asserting.
  c_COV_5_P329: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2) throughout ((!tx_active && tx_pending) ##[1:$] tx_phases ##[0:$] tx_pop_valid ##[1:$] !tx_active));

  // COV-6 / P222 / no MM tag
  // Source §4.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, RX_DATA_IN, SDA, SCL, IDLE, START, STOP
  // Intent Complete a full 4-byte RX serial frame reaching IDLE, START, CONTROLIN_1..8, RESPONSE_CIN, DELAY_BYTES, ADDRESS_1..8, RESPONSE_ADDRESS, DATA0_1..8, RESPONSE_DATA0_1, DATA1_1..8, RESPONSE_DATA1_1, STOP, and back to IDLE assembling a non-zero RX_DATA_IN.
  c_COV_6_P222: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1) throughout ((!rx_active && bus_start) ##[1:$] rx_phases ##[0:$] rx_push_valid ##[1:$] !rx_active));

  // COV-7 / P44 / no MM tag
  // Source §4.5
  // Corner case IDs none
  // Signals INT_TX, INT_RX, TX_F_EMPTY, RX_F_EMPTY
  // Intent Observe INT_TX deasserting from 1 to 0 when TX FIFO becomes non-empty and reasserting 0 to 1 when TX FIFO drains, and INT_RX transitioning 1 to 0 and 0 to 1 on RX FIFO push and pop.
  c_COV_7_P44: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ($fell(tx_f_empty) && !INT_TX) ##[1:$] ($rose(tx_f_empty) && INT_TX));

  // COV-7 / P44 / no MM tag
  // Source §4.5
  // Corner case IDs none
  // Signals INT_TX, INT_RX, TX_F_EMPTY, RX_F_EMPTY
  // Intent Observe INT_TX deasserting from 1 to 0 when TX FIFO becomes non-empty and reasserting 0 to 1 when TX FIFO drains, and INT_RX transitioning 1 to 0 and 0 to 1 on RX FIFO push and pop.
  c_COV_7_P44_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ($fell(rx_f_empty) && !INT_RX) ##[1:$] ($rose(rx_f_empty) && INT_RX));

  // COV-8 / P120 / no MM tag
  // Source §4.1, §4.5
  // Corner case IDs none
  // Signals REGISTER_CONFIG, error, PSLVERR
  // Intent Program error mode REGISTER_CONFIG[1:0]==2'b11 so error and PSLVERR assert high, then change mode so error and PSLVERR deassert low.
  c_COV_8_P120: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 3 && PSLVERR) ##[1:$] (mode != 3 && !PSLVERR));

  // COV-9 / P345 / no MM tag
  // Source §3, §5.4; MM-26
  // Corner case IDs none
  // Signals SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Observe SDA_ENABLE and SCL_ENABLE taking both 0 and 1 values across TX and RX data and response phases.
  c_COV_9_P345: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (SDA_ENABLE && !SCL_ENABLE && (tx_bits || rx_bits)) ##[1:$] (!SDA_ENABLE && SCL_ENABLE && (tx_ack || rx_ack)));

  // COV-10 / P102 / no MM tag
  // Source §3.1, §5.3, §8; CC-1, MM-23, MM-24
  // Corner case IDs CC-1
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, TX_WRITE_ENA, TX_F_FULL, DUT_FIFO_TX.counter
  // Intent Fill DUT_FIFO_TX to 15 entries (counter==4'd15, TX_F_FULL==1) via APB writes at 0x0 and issue one additional APB write to 0x0 while full.
  c_COV_10_P102: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && access_phase && tx_addr && !tx_rd_en);

  // COV-11 / P54 / no MM tag
  // Source §4.3, §4.5, §5.3; CC-2, MM-30
  // Corner case IDs CC-2
  // Signals DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent Enable TX mode while DUT_FIFO_TX is empty (counter==4'd0, TX_F_EMPTY==1, INT_TX==1).
  c_COV_11_P54: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 2 && tx_f_empty ##1 (mode == 2 && tx_f_empty));

  // COV-12 / P55 / no MM tag
  // Source §4.3, §5.3; CC-3
  // Corner case IDs CC-3
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, TX_F_FULL, TX_F_EMPTY, INT_TX
  // Intent Fill DUT_FIFO_TX completely to 15 entries (TX_F_FULL==1) and then drain all 15 entries via TX transfers until TX_F_EMPTY==1 and INT_TX==1.
  c_COV_12_P55: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty ##[1:$] tx_f_full ##[1:$] (tx_f_empty && INT_TX));

  // COV-13 / P45 / no MM tag
  // Source §3.1, §5.3; CC-4, MM-24
  // Corner case IDs CC-4
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PRDATA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.counter, INT_RX
  // Intent Issue an APB read at 0x0000_0004 while DUT_FIFO_RX is empty (counter==4'd0, RX_F_EMPTY==1, INT_RX==1).
  c_COV_13_P45: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && access_phase && rx_addr);

  // COV-14 / P264 / no MM tag
  // Source §4.4, §5.3, §8; CC-5
  // Corner case IDs CC-5
  // Signals DUT_FIFO_RX.counter, RX_F_FULL, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Reach RX mode reception attempt when DUT_FIFO_RX is full (counter==4'd15, RX_F_FULL==1).
  c_COV_14_P264: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_f_full && bus_start);

  // COV-15 / P758 / no MM tag
  // Source §5.3; CC-6
  // Corner case IDs CC-6
  // Signals DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr
  // Intent Execute more than 16 writes and reads on DUT_FIFO_TX (and DUT_FIFO_RX) so 4-bit wr_ptr and rd_ptr wrap from 4'd15 to 4'd0.
  c_COV_15_P758: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push_valid && tx_wr_ptr == 15) ##1 (tx_wr_ptr == 0) ##[1:$] (tx_pop_valid && tx_rd_ptr == 15) ##1 (tx_rd_ptr == 0));

  // COV-15 / P758 / no MM tag
  // Source §5.3; CC-6
  // Corner case IDs CC-6
  // Signals DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr
  // Intent Execute more than 16 writes and reads on DUT_FIFO_TX (and DUT_FIFO_RX) so 4-bit wr_ptr and rd_ptr wrap from 4'd15 to 4'd0.
  c_COV_15_P758_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_push_valid && rx_wr_ptr == 15) ##1 (rx_wr_ptr == 0) ##[1:$] (rx_pop_valid && rx_rd_ptr == 15) ##1 (rx_rd_ptr == 0));

  // COV-16 / P331 / no MM tag
  // Source §4.1, §4.5, §6.3; CC-7, MM-14
  // Corner case IDs CC-7
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL, IDLE
  // Intent Program TIMEOUT_CONFIG >= 14'd4095 while state_tx==IDLE with SDA==0 and SCL==0 and reach count_timeout == 12'd4095.
  c_COV_16_P331: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG >= 4095 && core_count_timeout == 4095);

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 0 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 1 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 2 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 3 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 1366 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 2048 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-17 / P163 / no MM tag
  // Source §4.1, §5.4; CC-8, MM-10, MM-19
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[13:2] to small values (0, 1, 2, 3) and large values (>=1366, >=2048, 4095) and exercise TX and RX phase timing.
  c_COV_17_P163_7: cover property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && (tx_bits || rx_bits || core_state_tx == NACK));

  // COV-18 / P627 / no MM tag
  // Source §4.3, §4.4, §5.4; CC-9
  // Corner case IDs CC-9
  // Signals DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Advance count_tx and count_rx through 2'd0, 2'd1, 2'd2, 2'd3 and wrap back to 2'd0 across all four bytes of a 32-bit word.
  c_COV_18_P627: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_bits && core_count_tx == 0) ##[1:$] (tx_bits && core_count_tx == 1) ##[1:$] (tx_bits && core_count_tx == 2) ##[1:$] (tx_bits && core_count_tx == 3) ##[1:$] (!tx_active && core_count_tx == 0));

  // COV-18 / P627 / no MM tag
  // Source §4.3, §4.4, §5.4; CC-9
  // Corner case IDs CC-9
  // Signals DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Advance count_tx and count_rx through 2'd0, 2'd1, 2'd2, 2'd3 and wrap back to 2'd0 across all four bytes of a 32-bit word.
  c_COV_18_P627_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_bits && core_count_rx == 0) ##[1:$] (rx_bits && core_count_rx == 1) ##[1:$] (rx_bits && core_count_rx == 2) ##[1:$] (rx_bits && core_count_rx == 3) ##[1:$] (!rx_active && core_count_rx == 0));

  // COV-19 / P468 / no MM tag
  // Source §4.1, §4.5; CC-10
  // Corner case IDs CC-10
  // Signals TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_F_EMPTY
  // Intent Program TIMEOUT_CONFIG to 14'd0, 14'd1, 14'd4095, and 14'd16383 and attempt TX start with non-empty TX FIFO.
  c_COV_19_P468: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && TIMEOUT_CONFIG == 0);

  // COV-19 / P468 / no MM tag
  // Source §4.1, §4.5; CC-10
  // Corner case IDs CC-10
  // Signals TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_F_EMPTY
  // Intent Program TIMEOUT_CONFIG to 14'd0, 14'd1, 14'd4095, and 14'd16383 and attempt TX start with non-empty TX FIFO.
  c_COV_19_P468_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && TIMEOUT_CONFIG == 1);

  // COV-19 / P468 / no MM tag
  // Source §4.1, §4.5; CC-10
  // Corner case IDs CC-10
  // Signals TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_F_EMPTY
  // Intent Program TIMEOUT_CONFIG to 14'd0, 14'd1, 14'd4095, and 14'd16383 and attempt TX start with non-empty TX FIFO.
  c_COV_19_P468_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && TIMEOUT_CONFIG == 4095);

  // COV-19 / P468 / no MM tag
  // Source §4.1, §4.5; CC-10
  // Corner case IDs CC-10
  // Signals TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_F_EMPTY
  // Intent Program TIMEOUT_CONFIG to 14'd0, 14'd1, 14'd4095, and 14'd16383 and attempt TX start with non-empty TX FIFO.
  c_COV_19_P468_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && TIMEOUT_CONFIG == 16383);

  // COV-20 / P164 / no MM tag
  // Source §4.1, §5.4; CC-11
  // Corner case IDs CC-11
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL
  // Intent Program timing divisor REGISTER_CONFIG[13:2] to minimum (12'd0) and maximum (12'd4095) in both TX and RX modes.
  c_COV_20_P164: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && divisor == 0 && tx_active);

  // COV-20 / P164 / no MM tag
  // Source §4.1, §5.4; CC-11
  // Corner case IDs CC-11
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL
  // Intent Program timing divisor REGISTER_CONFIG[13:2] to minimum (12'd0) and maximum (12'd4095) in both TX and RX modes.
  c_COV_20_P164_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && divisor == 4095 && tx_active);

  // COV-20 / P164 / no MM tag
  // Source §4.1, §5.4; CC-11
  // Corner case IDs CC-11
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL
  // Intent Program timing divisor REGISTER_CONFIG[13:2] to minimum (12'd0) and maximum (12'd4095) in both TX and RX modes.
  c_COV_20_P164_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && divisor == 0 && rx_active);

  // COV-20 / P164 / no MM tag
  // Source §4.1, §5.4; CC-11
  // Corner case IDs CC-11
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL
  // Intent Program timing divisor REGISTER_CONFIG[13:2] to minimum (12'd0) and maximum (12'd4095) in both TX and RX modes.
  c_COV_20_P164_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && divisor == 4095 && rx_active);

  // COV-21 / P104 / no MM tag
  // Source §3.1, §4.1, §5.2; CC-12
  // Corner case IDs CC-12
  // Signals PSELx, PENABLE, PWRITE, PADDR, PREADY, TX_WRITE_ENA, RX_RD_EN, REGISTER_CONFIG, TIMEOUT_CONFIG
  // Intent 'Execute back-to-back APB transfers with no idle cycles between them: write 0x8, write 0xC, consecutive writes to 0x0, and read 0x4.'
  c_COV_21_P104: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write ##1 setup_phase ##1 timeout_write ##1 setup_phase ##1 (accepted && tx_addr) ##1 setup_phase ##1 (accepted && tx_addr) ##1 setup_phase ##1 (accepted && rx_addr));

  // COV-22 / P495 / no MM tag
  // Source §4.3; CC-13
  // Corner case IDs CC-13
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, TX_RD_EN, TX_DATA_OUT, DUT_FIFO_TX.rd_ptr, STOP, IDLE, START
  // Intent Transmit two consecutive 32-bit words back-to-back from DUT_FIFO_TX with immediate STOP->IDLE->START progression.
  c_COV_22_P495: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2) throughout (tx_phases ##[0:$] tx_pop_valid ##[1:$] !tx_active ##1 tx_phases ##[0:$] tx_pop_valid));

  // COV-23 / P223 / no MM tag
  // Source §4.2, §4.4; CC-14
  // Corner case IDs CC-14
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_rx, RX_DATA_IN, RX_WRITE_ENA, SDA, SCL
  // Intent Receive two consecutive 32-bit I2C frames back-to-back in RX mode with minimal idle interval between frames.
  c_COV_23_P223: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1) throughout (rx_phases ##[0:$] rx_push_valid ##[1:$] !rx_active ##1 (bus_start && !rx_active) ##[1:$] rx_phases ##[0:$] rx_push_valid));

  // COV-24 / P105 / no MM tag
  // Source §4.2, §5.3; CC-15
  // Corner case IDs CC-15
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, TX_WRITE_ENA, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE
  // Intent Execute APB writes to 0x0000_0000 and 0x0000_000C while state_tx != IDLE.
  c_COV_24_P105: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && accepted && tx_addr);

  // COV-24 / P105 / no MM tag
  // Source §4.2, §5.3; CC-15
  // Corner case IDs CC-15
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, TX_WRITE_ENA, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE
  // Intent Execute APB writes to 0x0000_0000 and 0x0000_000C while state_tx != IDLE.
  c_COV_24_P105_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && timeout_write);

  // COV-25 / P74 / no MM tag
  // Source §3.1, §4.1, §8; CC-16, MM-21, MM-25
  // Corner case IDs CC-16
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PSLVERR, PRDATA
  // Intent Issue APB transfers to an unimplemented address (outside 0x0, 0x4, 0x8, 0xC) and with unsupported directions (read 0x0, write 0x4, read 0x8, read 0xC).
  c_COV_25_P74: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !(PADDR inside {32'h0,32'h4,32'h8,32'hc}));

  // COV-25 / P74 / no MM tag
  // Source §3.1, §4.1, §8; CC-16, MM-21, MM-25
  // Corner case IDs CC-16
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PSLVERR, PRDATA
  // Intent Issue APB transfers to an unimplemented address (outside 0x0, 0x4, 0x8, 0xC) and with unsupported directions (read 0x0, write 0x4, read 0x8, read 0xC).
  c_COV_25_P74_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal && PADDR inside {32'h0,32'h4,32'h8,32'hc});

  // COV-26 / P426 / no MM tag
  // Source §4.3, §4.5; CC-17, MM-16
  // Corner case IDs CC-17
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, IDLE
  // Intent Reach TX IDLE with TX mode enabled and TX_F_EMPTY==0 while count_timeout >= TIMEOUT_CONFIG blocks start.
  c_COV_26_P426: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && timeout_count >= TIMEOUT_CONFIG);

  // COV-27 / P285 / no MM tag
  // Source §4.2, §5.1, §5.3; CC-18
  // Corner case IDs CC-18
  // Signals PADDR, PWRITE, PSELx, PENABLE, TX_WRITE_ENA, RX_RD_EN, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Interleave APB writes to 0x0 and APB reads from 0x4 concurrently with active TX and RX serial frames.
  c_COV_27_P285_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_active && accepted && rx_addr);

  // COV-28 / P166 / no MM tag
  // Source §4.4, §5.4; CC-19, MM-6
  // Corner case IDs CC-19
  // Signals DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, REGISTER_CONFIG
  // Intent Run a TX operation that leaves RESPONSE==1 or count_tx!=0, then switch REGISTER_CONFIG[1:0] to RX mode and receive a frame.
  c_COV_28_P166: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_active && (core_RESPONSE || core_count_tx != 0)) ##[1:$] (mode == 1 && bus_start) ##[1:$] rx_phases);

  // COV-29 / P167 / no MM tag
  // Source §4.1, §4.3, §4.4, §4.5; CC-20, MM-28
  // Corner case IDs CC-20
  // Signals PADDR, PWRITE, PSELx, PENABLE, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL, IDLE
  // Intent Write APB 0x0000_0008 to change REGISTER_CONFIG[1:0] (mode) while state_tx != IDLE or state_rx != IDLE.
  c_COV_29_P167: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && PWDATA[1:0] != mode);

  // COV-30 / P168 / no MM tag
  // Source §4.1, §4.3, §5.4; CC-21, MM-28
  // Corner case IDs CC-21
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RESPONSE_DATA1_1
  // Intent Write APB 0x0000_0008 to lower REGISTER_CONFIG[13:2] below the current count_send_data (including during RESPONSE_DATA1_1) or count_receive_data.
  c_COV_30_P168: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && core_state_tx == ACK_D1 && PWDATA[13:2] < core_count_send_data);

  // COV-30 / P168 / no MM tag
  // Source §4.1, §4.3, §5.4; CC-21, MM-28
  // Corner case IDs CC-21
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RESPONSE_DATA1_1
  // Intent Write APB 0x0000_0008 to lower REGISTER_CONFIG[13:2] below the current count_send_data (including during RESPONSE_DATA1_1) or count_receive_data.
  c_COV_30_P168_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && rx_active && PWDATA[13:2] < core_count_receive_data);

  // COV-31 / P169 / no MM tag
  // Source §4.6, §7; CC-22
  // Corner case IDs CC-22
  // Signals PRESETn, RESET_N, DUT_FIFO_TX.counter, DUT_I2C_INTERNAL_RX_TX.state_tx, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_RD_EN
  // Intent Assert PRESETn=0 mid-TX transfer with non-empty DUT_FIFO_TX, then release reset, reprogram config/timeout, and start a fresh TX transfer.
  c_COV_31_P169: cover property (@(posedge PCLK)
    (PRESETn && tx_active && tx_pending) ##1 !PRESETn ##[1:$] (PRESETn && cfg_write) ##[1:$] timeout_write ##[1:$] (mode == 2 && tx_start));

  // COV-32 / P187 / no MM tag
  // Source §4.6, §7; CC-23, MM-18
  // Corner case IDs CC-23
  // Signals PRESETn, RESET_N, PSELx, PENABLE, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.state_rx, RX_DATA_IN
  // Intent Assert PRESETn=0 mid-RX transfer (with non-zero RX_DATA_IN) and during an active APB transfer, then release reset and start a new RX transfer.
  c_COV_32_P187: cover property (@(posedge PCLK)
    (PRESETn && rx_active && RX_DATA_IN != 0) ##1 !PRESETn ##[1:$] (PRESETn && mode == 1 && rx_active));

  // COV-32 / P187 / no MM tag
  // Source §4.6, §7; CC-23, MM-18
  // Corner case IDs CC-23
  // Signals PRESETn, RESET_N, PSELx, PENABLE, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.state_rx, RX_DATA_IN
  // Intent Assert PRESETn=0 mid-RX transfer (with non-zero RX_DATA_IN) and during an active APB transfer, then release reset and start a new RX transfer.
  c_COV_32_P187_2: cover property (@(posedge PCLK)
    (PRESETn && access_phase) ##1 !PRESETn ##[1:$] (PRESETn && accepted && legal));

  // COV-33 / P533 / no MM tag
  // Source §5.3; CC-24, MM-12, MM-13
  // Corner case IDs CC-24
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.w_counter, TX_F_FULL
  // Intent Simultaneous TX_WRITE_ENA==1 and TX_RD_EN==1 on the same posedge PCLK when DUT_FIFO_TX is partially full (0 < counter < 15) and when full (counter==4'd15).
  c_COV_33_P533: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_empty && !tx_f_full);

  // COV-33 / P533 / no MM tag
  // Source §5.3; CC-24, MM-12, MM-13
  // Corner case IDs CC-24
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.w_counter, TX_F_FULL
  // Intent Simultaneous TX_WRITE_ENA==1 and TX_RD_EN==1 on the same posedge PCLK when DUT_FIFO_TX is partially full (0 < counter < 15) and when full (counter==4'd15).
  c_COV_33_P533_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_full);

  // COV-34 / P248 / no MM tag
  // Source §5.3; CC-25, MM-12, MM-13
  // Corner case IDs CC-25
  // Signals RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.w_counter, RX_F_EMPTY, RX_F_FULL
  // Intent Simultaneous RX_WRITE_ENA==1 and RX_RD_EN==1 on the same posedge PCLK when DUT_FIFO_RX is empty (counter==4'd0), partially full, and full (counter==4'd15).
  c_COV_34_P248: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty);

  // COV-34 / P248 / no MM tag
  // Source §5.3; CC-25, MM-12, MM-13
  // Corner case IDs CC-25
  // Signals RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.w_counter, RX_F_EMPTY, RX_F_FULL
  // Intent Simultaneous RX_WRITE_ENA==1 and RX_RD_EN==1 on the same posedge PCLK when DUT_FIFO_RX is empty (counter==4'd0), partially full, and full (counter==4'd15).
  c_COV_34_P248_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && !rx_f_empty && !rx_f_full);

  // COV-34 / P248 / no MM tag
  // Source §5.3; CC-25, MM-12, MM-13
  // Corner case IDs CC-25
  // Signals RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.w_counter, RX_F_EMPTY, RX_F_FULL
  // Intent Simultaneous RX_WRITE_ENA==1 and RX_RD_EN==1 on the same posedge PCLK when DUT_FIFO_RX is empty (counter==4'd0), partially full, and full (counter==4'd15).
  c_COV_34_P248_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full);

  // COV-35 / P15 / no MM tag
  // Source §4.3, §5.4; CC-26, MM-20
  // Corner case IDs CC-26
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent During TX RESPONSE_*, SDA is 0 while BR_CLK_O (SCL) is HIGH and changes to 1 after BR_CLK_O falls LOW before phase exit.
  c_COV_35_P15: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && tx_scl && !SDA) ##1 (tx_ack && !tx_scl && SDA));

  // COV-36 / P122 / no MM tag
  // Source §4.1, §4.5, §8; CC-27, MM-15
  // Corner case IDs CC-27
  // Signals REGISTER_CONFIG, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data
  // Intent Enter error mode (REGISTER_CONFIG[1:0]==2'b11) asserting error and PSLVERR while RX/TX are in IDLE, then reprogram to 2'b00 and then 2'b10 or 2'b01 and complete a transfer.
  c_COV_36_P122: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 3 && PSLVERR && !tx_active && !rx_active) ##[1:$] (mode == 0 && !PSLVERR) ##[1:$] ((mode == 2 && tx_start) || (mode == 1 && core_state_rx == START)));

  // COV-37 / P206 / no MM tag
  // Source §4.3; CC-28, MM-7, MM-8, MM-9
  // Corner case IDs CC-28
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, TX_RD_EN, NACK, STOP
  // Intent Trigger TX NACK (RESPONSE==1) in each TX response state (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), traverse NACK retry, then receive ACK and complete STOP.
  c_COV_37_P206: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (core_state_tx == ACK_CTL && core_RESPONSE) ##[1:$] (core_state_tx == NACK));

  // COV-37 / P206 / no MM tag
  // Source §4.3; CC-28, MM-7, MM-8, MM-9
  // Corner case IDs CC-28
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, TX_RD_EN, NACK, STOP
  // Intent Trigger TX NACK (RESPONSE==1) in each TX response state (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), traverse NACK retry, then receive ACK and complete STOP.
  c_COV_37_P206_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (core_state_tx == ACK_ADDR && core_RESPONSE) ##[1:$] (core_state_tx == NACK));

  // COV-37 / P206 / no MM tag
  // Source §4.3; CC-28, MM-7, MM-8, MM-9
  // Corner case IDs CC-28
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, TX_RD_EN, NACK, STOP
  // Intent Trigger TX NACK (RESPONSE==1) in each TX response state (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), traverse NACK retry, then receive ACK and complete STOP.
  c_COV_37_P206_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (core_state_tx == ACK_D0 && core_RESPONSE) ##[1:$] (core_state_tx == NACK));

  // COV-37 / P206 / no MM tag
  // Source §4.3; CC-28, MM-7, MM-8, MM-9
  // Corner case IDs CC-28
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, TX_RD_EN, NACK, STOP
  // Intent Trigger TX NACK (RESPONSE==1) in each TX response state (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), traverse NACK retry, then receive ACK and complete STOP.
  c_COV_37_P206_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (core_state_tx == ACK_D1 && core_RESPONSE) ##[1:$] (core_state_tx == NACK));

  // COV-38 / P123 / no MM tag
  // Source §4.3, §4.5; CC-29, MM-31
  // Corner case IDs CC-29
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_RD_EN, error, PSLVERR, NACK
  // Intent Receive two or more consecutive NACKs on the same TX byte phase without an intervening ACK.
  c_COV_38_P123: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && core_RESPONSE) ##[1:$] (core_state_tx == NACK) ##[1:$] (tx_ack && core_RESPONSE));

  // COV-39 / P208 / no MM tag
  // Source §4.4; CC-30, MM-5
  // Corner case IDs CC-30
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, NACK, IDLE
  // Intent Evaluate NACK during an RX response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) and return to IDLE for a subsequent RX transfer.
  c_COV_39_P208: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_ack && core_RESPONSE) ##[1:$] (core_state_rx == NACK) ##[1:$] (core_state_rx inside {STOP,IDLE}));

  // COV-40 / P612 / no MM tag
  // Source §5.4; CC-31, MM-30
  // Corner case IDs CC-31
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data
  // Intent Reach default-arm recovery path from an unencoded state value (if reachable) or verify all 41 defined states in state_tx and state_rx.
  c_COV_40_P612: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx > STOP ##1 !tx_active);

  // COV-40 / P612 / no MM tag
  // Source §5.4; CC-31, MM-30
  // Corner case IDs CC-31
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data
  // Intent Reach default-arm recovery path from an unencoded state value (if reachable) or verify all 41 defined states in state_tx and state_rx.
  c_COV_40_P612_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx > STOP ##1 !rx_active);

  // COV-41 / P336 / no MM tag
  // Source §4.5, §5.4; CC-32, MM-27
  // Corner case IDs CC-32
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL, IDLE
  // Intent In TX IDLE with SDA==0, SCL==0, and TIMEOUT_CONFIG in 1..4094, reach count_timeout == TIMEOUT_CONFIG and observe the following cycle.
  c_COV_41_P336: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!tx_active && !SDA && !SCL && TIMEOUT_CONFIG inside {[14'd1:14'd4094]} && timeout_count == TIMEOUT_CONFIG) ##1 $changed(core_count_timeout));

  // COV-42 / P337 / no MM tag
  // Source §3, §4.3, §4.4, §8; CC-33, MM-11
  // Corner case IDs CC-33
  // Signals SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent External I2C device drives SDA during TX RESPONSE_* and drives SDA/SCL during RX mode.
  // Samples the target response or RX phase and SCL activity. External drive attribution requires a peer model.
  c_COV_42_P337: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL);

  // COV-42 / P337 / no MM tag
  // Source §3, §4.3, §4.4, §8; CC-33, MM-11
  // Corner case IDs CC-33
  // Signals SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent External I2C device drives SDA during TX RESPONSE_* and drives SDA/SCL during RX mode.
  // Samples the target response or RX phase and SCL activity. External drive attribution requires a peer model.
  c_COV_42_P337_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && $changed(SCL));

  // COV-43 / P171 / no MM tag
  // Source §4.1, §4.3, §4.4; MM-1
  // Corner case IDs none
  // Signals REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[1:0]==2'b10 with non-empty TX FIFO and valid timeout (spec TX mode), and program REGISTER_CONFIG[1:0]==2'b01 (spec RX mode), observing which FSM leaves IDLE.
  c_COV_43_P171: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ready_to_transmit && !rx_active);

  // COV-43 / P171 / no MM tag
  // Source §4.1, §4.3, §4.4; MM-1
  // Corner case IDs none
  // Signals REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Program REGISTER_CONFIG[1:0]==2'b10 with non-empty TX FIFO and valid timeout (spec TX mode), and program REGISTER_CONFIG[1:0]==2'b01 (spec RX mode), observing which FSM leaves IDLE.
  c_COV_43_P171_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !tx_active && tx_pending && timeout_count < TIMEOUT_CONFIG);

  // COV-44 / P225 / no MM tag
  // Source §4.2, §6.3, §8; MM-2
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, RX_WRITE_ENA, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.counter, STOP
  // Intent Complete RX reception through DATA1_8, RESPONSE_DATA1_1, and STOP while RX_F_FULL==0 and check RX_WRITE_ENA assertion.
  c_COV_44_P225: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && core_state_rx == 6'd36) ##[1:$] (core_state_rx == ACK_D1) ##[1:$] (core_state_rx == STOP && !rx_f_full) ##[0:$] RX_WRITE_ENA);

  // COV-45 / P613 / no MM tag
  // Source §4.4, §5.4; MM-3
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DELAY_BYTES
  // Intent Reach RX DELAY_BYTES with count_rx==2'd1 and count_tx==2'd0 at count_receive_data == REGISTER_CONFIG[13:2].
  c_COV_45_P613: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == DELAY_BYTES && core_count_rx == 1 && core_count_tx == 0 && core_count_receive_data == divisor);

  // COV-46 / P172 / no MM tag
  // Source §4.4; MM-4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, REGISTER_CONFIG, RESPONSE_DATA1_1
  // Intent Enter RX RESPONSE_DATA1_1 with non-zero timing divisor REGISTER_CONFIG[13:2] > 12'd0 and count_receive_data == 12'd0.
  c_COV_46_P172: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == ACK_D1 && divisor > 0 && core_count_receive_data == 0);

  // COV-47 / P25 / no MM tag
  // Source §4.4; MM-17
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, SDA, SCL, IDLE, START
  // Intent Enable RX mode immediately after reset while the I2C bus is idle (no START transition on SDA/SCL) and observe state_rx.
  c_COV_47_P25: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_active && SDA && SCL && !bus_start);

  // COV-48 / P226 / no MM tag
  // Source §4.3, §4.4, §8; MM-22
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_IN, SDA, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Transmit and receive an asymmetric byte pattern (such as 0x81 in CONTROLIN) to distinguish MSB-first from LSB-first serial bit ordering on SDA.
  // Uses asymmetric 0x80 and 0x96; the proposed example 0x81 is palindromic and cannot distinguish bit order.
  c_COV_48_P226: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && TX_DATA_OUT[7:0] inside {8'h80,8'h96} && SCL);

  // COV-48 / P226 / no MM tag
  // Source §4.3, §4.4, §8; MM-22
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_IN, SDA, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Transmit and receive an asymmetric byte pattern (such as 0x81 in CONTROLIN) to distinguish MSB-first from LSB-first serial bit ordering on SDA.
  // Uses asymmetric 0x80 and 0x96; the proposed example 0x81 is palindromic and cannot distinguish bit order.
  c_COV_48_P226_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && RX_DATA_IN[7:0] inside {8'h80,8'h96} && SCL);

  // COV-49 / P79 / no MM tag
  // Source §3.1, §4.6; MM-29
  // Corner case IDs none
  // Signals PRESETn, PSELx, REGISTER_CONFIG, TIMEOUT_CONFIG, PRDATA, SDA, SCL, PSLVERR
  // Intent Observe SDA, SCL, REGISTER_CONFIG, TIMEOUT_CONFIG, and PRDATA immediately after reset in idle mode 2'b00, and observe PSLVERR in mode 2'b11 when PSELx==0.
  c_COV_49_P79: cover property (@(posedge PCLK)
    $rose(PRESETn) && mode == 0);

  // COV-49 / P79 / no MM tag
  // Source §3.1, §4.6; MM-29
  // Corner case IDs none
  // Signals PRESETn, PSELx, REGISTER_CONFIG, TIMEOUT_CONFIG, PRDATA, SDA, SCL, PSLVERR
  // Intent Observe SDA, SCL, REGISTER_CONFIG, TIMEOUT_CONFIG, and PRDATA immediately after reset in idle mode 2'b00, and observe PSLVERR in mode 2'b11 when PSELx==0.
  c_COV_49_P79_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !access_phase && PSLVERR);

  // Antecedent activation for P4.
  act_a_P4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_active);

  // Antecedent activation for P14.
  act_a_P14: cover property (@(posedge PCLK) disable iff (!PRESETn)
    phase_measure_match && phase_was_data && phase_prev_divisor < phase_divisor);

  // P16 / P16 / no MM tag
  // Source spec 4.3
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, TIMEOUT_TX, TX_EMPTY, state_tx, BR_CLK_O, SDA_OUT, SCL, SDA
  // Intent [cover] in module_i2c, that in transmit mode (DATA_CONFIG_REG[1:0] == 2'b10) with PRESETn remaining high, a non-zero TIMEOUT_TX, and TX_EMPTY low, state_tx progresses from IDLE through START, data bit phases with BR_CLK_O toggling high and low, a response phase, and STOP happens. Signals: PRESETn, DATA_CONFIG_REG, TIMEOUT_TX, TX_EMPTY, state_tx, BR_CLK_O, SDA_OUT, SCL, SDA. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8, ENV-9, ENV-10. Check: none.
  c_P16: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2) throughout ((!tx_active && tx_pending && TIMEOUT_CONFIG != 0) ##[1:$] tx_phases ##[0:$] (tx_stop && tx_scl)));

  // P17 / P17 / no MM tag
  // Source spec 4.1, 5.4
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O
  // Intent [cover] in i2c, that with PRESETn remaining high, software programs REGISTER_CONFIG[13:2] to a small value (0, 1, 2, or 3) in transmit mode (REGISTER_CONFIG[1:0] == 2'b10) via APB 0x0000_0008 and DUT_I2C_INTERNAL_RX_TX.state_tx enters START and CONTROLIN_1 while DUT_I2C_INTERNAL_RX_TX.BR_CLK_O is observed happens. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O. Source: spec 4.1, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P17: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 2 && PWDATA[13:2] <= 3) ##[1:$] (mode == 2 && tx_bits && $changed(tx_scl)));

  // P18 / P18 / no MM tag
  // Source spec 4.3
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, RESPONSE, count_send_data, BR_CLK_O, SDA_OUT
  // Intent [cover] in module_i2c, that in transmit mode (DATA_CONFIG_REG[1:0] == 2'b10) with PRESETn remaining high, state_tx enters NACK after RESPONSE captures 1 and advances count_send_data while BR_CLK_O transitions high happens. Signals: PRESETn, DATA_CONFIG_REG, state_tx, RESPONSE, count_send_data, BR_CLK_O, SDA_OUT. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P18: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && core_RESPONSE) ##[1:$] (core_state_tx == NACK && $changed(core_count_send_data) && $changed(tx_scl)));

  // P21 / P21 / no MM tag
  // Source spec 3, 4.4, I2C-bus Specification (UM10204)
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, SCL, BR_CLK_O_RX, SDA, SDA_OUT_RX, state_rx
  // Intent [cover] in module_i2c, that while PRESETn is high in RX mode (DATA_CONFIG_REG[1:0] == 2'b01), an external I2C master drives SCL high while BR_CLK_O_RX is low happens. Signals: PRESETn, DATA_CONFIG_REG, SCL, BR_CLK_O_RX, SDA, SDA_OUT_RX, state_rx. Source: spec 3, 4.4, I2C-bus Specification (UM10204). Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-11. Check: none.
  // SCL high and local RX clock low are observable. Peer ownership of the resolved SCL level is unavailable.
  c_P21: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && SCL && !rx_scl);

  // P23 / P23 / no MM tag
  // Source spec 4.1, 4.5
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, RX_F_FULL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.count_receive_data
  // Intent [cover] in i2c, that while PRESETn is high, software programs error mode (REGISTER_CONFIG[1:0] == 2'b11) while RX_F_FULL is low and DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE with DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX and DUT_I2C_INTERNAL_RX_TX.count_receive_data observed happens. Signals: PRESETn, REGISTER_CONFIG, RX_F_FULL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.count_receive_data. Source: spec 4.1, 4.5. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P23: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 3 && !rx_active && !rx_f_full) ##1 (mode == 3 && !rx_active && $changed({rx_scl,rx_sda,core_count_receive_data})));

  // Antecedent activation for P28.
  act_a_P28: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active);

  // Antecedent activation for P29.
  act_a_P29: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_active && !rx_f_full && bus_start);

  // Antecedent activation for P30.
  act_a_P30: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active);

  // P31 / P31 / no MM tag
  // Source spec 4.4, I2C-bus Specification (UM10204)
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, RX_F_FULL, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX
  // Intent [cover] in i2c, that while PRESETn is high in RX mode (REGISTER_CONFIG[1:0] == 2'b01) with RX_F_FULL low and DUT_I2C_INTERNAL_RX_TX.state_rx in IDLE, an external I2C master drives a HIGH-to-LOW transition on SDA while SCL is HIGH with DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX observed happens. Signals: PRESETn, REGISTER_CONFIG, RX_F_FULL, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX. Source: spec 4.4, I2C-bus Specification (UM10204). Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-11. Check: none.
  c_P31: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && !rx_active && !rx_f_full && bus_start) ##1 rx_start);

  // P32 / P32 / no MM tag
  // Source spec 4.1, 4.3
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, BR_CLK_O, BR_CLK_O_RX, SCL
  // Intent [cover] in module_i2c, that while PRESETn is high in TX mode (DATA_CONFIG_REG[1:0] == 2'b10), state_tx is in an active transmit phase (not IDLE) while BR_CLK_O and BR_CLK_O_RX have opposite values happens. Signals: PRESETn, DATA_CONFIG_REG, state_tx, BR_CLK_O, BR_CLK_O_RX, SCL. Source: spec 4.1, 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P32: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_active && tx_scl != rx_scl);

  // Antecedent activation for P41.
  act_a_P41: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_counter > 1 && !rx_wr_en);

  // Antecedent activation for P41.
  act_a_P41_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_counter == 1 && !rx_wr_en);

  // Antecedent activation for P42.
  act_a_P42: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && RX_WRITE_ENA && RX_RD_EN);

  // Antecedent activation for P43.
  act_a_P43: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && !RX_WRITE_ENA && cfg_write);

  // Antecedent activation for P57.
  act_a_P57: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && accepted && tx_addr && !tx_rd_en);

  // Antecedent activation for P58.
  act_a_P58: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && TX_RD_EN && !TX_WRITE_ENA);

  // Antecedent activation for P59.
  act_a_P59: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && TX_WRITE_ENA && TX_RD_EN);

  // Antecedent activation for P60.
  act_a_P60: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && accepted && !tx_addr && !tx_rd_en);

  // P62 / P62 / no MM tag
  // Source spec 4.5, 5.3, FIFO2
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, INT_TX
  // Intent [cover] in i2c, that while PRESETn remains 1 after reset deassertion, TX_WRITE_ENA and TX_RD_EN are both 1 in the same clock cycle while DUT_FIFO_TX.counter is 1 and INT_TX is 0 happens. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, INT_TX. Source: spec 4.5, 5.3, FIFO2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8, ENV-9, ENV-10. Check: none.
  c_P62: cover property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA && TX_RD_EN && tx_counter == 1 && !INT_TX);

  // P68 / P68 / no MM tag
  // Source spec 4.2, 4.4, 8
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, RX_F_FULL, RX_WRITE_ENA, RX_DATA_IN, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA
  // Intent [cover] in i2c, that while PRESETn remains high in receive mode (REGISTER_CONFIG[1:0] equal to 2'b01), DUT_I2C_INTERNAL_RX_TX.state_rx completes a 4-byte serial reception on SDA and SCL while RX_F_FULL is low and an APB read transfer at 0x0000_0004 subsequently observes PRDATA, happens. Signals: PRESETn, REGISTER_CONFIG, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, RX_F_FULL, RX_WRITE_ENA, RX_DATA_IN, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA. Source: spec 4.2, 4.4, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-11, ENV-12. Check: none.
  c_P68: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && !rx_f_full) ##[1:$] rx_phases ##[0:$] rx_push_valid ##[1:$] (accepted && rx_addr && rx_pop_valid && PRDATA == rx_data_out && rx_ordered));

  // P81 / P81 / no MM tag
  // Source spec 3.1, 5.2, 5.4
  // Corner case IDs none
  // Signals PRESETn, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, PRDATA
  // Intent [cover] in i2c, that while PRESETn remains high, TX_F_EMPTY asserts high while DUT_I2C_INTERNAL_RX_TX.state_tx is in IDLE after serial transmit activity with DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, and PRDATA observed, happens. Signals: PRESETn, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, PRDATA. Source: spec 3.1, 5.2, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P81: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid ##[1:$] (!tx_active && tx_f_empty && !rx_active));

  // Antecedent activation for P82.
  act_a_P82: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_counter > 1 && rx_rd_ptr == 15);

  // Antecedent activation for P98.
  act_a_P98: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && PSLVERR && access_phase && cfg_addr && PWDATA[1:0] != 3);

  // Antecedent activation for P109.
  act_a_P109: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write);

  // P125 / P125 / no MM tag
  // Source spec 3.1, 5.3
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, TX_F_FULL, RX_F_EMPTY, DUT_FIFO_TX.counter, DUT_FIFO_RX.counter
  // Intent [cover] in i2c, that after reset deassertion while PRESETn remains high, an APB write to address 0x0 arrives while TX_F_FULL is high (DUT_FIFO_TX.counter at 15) and an APB read from address 0x4 arrives while RX_F_EMPTY is high (DUT_FIFO_RX.counter at 0) while observing PREADY and PSLVERR happens. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, TX_F_FULL, RX_F_EMPTY, DUT_FIFO_TX.counter, DUT_FIFO_RX.counter. Source: spec 3.1, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P125: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_f_full && access_phase && tx_addr) ##[1:$] (rx_f_empty && access_phase && rx_addr));

  // Antecedent activation for P158.
  act_a_P158_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !PWRITE && PADDR == 8);

  // Antecedent activation for P177.
  act_a_P177: cover property (@(posedge PCLK)
    (PRESETn && tx_active) ##1 !PRESETn);

  // Antecedent activation for P180.
  act_a_P180: cover property (@(posedge PCLK)
    !PRESETn && (TX_WRITE_ENA || TX_RD_EN));

  // Antecedent activation for P181.
  act_a_P181: cover property (@(posedge PCLK)
    !PRESETn && (RX_WRITE_ENA || RX_RD_EN));

  // Antecedent activation for P182.
  act_a_P182: cover property (@(posedge PCLK)
    !PRESETn && tx_f_full);

  // Antecedent activation for P183.
  act_a_P183: cover property (@(posedge PCLK)
    !PRESETn && mode == 3);

  // Antecedent activation for P184.
  act_a_P184: cover property (@(posedge PCLK)
    !PRESETn && !rx_f_empty);

  // P188 / P188 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, TX_F_FULL, TX_WRITE_ENA, DUT_FIFO_TX.counter, TX_F_EMPTY
  // Intent [cover] in i2c, that PRESETn asserts low (driving RESET_N high) on a rising edge of PCLK while TX_F_FULL is high and TX_WRITE_ENA is high, resetting DUT_FIFO_TX.counter to 0 and asserting TX_F_EMPTY on the next clock edge happens. Signals: PCLK, PRESETn, RESET_N, TX_F_FULL, TX_WRITE_ENA, DUT_FIFO_TX.counter, TX_F_EMPTY. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_P188: cover property (@(posedge PCLK)
    (!PRESETn && tx_f_full && TX_WRITE_ENA) ##1 fifo_tx_reset_ok);

  // Antecedent activation for P203.
  act_a_P203: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_state_rx == ACK_D1 && core_count_receive_data != divisor);

  // Antecedent activation for P221.
  act_a_P221: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active);

  // Antecedent activation for P231.
  act_a_P231: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && rx_addr && rx_counter >= 2) ##1 setup_phase ##1 (accepted && rx_addr));

  // Antecedent activation for P232.
  act_a_P232: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && RX_RD_EN && !RX_WRITE_ENA);

  // Antecedent activation for P233.
  act_a_P233: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && RX_WRITE_ENA && !RX_RD_EN);

  // Antecedent activation for P234.
  act_a_P234: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty);

  // Antecedent activation for P234.
  act_a_P234_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full);

  // Antecedent activation for P234.
  act_a_P234_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && !rx_f_full && !rx_f_empty);

  // Antecedent activation for P235.
  act_a_P235: cover property (@(posedge PCLK)
    !PRESETn && rx_counter > 0);

  // Antecedent activation for P236.
  act_a_P236: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) && !rx_f_full);

  // Antecedent activation for P250.
  act_a_P250: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && RX_WRITE_ENA && !RX_RD_EN);

  // Antecedent activation for P251.
  act_a_P251: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_rd_ptr == 15 && rx_counter == 1 && RX_RD_EN && !RX_WRITE_ENA);

  // Antecedent activation for P252.
  act_a_P252: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_f_empty && $rose(core_state_rx == STOP) && !RX_RD_EN);

  // P253 / P253 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, RX_F_EMPTY, DUT_FIFO_RX.counter
  // Intent [cover] in i2c, that after DUT_FIFO_RX becomes non-empty (RX_F_EMPTY is low and DUT_FIFO_RX.counter is non-zero), PRESETn asserts low (RESET_N high) at a rising edge of PCLK and RX_F_EMPTY returns high on the next clock edge happens. Signals: PCLK, PRESETn, RESET_N, RX_F_EMPTY, DUT_FIFO_RX.counter. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_P253: cover property (@(posedge PCLK)
    (!PRESETn && !rx_f_empty) ##1 (rx_f_empty && INT_RX));

  // Antecedent activation for P267.
  act_a_P267: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && RX_RD_EN && !RX_WRITE_ENA);

  // P269 / P269 / no MM tag
  // Source spec 5.3, 6.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, RX_F_FULL, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter
  // Intent [cover] in i2c, that while PRESETn remains 1, RX_F_FULL rises from 0 to 1 on a write-only push into DUT_FIFO_RX at DUT_FIFO_RX.counter equal to 14 and later falls from 1 to 0 on a read-only APB pop at 0x0000_0004 (RX_RD_EN is 1 and RX_WRITE_ENA is 0) happens. Signals: PCLK, PRESETn, RX_F_FULL, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P269: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_counter == 14 && rx_push_valid && !rx_rd_en) ##1 rx_f_full ##[1:$] (rx_f_full && rx_rd_en && !rx_wr_en) ##1 !rx_f_full);

  // Antecedent activation for P281.
  act_a_P281: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_pop_valid);

  // Antecedent activation for P303.
  act_a_P303: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active);

  // Antecedent activation for P304.
  act_a_P304: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_response_complete && core_RESPONSE);

  // Antecedent activation for P328.
  act_a_P328: cover property (@(posedge PCLK)
    (PRESETn && tx_active) ##1 !PRESETn);

  // P347 / P347 / no MM tag
  // Source spec 3, 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O
  // Intent [cover] in i2c, that while PRESETn remains high and TX mode is active (REGISTER_CONFIG[1:0] equals 2'b10), DUT_I2C_INTERNAL_RX_TX.state_tx enters a TX bit-shifting phase (CONTROLIN_1 through CONTROLIN_8) and subsequently enters RESPONSE_CIN while SCL_ENABLE and DUT_I2C_INTERNAL_RX_TX.BR_CLK_O are observed happens. Signals: PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O. Source: spec 3, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P347: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_bits && SCL_ENABLE) ##[1:$] (mode == 2 && tx_ack));

  // Antecedent activation for P348.
  act_a_P348: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active);

  // Antecedent activation for P349.
  act_a_P349: cover property (@(posedge PCLK)
    !PRESETn && (tx_ack || rx_ack));

  // Antecedent activation for P350.
  act_a_P350: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_ack || rx_ack) && PWDATA[1:0] == 3);

  // Antecedent activation for P351.
  act_a_P351: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active && tx_response_complete && core_RESPONSE);

  // Antecedent activation for P352.
  act_a_P352: cover property (@(posedge PCLK) disable iff (!PRESETn)
    phase_measure_match && phase_was_response && phase_prev_divisor < phase_divisor);

  // P353 / P353 / no MM tag
  // Source spec 4.6, 5.4, 7
  // Corner case IDs none
  // Signals PRESETn, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [cover] in i2c, that PRESETn is asserted low while DUT_I2C_INTERNAL_RX_TX.state_tx or DUT_I2C_INTERNAL_RX_TX.state_rx is in a response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) and SCL_ENABLE is asserted happens. Signals: PRESETn, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.6, 5.4, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_P353: cover property (@(posedge PCLK)
    (!PRESETn && (tx_ack || rx_ack)) ##1 (!tx_active && !rx_active && !SCL_ENABLE));

  // Antecedent activation for P382.
  act_a_P382: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active);

  // P397 / P397 / no MM tag
  // Source spec 4.4, 5.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, SDA, SCL
  // Intent [cover] in i2c, that while PRESETn remains high, after a TX frame observes NACK (setting DUT_I2C_INTERNAL_RX_TX.RESPONSE high), software switches to receive mode (REGISTER_CONFIG[1:0] == 2'b01) and an RX frame reaches a response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) with ACK (SDA low while SCL is high) happens. Signals: PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, SDA, SCL. Source: spec 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-11. Check: none.
  c_P397: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && core_RESPONSE) ##[1:$] (mode == 1 && bus_start) ##[1:$] rx_phases);

  // P405 / P405 / no MM tag
  // Source spec 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, SDA_ENABLE, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE
  // Intent [cover] in i2c, that while PRESETn remains HIGH in TX mode (REGISTER_CONFIG[1:0] == 2'b10) with a non-zero TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx enters a RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1 phase with SDA_ENABLE indicating SDA release, samples a NACK (DUT_I2C_INTERNAL_RX_TX.RESPONSE == 1), transitions to NACK with SDA_ENABLE returning to drive phase, and re-enters a response phase on retry happens. Signals: PRESETn, SDA_ENABLE, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE. Source: spec 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P405: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && TIMEOUT_CONFIG != 0 && !SDA_ENABLE);

  // Antecedent activation for P406.
  act_a_P406: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && TIMEOUT_CONFIG != 0);

  // Antecedent activation for P407.
  act_a_P407: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] inside {2'd0,2'd3});

  // Antecedent activation for P408.
  act_a_P408: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack || rx_ack));

  // P409 / P409 / no MM tag
  // Source spec 4.6, 7
  // Corner case IDs none
  // Signals PRESETn, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent [cover] in i2c, that PRESETn is asserted LOW (0) while DUT_I2C_INTERNAL_RX_TX.state_tx is in RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1 with SDA_ENABLE in its TX acknowledge-release state and then deasserts HIGH (1) happens. Signals: PRESETn, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx. Source: spec 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_P409: cover property (@(posedge PCLK)
    (!PRESETn && tx_ack) ##1 (!tx_active && !rx_active));

  // Antecedent activation for P411.
  act_a_P411: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode inside {2'd0,2'd3} && !tx_active && !rx_active);

  // Antecedent activation for P424.
  act_a_P424: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && (tx_bits || tx_start || tx_stop));

  // Antecedent activation for P425.
  act_a_P425: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && tx_scl);

  // P427 / P427 / no MM tag
  // Source spec 4.3
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, TIMEOUT_TX, TX_EMPTY, state_tx, SDA_OUT, BR_CLK_O, SDA, SCL
  // Intent [cover] in module_i2c, that PRESETn remains high in transmit mode (DATA_CONFIG_REG[1:0] = 2'b10) with non-zero TIMEOUT_TX and TX_EMPTY low, and state_tx progresses from IDLE through START, data byte phases, and STOP with SDA_OUT and BR_CLK_O driving the serial frame happens. Signals: PRESETn, DATA_CONFIG_REG, TIMEOUT_TX, TX_EMPTY, state_tx, SDA_OUT, BR_CLK_O, SDA, SCL. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8, ENV-9, ENV-10. Check: none.
  c_P427: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2) throughout ((!tx_active && tx_pending && TIMEOUT_CONFIG != 0) ##[1:$] tx_phases));

  // P428 / P428 / no MM tag
  // Source spec 4.3
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, TX_DATA_OUT, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.next_state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT
  // Intent [cover] in i2c, that PRESETn remains high in transmit mode (REGISTER_CONFIG[1:0] = 2'b10), DUT_I2C_INTERNAL_RX_TX.RESPONSE captures a NACK during a TX response phase, DUT_I2C_INTERNAL_RX_TX.state_tx enters NACK while DUT_I2C_INTERNAL_RX_TX.count_send_data advances and DUT_I2C_INTERNAL_RX_TX.SDA_OUT drives the restart phase, and DUT_I2C_INTERNAL_RX_TX.next_state_tx exits NACK back to a retried byte phase happens. Signals: PRESETn, REGISTER_CONFIG, TX_DATA_OUT, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.next_state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P428: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && core_RESPONSE) ##[1:$] ((core_state_tx == NACK) && bus_start));

  // P429 / P429 / no MM tag
  // Source spec 4.1, 5.4
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT
  // Intent [cover] in i2c, that PRESETn remains high, an accepted APB write to address 0x0000_0008 programs REGISTER_CONFIG[13:2] to a small divisor (0, 1, 2, or 3) or a large divisor (>= 1366), and a TX transfer runs through DUT_I2C_INTERNAL_RX_TX.state_tx with DUT_I2C_INTERNAL_RX_TX.count_send_data and DUT_I2C_INTERNAL_RX_TX.SDA_OUT active happens. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT. Source: spec 4.1, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P429: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && (PWDATA[13:2] <= 3 || PWDATA[13:2] >= 1366)) ##[1:$] (mode == 2 && tx_active && $changed(tx_sda)));

  // Antecedent activation for P440.
  act_a_P440: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active && !rx_f_full);

  // Antecedent activation for P441.
  act_a_P441: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && (tx_start || tx_bits || tx_stop));

  // Antecedent activation for P443.
  act_a_P443: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active);

  // Antecedent activation for P444.
  act_a_P444: cover property (@(posedge PCLK)
    (PRESETn && (rx_active || core_count_receive_data != 0)) ##1 !PRESETn ##1 PRESETn);

  // Antecedent activation for P464.
  act_a_P464: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !PWRITE && PADDR == 12);

  // Antecedent activation for P480.
  act_a_P480: cover property (@(posedge PCLK) disable iff (!PRESETn)
    setup_phase && tx_addr && !TX_RD_EN);

  // Antecedent activation for P481.
  act_a_P481: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !tx_addr && !TX_RD_EN);

  // Antecedent activation for P482.
  act_a_P482: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_ptr == 15 && tx_push_valid && !tx_rd_en);

  // Antecedent activation for P484.
  act_a_P484: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_full && !tx_f_empty);

  // Antecedent activation for P485.
  act_a_P485: cover property (@(posedge PCLK)
    (!PRESETn && TX_WRITE_ENA) ##1 PRESETn);

  // P488 / P488 / no MM tag
  // Source spec 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty
  // Intent [cover] in i2c, that with PRESETn high, TX_WRITE_ENA and TX_RD_EN are both 1 in the same cycle while TX_DATA_IN supplies a new write word and DUT_FIFO_TX.f_full and DUT_FIFO_TX.f_empty are both 0 happens. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty. Source: spec 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9. Check: none.
  c_P488: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_full && !tx_f_empty);

  // Antecedent activation for P497.
  act_a_P497: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && tx_rd_en);

  // Antecedent activation for P497.
  act_a_P497_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_wr_en && tx_rd_en);

  // Antecedent activation for P498.
  act_a_P498: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_response_complete && core_RESPONSE);

  // Antecedent activation for P499.
  act_a_P499: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_f_empty && !TX_RD_EN && TX_WRITE_ENA);

  // Antecedent activation for P500.
  act_a_P500: cover property (@(posedge PCLK)
    !PRESETn);

  // Antecedent activation for P500.
  act_a_P500_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_push_valid && !tx_rd_en);

  // P502 / P502 / no MM tag
  // Source spec 5.3
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, TX_DATA_OUT, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [cover] in i2c, that while PRESETn remains high, TX_WRITE_ENA and TX_RD_EN are asserted in the same clock cycle while TX_F_FULL is high so DUT_FIFO_TX.rd_ptr and TX_DATA_OUT advance at the full boundary happens. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, TX_DATA_OUT, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_P502: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_f_full && TX_WRITE_ENA && TX_RD_EN) ##1 $changed(tx_rd_ptr));

  // Antecedent activation for P514.
  act_a_P514: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && TX_WRITE_ENA && TX_RD_EN);

  // Antecedent activation for P515.
  act_a_P515: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && accepted && tx_addr && !TX_RD_EN);

  // Antecedent activation for P535.
  act_a_P535: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && TX_RD_EN && !TX_WRITE_ENA);

  // Antecedent activation for P536.
  act_a_P536: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && tx_f_full);

  // Antecedent activation for P557.
  act_a_P557: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_stop && TX_RD_EN && !core_RESPONSE);

  // Antecedent activation for P558.
  act_a_P558: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !tx_active && tx_pending);

  // Antecedent activation for P580.
  act_a_P580: cover property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA);

  // Antecedent activation for P606.
  act_a_P606: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode inside {2'd0,2'd2} && !rx_active);

  // P615 / P615 / no MM tag
  // Source spec 4.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, DATA_CONFIG_REG, state_tx, count_send_data, count_receive_data
  // Intent [cover] in module_i2c, that while PRESETn remains high in transmit mode (DATA_CONFIG_REG[1:0] is 2'b10), state_tx enters NACK while count_send_data is active and count_receive_data is 0 happens. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, count_send_data, count_receive_data. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P615: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && core_state_tx == NACK && core_count_receive_data == 0 && $changed(core_count_send_data));

  // Antecedent activation for P626.
  act_a_P626: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_state_rx == DELAY_BYTES && core_count_receive_data < divisor);

  // Antecedent activation for P649.
  act_a_P649: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_scl && $past(tx_scl));

  // P656 / P656 / no MM tag
  // Source spec 4.3, 4.5
  // Corner case IDs none
  // Signals PRESETn, state_tx, DATA_CONFIG_REG, TX_EMPTY, count_timeout, TIMEOUT_TX, count_send_data
  // Intent [cover] in module_i2c, that while PRESETn remains high, state_tx is in IDLE with DATA_CONFIG_REG[1:0] equal to 2'b10, TX_EMPTY low, and count_timeout greater than or equal to TIMEOUT_TX while count_send_data is observed happens. Signals: PRESETn, state_tx, DATA_CONFIG_REG, TX_EMPTY, count_timeout, TIMEOUT_TX, count_send_data. Source: spec 4.3, 4.5. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P656: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && timeout_count >= TIMEOUT_CONFIG && $changed(core_count_send_data));

  // Antecedent activation for P667.
  act_a_P667: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !tx_active && tx_pending && timeout_count == TIMEOUT_CONFIG && !SDA && !SCL) ##[1:$] (SDA && SCL && mode == 2));

  // P672 / P672 / no MM tag
  // Source spec 4.1, 4.3, 4.5
  // Corner case IDs none
  // Signals PRESETn, DUT_I2C_INTERNAL_RX_TX.state_tx, REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG
  // Intent [cover] in i2c, that with PRESETn remaining 1, DUT_I2C_INTERNAL_RX_TX.state_tx is in IDLE with REGISTER_CONFIG[1:0] equal to 2'b10, TX_F_EMPTY at 0, and DUT_I2C_INTERNAL_RX_TX.count_timeout less than TIMEOUT_CONFIG, and DUT_I2C_INTERNAL_RX_TX.state_tx transitions to START on the next clock edge happens. Signals: PRESETn, DUT_I2C_INTERNAL_RX_TX.state_tx, REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG. Source: spec 4.1, 4.3, 4.5. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P672: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ready_to_transmit ##1 tx_start);

  // Antecedent activation for P683.
  act_a_P683: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && (tx_bits || (tx_ack && !tx_response_complete)));

  // P688 / P688 / no MM tag
  // Source spec 4.1, 5.4
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, count_tx, count_send_data
  // Intent [cover] in module_i2c, that while PRESETn remains high and DATA_CONFIG_REG[1:0] is 2'b10 (transmit mode) with DATA_CONFIG_REG[13:2] equal to 0, 1, 2, or 3, state_tx enters START and reaches count_tx initialization happens. Signals: PRESETn, DATA_CONFIG_REG, state_tx, count_tx, count_send_data. Source: spec 4.1, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P688: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && divisor <= 3 && tx_start) ##[1:$] (tx_bits && core_count_tx == 3));

  // P726 / P726 / no MM tag
  // Source spec 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [cover] in i2c, that while PRESETn remains 1, DUT_FIFO_TX.wr_ptr and DUT_FIFO_TX.rd_ptr wrap from 15 to 0 after more than 16 accepted writes and reads while DUT_FIFO_TX.counter tracks occupancy happens. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P726: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push_valid && tx_wr_ptr == 15) ##1 (tx_wr_ptr == 0 && tx_counter == tx_distance) ##[1:$] (tx_pop_valid && tx_rd_ptr == 15) ##1 (tx_rd_ptr == 0 && tx_counter == tx_distance));

  // Antecedent activation for P730.
  act_a_P730: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !rx_active);

  // Antecedent activation for P733.
  act_a_P733: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 3 && setup_phase && cfg_addr && PWDATA[1:0] == 3);

  // Antecedent activation for P734.
  act_a_P734: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !cfg_write);

  // Antecedent activation for P735.
  act_a_P735: cover property (@(posedge PCLK)
    $rose(PRESETn));

  // Antecedent activation for P736.
  act_a_P736: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3 && (tx_active || rx_active));

  // P740 / P740 / no MM tag
  // Source spec 4.5, 4.6, 7
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, error, PSLVERR
  // Intent [cover] in i2c, that after REGISTER_CONFIG[1:0] is programmed to 2'b11 and error and PSLVERR are high, PRESETn is asserted low and then deasserted high, returning REGISTER_CONFIG[1:0] to 2'b00 with error and PSLVERR low happens. Signals: PRESETn, REGISTER_CONFIG, error, PSLVERR. Source: spec 4.5, 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  c_P740: cover property (@(posedge PCLK)
    (PRESETn && mode == 3 && error && PSLVERR) ##1 !PRESETn ##[1:$] (PRESETn && mode == 0 && !error && !PSLVERR));

  // Antecedent activation for P757.
  act_a_P757: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !TX_RD_EN);

  // Antecedent activation for P757.
  act_a_P757_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !RX_RD_EN);

  // P762 / P762 / no MM tag
  // Source spec 4.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, TX_F_EMPTY, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_FIFO_TX.rd_ptr
  // Intent [cover] in i2c, that while PRESETn remains high in transmit mode (REGISTER_CONFIG[1:0] == 2'b10) with non-empty DUT_FIFO_TX, DUT_I2C_INTERNAL_RX_TX.state_tx reaches RESPONSE_DATA1_1 with DUT_I2C_INTERNAL_RX_TX.count_send_data equal to REGISTER_CONFIG[13:2] and DUT_I2C_INTERNAL_RX_TX.RESPONSE == 1'b1 (NACK) while observing DUT_FIFO_TX.rd_ptr happens. Signals: PCLK, PRESETn, REGISTER_CONFIG, TX_F_EMPTY, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_FIFO_TX.rd_ptr. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  c_P762: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && core_state_tx == ACK_D1 && tx_response_complete && !core_RESPONSE && tx_pending) ##1 TX_RD_EN ##1 (tx_rd_ptr == $past(tx_rd_ptr) + 4'd1));

  // Antecedent activation for P794.
  act_a_P794: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_start && core_count_receive_data == divisor && RX_DATA_IN[1:0] != 0);

  // Antecedent activation for P864.
  act_a_P864: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && divisor == 0 && $rose(tx_start));

  // Antecedent activation for P893.
  act_a_P893: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && !tx_rd_en);

  // Antecedent activation for P894.
  act_a_P894: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && !tx_wr_en);

  // Antecedent activation for P895.
  act_a_P895: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && !tx_rd_en);

  // Antecedent activation for P896.
  act_a_P896: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_rd_en && !rx_wr_en);

  // Antecedent activation for P897.
  act_a_P897: cover property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && !rx_rd_en);

  // Antecedent activation for P898.
  act_a_P898: cover property (@(posedge PCLK)
    !PRESETn && tx_counter > 0);

  // Antecedent activation for P899.
  act_a_P899: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_accounting_contaminated && !(tx_wr_en && tx_rd_en));

  // Antecedent activation for P900.
  act_a_P900: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_push_valid && !tx_rd_en);

  // P903 / P903 / no MM tag
  // Source spec 5.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [cover] in i2c, that while PRESETn remains high, after a write-only increments DUT_FIFO_TX.counter via DUT_FIFO_TX.w_counter, a subsequent idle cycle with TX_WRITE_ENA low and TX_RD_EN low occurs, and later a write-while-full cycle with TX_F_FULL high, TX_WRITE_ENA high, and TX_RD_EN low occurs, exercising the hold branch of DUT_FIFO_TX.w_counter, happens. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P903: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push_valid && !tx_rd_en && tx_next_count == tx_counter+4'd1) ##1 (!tx_wr_en && !tx_rd_en) ##1 (tx_pop_valid && !tx_wr_en && tx_next_count == tx_counter-4'd1));

  // P904 / P904 / no MM tag
  // Source spec 4.5, 5.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, TX_F_EMPTY, INT_TX, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr
  // Intent [cover] in i2c, that while PRESETn remains high, DUT_FIFO_TX fills to DUT_FIFO_TX.counter == 15 (TX_F_FULL high) via DUT_FIFO_TX.w_counter updates, advances DUT_FIFO_TX.wr_ptr across the 15-to-0 wrap boundary, and drains back to DUT_FIFO_TX.counter == 0 (TX_F_EMPTY high, INT_TX high), happens. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, TX_F_EMPTY, INT_TX, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr. Source: spec 4.5, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  c_P904: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full ##[1:$] (tx_push_valid && tx_wr_ptr == 15) ##1 (tx_wr_ptr == 0) ##[1:$] (tx_pop_valid && tx_rd_ptr == 15) ##1 (tx_rd_ptr == 0));

  // Antecedent activation for P921.
  act_a_P921: cover property (@(posedge PCLK) disable iff (!PRESETn)
    !TX_WRITE_ENA);

  // OBS-RX-PUSH / canonical / no MM tag
  // Source
  // Corner case IDs none
  // Signals see expression and bind
  // Intent MM-2 activation probe for any RX FIFO write after reset, independent of whether a peer frame completes.
  // MM-2 activation probe for any RX FIFO write after reset, independent of whether a peer frame completes.
  c_OBS_RX_PUSH: cover property (@(posedge PCLK) disable iff (!PRESETn)
    RX_WRITE_ENA);

  // OBS-TX-NACK / canonical / no MM tag
  // Source
  // Corner case IDs none
  // Signals see expression and bind
  // Intent MM-7, MM-8, MM-9, MM-10 and MM-31 integrated reachability probe with native line resolution.
  // MM-7, MM-8, MM-9, MM-10 and MM-31 integrated reachability probe with native line resolution.
  c_OBS_TX_NACK: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK);

  // OBS-RX-NACK / canonical / no MM tag
  // Source
  // Corner case IDs none
  // Signals see expression and bind
  // Intent MM-5 integrated reachability probe with native line resolution.
  // MM-5 integrated reachability probe with native line resolution.
  c_OBS_RX_NACK: cover property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == NACK);

  // OBS-TX-IDLE-EXIT / canonical / no MM tag
  // Source
  // Corner case IDs none
  // Signals see expression and bind
  // Intent MM-1 activation probe. TX mode and timeout qualify the antecedent before the sampled IDLE exit.
  // MM-1 activation probe. TX mode and timeout qualify the antecedent before the sampled IDLE exit.
  c_OBS_TX_IDLE_EXIT: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !tx_active && tx_pending && timeout_count < TIMEOUT_CONFIG) ##1 tx_start);
