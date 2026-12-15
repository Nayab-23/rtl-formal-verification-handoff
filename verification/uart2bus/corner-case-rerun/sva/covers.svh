  // Activation for V-RST-1, a_V_RST_1_1.
  act_a_V_RST_1_1: cover property (@(posedge clock)
    reset);

  // Activation for V-RST-2, a_V_RST_2_1.
  act_a_V_RST_2_1: cover property (@(posedge clock)
    reset);

  // Activation for V-RST-3, a_V_RST_3_1.
  act_a_V_RST_3_1: cover property (@(posedge clock)
    $fell(reset));

  // Activation for V-BUS-2, a_V_BUS_2_1.
  act_a_V_BUS_2_1: cover property (@(posedge clock) disable iff (reset)
    stalled);

  // Activation for V-BUS-3, a_V_BUS_3_1.
  act_a_V_BUS_3_1: cover property (@(posedge clock) disable iff (reset)
    read_req && int_gnt);

  // Activation for V-BUS-4, a_V_BUS_4_1.
  act_a_V_BUS_4_1: cover property (@(posedge clock) disable iff (reset)
    write_req && int_gnt);

  // Activation for V-BUS-5, a_V_BUS_5_2.
  act_a_V_BUS_5_2: cover property (@(posedge clock) disable iff (reset)
    int_read);

  // Activation for V-BUS-5, a_V_BUS_5_3.
  act_a_V_BUS_5_3: cover property (@(posedge clock) disable iff (reset)
    int_write);

  // Activation for V-BUS-6, a_V_BUS_6_1.
  act_a_V_BUS_6_1: cover property (@(posedge clock) disable iff (reset)
    reset_history && int_read);

  // Activation for V-BUS-6, a_V_BUS_6_2.
  act_a_V_BUS_6_2: cover property (@(posedge clock) disable iff (reset)
    reset_history && int_write);

  // Activation for V-BUS-7, a_V_BUS_7_1.
  act_a_V_BUS_7_1: cover property (@(posedge clock) disable iff (reset)
    int_read);

  // Activation for V-BUS-8, a_V_BUS_8_1.
  act_a_V_BUS_8_1: cover property (@(posedge clock) disable iff (reset)
    int_req && int_gnt);

  // Activation for V-BUS-9, a_V_BUS_9_1.
  act_a_V_BUS_9_1: cover property (@(posedge clock) disable iff (reset)
    stalled);

  // Activation for V-BUS-9, a_V_BUS_9_2.
  act_a_V_BUS_9_2: cover property (@(posedge clock) disable iff (reset)
    write_req && !int_gnt);

  // Activation for V-TXT-1, a_V_TXT_1_1.
  act_a_V_TXT_1_1: cover property (@(posedge clock) disable iff (reset)
    !new_rx_data);

  // Activation for V-TXT-2, a_V_TXT_2_1.
  act_a_V_TXT_2_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data);

  // Activation for V-TXT-3, a_V_TXT_3_1.
  act_a_V_TXT_3_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_IDLE && read_letter);

  // Activation for V-TXT-4, a_V_TXT_4_1.
  act_a_V_TXT_4_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_IDLE && write_letter);

  // Activation for V-TXT-5, a_V_TXT_5_1.
  act_a_V_TXT_5_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse);

  // Activation for V-TXT-5, a_V_TXT_5_2.
  act_a_V_TXT_5_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm inside {MAIN_WHITE1,MAIN_DATA,MAIN_WHITE2});

  // Activation for V-TXT-5, a_V_TXT_5_3.
  act_a_V_TXT_5_3: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && text_parse);

  // Activation for V-TXT-6, a_V_TXT_6_1.
  act_a_V_TXT_6_1: cover property (@(posedge clock) disable iff (reset)
    good_text_eol && !write_command);

  // Activation for V-TXT-7, a_V_TXT_7_1.
  act_a_V_TXT_7_1: cover property (@(posedge clock) disable iff (reset)
    !binary && read_flow && new_tx_data);

  // Activation for V-TXT-8, a_V_TXT_8_1.
  act_a_V_TXT_8_1: cover property (@(posedge clock) disable iff (reset)
    good_text_eol && write_command);

  // Activation for V-TXT-9, a_V_TXT_9_1.
  act_a_V_TXT_9_1: cover property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing);

  // Activation for V-TXT-10, a_V_TXT_10_1.
  act_a_V_TXT_10_1: cover property (@(posedge clock) disable iff (reset)
    intended_bad_line);

  // Activation for V-TXT-10, a_V_TXT_10_2.
  act_a_V_TXT_10_2: cover property (@(posedge clock) disable iff (reset)
    main_sm == MAIN_EOL && !(new_rx_data && eol));

  // Activation for V-TXT-11, a_V_TXT_11_1.
  act_a_V_TXT_11_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_EOL && eol);

  // Activation for V-BIN-1, a_V_BIN_1_1.
  act_a_V_BIN_1_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_IDLE && rx_data == 0);

  // Activation for V-BIN-1, a_V_BIN_1_2.
  act_a_V_BIN_1_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_BIN_ADRH);

  // Activation for V-BIN-1, a_V_BIN_1_3.
  act_a_V_BIN_1_3: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_BIN_ADRL);

  // Activation for V-BIN-2, a_V_BIN_2_1.
  act_a_V_BIN_2_1: cover property (@(posedge clock) disable iff (reset)
    options && valid_options);

  // Activation for V-BIN-3, a_V_BIN_3_1.
  act_a_V_BIN_3_1: cover property (@(posedge clock) disable iff (reset)
    bin_len);

  // Activation for V-BIN-3, a_V_BIN_3_3.
  act_a_V_BIN_3_3: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && xfer);

  // Activation for V-BIN-4, a_V_BIN_4_1.
  act_a_V_BIN_4_1: cover property (@(posedge clock) disable iff (reset)
    bin_len && bin_read_op);

  // Activation for V-BIN-4, a_V_BIN_4_2.
  act_a_V_BIN_4_2: cover property (@(posedge clock) disable iff (reset)
    read_next);

  // Activation for V-BIN-4, a_V_BIN_4_3.
  act_a_V_BIN_4_3: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && bus_count > 0 && tx_count < bus_count);

  // Activation for V-BIN-5, a_V_BIN_5_1.
  act_a_V_BIN_5_1: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && new_tx_data && tx_count < length_count);

  // Activation for V-BIN-6, a_V_BIN_6_1.
  act_a_V_BIN_6_1: cover property (@(posedge clock) disable iff (reset)
    bin_payload);

  // Activation for V-BIN-6, a_V_BIN_6_2.
  act_a_V_BIN_6_2: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && writing && int_write);

  // Activation for V-BIN-7, a_V_BIN_7_1.
  act_a_V_BIN_7_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && xfer);

  // Activation for V-BIN-8, a_V_BIN_8_1.
  act_a_V_BIN_8_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && hold_address && xfer);

  // Activation for V-BIN-9, a_V_BIN_9_1.
  act_a_V_BIN_9_1: cover property (@(posedge clock) disable iff (reset)
    binary && ref_state == EXECUTE && opcode == 0);

  // Activation for V-BIN-9, a_V_BIN_9_2.
  act_a_V_BIN_9_2: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 && !rx_data[0]);

  // Activation for V-BIN-9, a_V_BIN_9_3.
  act_a_V_BIN_9_3: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 && rx_data[0]);

  // Activation for V-TX-1, a_V_TX_1_1.
  act_a_V_TX_1_1: cover property (@(posedge clock) disable iff (reset)
    reset_history);

  // Activation for V-TX-1, a_V_TX_1_2.
  act_a_V_TX_1_2: cover property (@(posedge clock) disable iff (reset)
    tx_sm != TX_IDLE && !tx_end_p);

  // Activation for V-TX-3, a_V_TX_3_1.
  act_a_V_TX_3_1: cover property (@(posedge clock) disable iff (reset)
    new_tx_data);

  // Activation for V-TX-4, a_V_TX_4_1.
  act_a_V_TX_4_1: cover property (@(posedge clock) disable iff (reset)
    new_tx_data);

  // Activation for V-TX-4, a_V_TX_4_2.
  act_a_V_TX_4_2: cover property (@(posedge clock) disable iff (reset)
    new_tx_data && tx_busy);

  // Activation for V-E2E-1, a_V_E2E_1_1.
  act_a_V_E2E_1_1: cover property (@(posedge clock) disable iff (reset)
    good_text_eol && !write_command);

  // Activation for V-E2E-1, a_V_E2E_1_2.
  act_a_V_E2E_1_2: cover property (@(posedge clock) disable iff (reset)
    !binary && read_flow && xfer);

  // Activation for V-E2E-1, a_V_E2E_1_3.
  act_a_V_E2E_1_3: cover property (@(posedge clock) disable iff (reset)
    !binary && read_flow && new_tx_data);

  // Activation for V-E2E-2, a_V_E2E_2_1.
  act_a_V_E2E_2_1: cover property (@(posedge clock) disable iff (reset)
    good_text_eol && write_command);

  // Activation for V-E2E-2, a_V_E2E_2_2.
  act_a_V_E2E_2_2: cover property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing && xfer);

  // Activation for V-E2E-2, a_V_E2E_2_3.
  act_a_V_E2E_2_3: cover property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing);

  // Activation for V-E2E-3, a_V_E2E_3_1.
  act_a_V_E2E_3_1: cover property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1);

  // Activation for V-E2E-3, a_V_E2E_3_2.
  act_a_V_E2E_3_2: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && xfer);

  // Activation for V-E2E-3, a_V_E2E_3_3.
  act_a_V_E2E_3_3: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && new_tx_data);

  // Activation for V-E2E-4, a_V_E2E_4_1.
  act_a_V_E2E_4_1: cover property (@(posedge clock) disable iff (reset)
    last_write);

  // Activation for V-E2E-4, a_V_E2E_4_2.
  act_a_V_E2E_4_2: cover property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && xfer);

  // Activation for V-E2E-4, a_V_E2E_4_3.
  act_a_V_E2E_4_3: cover property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && new_tx_data);

  // Activation for V-CC-1, a_V_CC_1_1.
  act_a_V_CC_1_1: cover property (@(posedge clock) disable iff (reset)
    bin_payload && stalled && write_req);

  // Activation for V-CC-2, a_V_CC_2_1.
  act_a_V_CC_2_1: cover property (@(posedge clock) disable iff (reset)
    binary && reading && !hold_address && int_read && int_address == 16'hffff && bus_count + 9'd1 < length_count);

  // Activation for V-CC-3, a_V_CC_3_1.
  act_a_V_CC_3_1: cover property (@(posedge clock) disable iff (reset)
    binary && writing && !hold_address && int_write && int_address == 16'hffff && bus_count + 9'd1 < length_count);

  // Activation for V-CC-4, a_V_CC_4_1.
  act_a_V_CC_4_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && length_count == 256 && expected_address inside {16'h0,16'hff00} && xfer);

  // Activation for V-CC-5, a_V_CC_5_1.
  act_a_V_CC_5_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && length_count == 256 && expected_address == 16'hff80 && xfer);

  // Activation for V-CC-6, a_V_CC_6_1.
  act_a_V_CC_6_1: cover property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1 && rx_data == 0);

  // Activation for V-CC-6, a_V_CC_6_2.
  act_a_V_CC_6_2: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count == 256 && xfer);

  // Activation for V-CC-6, a_V_CC_6_3.
  act_a_V_CC_6_3: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count == 256 && new_tx_data);

  // Activation for V-CC-6, a_V_CC_6_4.
  act_a_V_CC_6_4: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count == 256 && tx_end_p && tx_count <= 256);

  // Activation for V-CC-7, a_V_CC_7_1.
  act_a_V_CC_7_1: cover property (@(posedge clock) disable iff (reset)
    last_write && length_count == 256);

  // Activation for V-CC-7, a_V_CC_7_2.
  act_a_V_CC_7_2: cover property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && length_count == 256 && xfer);

  // Activation for V-CC-7, a_V_CC_7_3.
  act_a_V_CC_7_3: cover property (@(posedge clock) disable iff (reset)
    payload_byte && length_count == 256);

  // Activation for V-CC-7, a_V_CC_7_4.
  act_a_V_CC_7_4: cover property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && length_count == 256 && new_tx_data);

  // Activation for V-CC-8, a_V_CC_8_1.
  act_a_V_CC_8_1: cover property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1 && rx_data inside {8'd1,8'd255});

  // Activation for V-CC-8, a_V_CC_8_2.
  act_a_V_CC_8_2: cover property (@(posedge clock) disable iff (reset)
    last_write && length_count inside {9'd1,9'd255});

  // Activation for V-CC-8, a_V_CC_8_3.
  act_a_V_CC_8_3: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && length_count inside {9'd1,9'd255} && xfer);

  // Activation for V-CC-9, a_V_CC_9_1.
  act_a_V_CC_9_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm inside {MAIN_WHITE2,MAIN_ADDR} && address_digits == 0);

  // Activation for V-CC-9, a_V_CC_9_2.
  act_a_V_CC_9_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_ADDR && address_digits inside {3'd1,3'd5});

  // Activation for V-CC-10, a_V_CC_10_1.
  act_a_V_CC_10_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm == MAIN_DATA && data_digits inside {3'd1,3'd3});

  // Activation for V-CC-10, a_V_CC_10_2.
  act_a_V_CC_10_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_WHITE1 && data_digits == 0);

  // Activation for V-CC-11, a_V_CC_11_1.
  act_a_V_CC_11_1: cover property (@(posedge clock) disable iff (reset)
    good_text_eol && !write_command && separator_count > 1);

  // Activation for V-CC-12, a_V_CC_12_1.
  act_a_V_CC_12_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm inside {MAIN_WHITE1,MAIN_WHITE2});

  // Activation for V-CC-12, a_V_CC_12_2.
  act_a_V_CC_12_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm inside {MAIN_IDLE,MAIN_ADDR});

  // Activation for V-CC-13, a_V_CC_13_1.
  act_a_V_CC_13_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion ##1 command_start);

  // Activation for V-CC-14, a_V_CC_14_1.
  act_a_V_CC_14_1: cover property (@(posedge clock) disable iff (reset)
    (checked_completion && !binary) ##1 (new_rx_data && rx_data == 8'h0a && main_sm == MAIN_IDLE));

  // Activation for V-CC-15, a_V_CC_15_1.
  act_a_V_CC_15_1: cover property (@(posedge clock) disable iff (reset)
    (stalled)[*2]);

  // Activation for V-CC-15, a_V_CC_15_2.
  act_a_V_CC_15_2: cover property (@(posedge clock) disable iff (reset)
    stalled);

  // Activation for V-CC-15, a_V_CC_15_3.
  act_a_V_CC_15_3: cover property (@(posedge clock) disable iff (reset)
    (stalled)[*2] ##1 (int_req && int_gnt));

  // Activation for V-CC-16, a_V_CC_16_1.
  act_a_V_CC_16_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && tx_busy && tx_sm != TX_IDLE);

  // Activation for V-CC-17, a_V_CC_17_1.
  act_a_V_CC_17_1: cover property (@(posedge clock) disable iff (reset)
    stalled && !binary && command_start);

  // Activation for V-CC-18, a_V_CC_18_1.
  act_a_V_CC_18_1: cover property (@(posedge clock) disable iff (reset)
    tx_busy);

  // Activation for V-CC-19, a_V_CC_19_1.
  act_a_V_CC_19_1: cover property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1);

  // Activation for V-CC-19, a_V_CC_19_2.
  act_a_V_CC_19_2: cover property (@(posedge clock) disable iff (reset)
    read_next);

  // Activation for V-CC-19, a_V_CC_19_3.
  act_a_V_CC_19_3: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && bus_count != 0 && tx_count < bus_count);

  // Activation for V-CC-20, a_V_CC_20_1.
  act_a_V_CC_20_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && reading && new_rx_data && tx_busy);

  // Activation for V-CC-21, a_V_CC_21_1.
  act_a_V_CC_21_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && writing && hold_address && request_ack ##[1:$] (checked_completion && binary && reading && !hold_address && !request_ack) ##[1:$] (checked_completion && !binary && reading) ##[1:$] (checked_completion && !binary && writing));

  // Activation for V-CC-21, a_V_CC_21_2.
  act_a_V_CC_21_2: cover property (@(posedge clock) disable iff (reset)
    options && valid_options);

  // Activation for V-CC-22, a_V_CC_22_1.
  act_a_V_CC_22_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse && rx_data == 0);

  // Activation for V-CC-23, a_V_CC_23_1.
  act_a_V_CC_23_1: cover property (@(posedge clock)
    (reset_activity && !reset) ##1 reset);

  // Activation for V-CC-24, a_V_CC_24_1.
  act_a_V_CC_24_1: cover property (@(posedge clock) disable iff (reset)
    req_start && int_gnt);

  // Activation for V-CC-25, a_V_CC_25_1.
  act_a_V_CC_25_1: cover property (@(posedge clock) disable iff (reset)
    bin_payload && int_gnt && write_req);

  // Activation for V-CC-25, a_V_CC_25_2.
  act_a_V_CC_25_2: cover property (@(posedge clock) disable iff (reset)
    read_next && int_gnt && read_req);

  // Activation for V-CC-26, a_V_CC_26_1.
  act_a_V_CC_26_1: cover property (@(posedge clock) disable iff (reset)
    bin_payload && bin_last_byte && send_stat_flag && !int_gnt);

  // Activation for V-CC-27, a_V_CC_27_1.
  act_a_V_CC_27_1: cover property (@(posedge clock) disable iff (reset)
    intended_bad_line);

  // Activation for V-CC-27, a_V_CC_27_2.
  act_a_V_CC_27_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_EOL && eol);

  // Activation for V-CC-28, a_V_CC_28_1.
  act_a_V_CC_28_1: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 3);

  // Activation for V-CC-28, a_V_CC_28_2.
  act_a_V_CC_28_2: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 3);

  // Activation for V-CC-29, a_V_CC_29_1.
  act_a_V_CC_29_1: cover property (@(posedge clock) disable iff (reset)
    int_gnt && !read_req && !write_req && !int_req);

  // Activation for V-CC-30, a_V_CC_30_1.
  act_a_V_CC_30_1: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0);

  // Activation for V-CC-31, a_V_CC_31_1.
  act_a_V_CC_31_1: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] != 3 && {rx_data[7:6],rx_data[3:2]} != 0);

  // Activation for V-CC-32, a_V_CC_32_1.
  act_a_V_CC_32_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && hold_address && xfer);

  // Activation for V-CC-33, a_V_CC_33_1.
  act_a_V_CC_33_1: cover property (@(posedge clock) disable iff (reset)
    !binary && reading && read_flow && new_tx_data && expected_read inside {8'h00,8'h09,8'h9a,8'haf,8'hff});

  // Activation for V-CC-34, a_V_CC_34_1.
  act_a_V_CC_34_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse);

  // Activation for V-CC-34, a_V_CC_34_2.
  act_a_V_CC_34_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse && rx_data inside {8'h2f,8'h3a,8'h40,8'h47,8'h60,8'h67});

  // Plan COV-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_read, int_rd_data, tx_data, new_tx_data, tx_end_p, tx_sm.
  // Intent: A complete text READ command (both R and r) parses the address, completes the bus read handshake (int_req, int_gnt, int_read), samples int_rd_data, transmits all four TX response bytes (high hex ASCII, low hex ASCII, CR, LF) stepped by tx_end_p, and returns to IDLE.
  c_COV_1_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && text_style_matches && lower_case_command);

  // Plan COV-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_read, int_rd_data, tx_data, new_tx_data, tx_end_p, tx_sm.
  // Intent: A complete text READ command (both R and r) parses the address, completes the bus read handshake (int_req, int_gnt, int_read), samples int_rd_data, transmits all four TX response bytes (high hex ASCII, low hex ASCII, CR, LF) stepped by tx_end_p, and returns to IDLE.
  c_COV_1_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && text_style_matches && !lower_case_command);

  // Plan COV-2. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_write, int_address, int_wr_data, new_tx_data.
  // Intent: A complete text WRITE command (both W and w, with both space 0x20 and tab 0x09 delimiters and both CR 0x0D and LF 0x0A EOLs) parses data and address, completes the bus write handshake (int_req, int_gnt, int_write), emits no TX byte, and returns to IDLE.
  c_COV_2_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && writing && text_style_matches && lower_case_command);

  // Plan COV-2. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_write, int_address, int_wr_data, new_tx_data.
  // Intent: A complete text WRITE command (both W and w, with both space 0x20 and tab 0x09 delimiters and both CR 0x0D and LF 0x0A EOLs) parses data and address, completes the bus write handshake (int_req, int_gnt, int_write), emits no TX byte, and returns to IDLE.
  c_COV_2_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && writing && text_style_matches && !lower_case_command);

  // Plan COV-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary NOP command completes with ACK disabled (no TX byte) and with ACK enabled (transmitting 0x5A on tx_data/new_tx_data), with no bus transaction issued.
  c_COV_3_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 0 && request_ack);

  // Plan COV-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary NOP command completes with ACK disabled (no TX byte) and with ACK enabled (transmitting 0x5A on tx_data/new_tx_data), with no bus transaction issued.
  c_COV_3_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 0 && !request_ack);

  // Plan COV-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_read, int_address, tx_data, new_tx_data.
  // Intent: A multi-byte binary READ command with auto-increment enabled completes all bus reads and raw binary TX bytes, both with ACK disabled and with ACK enabled (trailing 0x5A).
  c_COV_4_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && reading && !hold_address && length_count > 1 && request_ack);

  // Plan COV-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_read, int_address, tx_data, new_tx_data.
  // Intent: A multi-byte binary READ command with auto-increment enabled completes all bus reads and raw binary TX bytes, both with ACK disabled and with ACK enabled (trailing 0x5A).
  c_COV_4_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && reading && !hold_address && length_count > 1 && !request_ack);

  // Plan COV-5. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_write, int_address, int_wr_data, tx_data, new_tx_data.
  // Intent: A multi-byte binary WRITE command with auto-increment enabled completes all payload bus writes at incrementing addresses, both with ACK disabled and with ACK enabled (trailing 0x5A).
  c_COV_5_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && writing && !hold_address && length_count > 1 && request_ack);

  // Plan COV-5. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_write, int_address, int_wr_data, tx_data, new_tx_data.
  // Intent: A multi-byte binary WRITE command with auto-increment enabled completes all payload bus writes at incrementing addresses, both with ACK disabled and with ACK enabled (trailing 0x5A).
  c_COV_5_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && writing && !hold_address && length_count > 1 && !request_ack);

  // Plan COV-6. Corner cases none.
  // Referenced plan signals: int_gnt, int_req, int_read, int_write.
  // Intent: With int_gnt tied high continuously, both a read transaction and a write transaction complete immediately on the internal bus.
  c_COV_6_1: cover property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT && int_read ##[1:$] (IMMEDIATE_GRANT && int_write));

  // Plan COV-7. Corner cases none.
  // Referenced plan signals: main_sm, tx_sm, tx_end_p, new_tx_data.
  // Intent: Parser state machine main_sm reaches IDLE, text whitespace/data/address parsing, end-of-line wait state, and binary command byte, address bytes, length, and data stream phases, and tx_sm progresses through all TX response and ACK phases.
  c_COV_7_1: cover property (@(posedge clock) disable iff (reset)
    (&states_seen) ##[1:$] (tx_sm == TX_HI_NIB) ##[1:$] (tx_sm == TX_LO_NIB) ##[1:$] (tx_sm == TX_CHAR_CR) ##[1:$] (tx_sm == TX_CHAR_LF) ##[1:$] (binary && request_ack && new_tx_data && tx_data == 8'h5a));

  // Plan COV-8. Corner cases CC-1.
  // Referenced plan signals: write_req, int_req, int_gnt, rx_data, new_rx_data, data_param.
  // Intent: During a binary WRITE, write_req and int_req are asserted with int_gnt = 0 when the next payload byte arrives on rx_data/new_rx_data.
  c_COV_8_1: cover property (@(posedge clock) disable iff (reset)
    bin_payload && stalled && write_req);

  // Plan COV-9. Corner cases CC-2.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, int_read, int_gnt.
  // Intent: A binary READ with auto-increment enabled starts at int_address = 0xFFFF with length >= 2, grants the first read, and requests the second read.
  c_COV_9_1: cover property (@(posedge clock) disable iff (reset)
    (binary && reading && !hold_address && bus_count == 0 && int_read && int_address == 16'hffff && length_count > 1) ##[1:$] (binary && reading && read_req && bus_count == 1));

  // Plan COV-10. Corner cases CC-3.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, int_write, int_gnt.
  // Intent: A binary WRITE with auto-increment enabled starts at int_address = 0xFFFF with length >= 2, grants the first write, and requests the second write.
  c_COV_10_1: cover property (@(posedge clock) disable iff (reset)
    (binary && writing && !hold_address && bus_count == 0 && int_write && int_address == 16'hffff && length_count > 1) ##[1:$] (binary && writing && write_req && bus_count == 1));

  // Plan COV-11. Corner cases CC-4.
  // Referenced plan signals: int_address, addr_param, bin_byte_count, bin_last_byte, int_read, int_write.
  // Intent: A 256-byte (length = 0) binary READ or WRITE with auto-increment enabled runs through the full 8-bit bin_byte_count range starting at 0x0000, 0xFF00 (ending at 0xFFFF), and 0xFF80 (crossing 0xFFFF).
  c_COV_11_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && !hold_address && length_count == 256 && expected_address == 16'h0);

  // Plan COV-11. Corner cases CC-4.
  // Referenced plan signals: int_address, addr_param, bin_byte_count, bin_last_byte, int_read, int_write.
  // Intent: A 256-byte (length = 0) binary READ or WRITE with auto-increment enabled runs through the full 8-bit bin_byte_count range starting at 0x0000, 0xFF00 (ending at 0xFFFF), and 0xFF80 (crossing 0xFFFF).
  c_COV_11_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && !hold_address && length_count == 256 && expected_address == 16'hff00);

  // Plan COV-11. Corner cases CC-4.
  // Referenced plan signals: int_address, addr_param, bin_byte_count, bin_last_byte, int_read, int_write.
  // Intent: A 256-byte (length = 0) binary READ or WRITE with auto-increment enabled runs through the full 8-bit bin_byte_count range starting at 0x0000, 0xFF00 (ending at 0xFFFF), and 0xFF80 (crossing 0xFFFF).
  c_COV_11_3: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && !hold_address && length_count == 256 && expected_address == 16'hff80);

  // Plan COV-12. Corner cases CC-5.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_read, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary READ command with length = 0 completes all 256 bus reads and raw TX bytes reaching bin_last_byte, both with ACK disabled and with ACK enabled (0x5A).
  c_COV_12_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && reading && length_count == 256 && request_ack);

  // Plan COV-12. Corner cases CC-5.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_read, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary READ command with length = 0 completes all 256 bus reads and raw TX bytes reaching bin_last_byte, both with ACK disabled and with ACK enabled (0x5A).
  c_COV_12_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && reading && length_count == 256 && !request_ack);

  // Plan COV-13. Corner cases CC-6.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary WRITE command with length = 0 completes all 256 payload bus writes reaching bin_last_byte, both with ACK disabled and with ACK enabled (0x5A).
  c_COV_13_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && writing && length_count == 256 && request_ack);

  // Plan COV-13. Corner cases CC-6.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary WRITE command with length = 0 completes all 256 payload bus writes reaching bin_last_byte, both with ACK disabled and with ACK enabled (0x5A).
  c_COV_13_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && writing && length_count == 256 && !request_ack);

  // Plan COV-14. Corner cases CC-7.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: Binary READ and binary WRITE commands execute at minimum length = 1 and maximum non-zero length = 255 (0xFF), reaching bin_last_byte with and without ACK.
  c_COV_14_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && length_count == 1 && request_ack);

  // Plan COV-14. Corner cases CC-7.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: Binary READ and binary WRITE commands execute at minimum length = 1 and maximum non-zero length = 255 (0xFF), reaching bin_last_byte with and without ACK.
  c_COV_14_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && length_count == 1 && !request_ack);

  // Plan COV-14. Corner cases CC-7.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: Binary READ and binary WRITE commands execute at minimum length = 1 and maximum non-zero length = 255 (0xFF), reaching bin_last_byte with and without ACK.
  c_COV_14_3: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && length_count == 255 && request_ack);

  // Plan COV-14. Corner cases CC-7.
  // Referenced plan signals: bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: Binary READ and binary WRITE commands execute at minimum length = 1 and maximum non-zero length = 255 (0xFF), reaching bin_last_byte with and without ACK.
  c_COV_14_4: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && length_count == 255 && !request_ack);

  // Plan COV-15. Corner cases CC-8.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, int_address, main_sm.
  // Intent: Text READ and WRITE commands supply 0, 1, 4, and 5 hex digits in the address field (addr_param) before CR or LF.
  c_COV_15_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_WHITE2 && address_digits == 0);

  // Plan COV-15. Corner cases CC-8.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, int_address, main_sm.
  // Intent: Text READ and WRITE commands supply 0, 1, 4, and 5 hex digits in the address field (addr_param) before CR or LF.
  c_COV_15_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_ADDR && address_digits == 1);

  // Plan COV-15. Corner cases CC-8.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, int_address, main_sm.
  // Intent: Text READ and WRITE commands supply 0, 1, 4, and 5 hex digits in the address field (addr_param) before CR or LF.
  c_COV_15_3: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_ADDR && address_digits == 4);

  // Plan COV-15. Corner cases CC-8.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, int_address, main_sm.
  // Intent: Text READ and WRITE commands supply 0, 1, 4, and 5 hex digits in the address field (addr_param) before CR or LF.
  c_COV_15_4: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_ADDR && address_digits == 5);

  // Plan COV-16. Corner cases CC-9.
  // Referenced plan signals: rx_data, new_rx_data, data_param, int_wr_data, main_sm.
  // Intent: Text WRITE commands supply 0, 1, 2, and 3 hex digits in the data byte field (data_param).
  c_COV_16_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_WHITE1 && data_digits == 0);

  // Plan COV-16. Corner cases CC-9.
  // Referenced plan signals: rx_data, new_rx_data, data_param, int_wr_data, main_sm.
  // Intent: Text WRITE commands supply 0, 1, 2, and 3 hex digits in the data byte field (data_param).
  c_COV_16_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm == MAIN_DATA && data_digits == 1);

  // Plan COV-16. Corner cases CC-9.
  // Referenced plan signals: rx_data, new_rx_data, data_param, int_wr_data, main_sm.
  // Intent: Text WRITE commands supply 0, 1, 2, and 3 hex digits in the data byte field (data_param).
  c_COV_16_3: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm == MAIN_DATA && data_digits == 2);

  // Plan COV-16. Corner cases CC-9.
  // Referenced plan signals: rx_data, new_rx_data, data_param, int_wr_data, main_sm.
  // Intent: Text WRITE commands supply 0, 1, 2, and 3 hex digits in the data byte field (data_param).
  c_COV_16_4: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm == MAIN_DATA && data_digits == 3);

  // Plan COV-17. Corner cases CC-10.
  // Referenced plan signals: rx_data, new_rx_data, main_sm.
  // Intent: Text READ and WRITE commands contain multiple consecutive space (0x20) and tab (0x09) characters in delimiter fields and trailing whitespace before CR/LF.
  c_COV_17_1: cover property (@(posedge clock) disable iff (reset)
    (new_rx_data && ws && main_sm inside {MAIN_WHITE1,MAIN_WHITE2}) ##1 (!new_rx_data)[*0:$] ##1 (new_rx_data && ws));

  // Plan COV-17. Corner cases CC-10.
  // Referenced plan signals: rx_data, new_rx_data, main_sm.
  // Intent: Text READ and WRITE commands contain multiple consecutive space (0x20) and tab (0x09) characters in delimiter fields and trailing whitespace before CR/LF.
  c_COV_17_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm == MAIN_ADDR);

  // Plan COV-18. Corner cases CC-11.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: Two commands arrive back-to-back with zero idle cycles between them for same-kind pairs and mixed text/binary pairs including binary NOP followed by binary READ/WRITE.
  c_COV_18_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary ##1 (command_start && rx_data != 0));

  // Plan COV-18. Corner cases CC-11.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: Two commands arrive back-to-back with zero idle cycles between them for same-kind pairs and mixed text/binary pairs including binary NOP followed by binary READ/WRITE.
  c_COV_18_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary ##1 (command_start && rx_data == 0));

  // Plan COV-18. Corner cases CC-11.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: Two commands arrive back-to-back with zero idle cycles between them for same-kind pairs and mixed text/binary pairs including binary NOP followed by binary READ/WRITE.
  c_COV_18_3: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary ##1 (command_start && rx_data != 0));

  // Plan COV-18. Corner cases CC-11.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: Two commands arrive back-to-back with zero idle cycles between them for same-kind pairs and mixed text/binary pairs including binary NOP followed by binary READ/WRITE.
  c_COV_18_4: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary ##1 (command_start && rx_data == 0));

  // Plan COV-19. Corner cases CC-12.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req.
  // Intent: A valid text READ or WRITE command ends with CR (0x0D) immediately followed by LF (0x0A) and then another valid text or binary command.
  c_COV_19_1: cover property (@(posedge clock) disable iff (reset)
    (good_text_eol && rx_data == 8'h0d) ##1 (!new_rx_data)[*0:$] ##1 (new_rx_data && rx_data == 8'h0a) ##[1:$] command_start);

  // Plan COV-20. Corner cases CC-13.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write.
  // Intent: int_req remains asserted while int_gnt stays low for multiple clock cycles before int_gnt asserts and triggers int_read or int_write.
  c_COV_20_1: cover property (@(posedge clock) disable iff (reset)
    stalled[*2] ##1 (int_req && int_gnt) ##1 xfer);

  // Plan COV-21. Corner cases CC-14.
  // Referenced plan signals: rx_data, new_rx_data, tx_busy, tx_sm, main_sm, new_tx_data.
  // Intent: New RX bytes arrive via new_rx_data while tx_sm is actively transmitting a text read response, binary read response, or 0x5A ACK byte (tx_busy = 1).
  c_COV_21_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && tx_busy && tx_sm != TX_IDLE);

  // Plan COV-21. Corner cases CC-14.
  // Referenced plan signals: rx_data, new_rx_data, tx_busy, tx_sm, main_sm, new_tx_data.
  // Intent: New RX bytes arrive via new_rx_data while tx_sm is actively transmitting a text read response, binary read response, or 0x5A ACK byte (tx_busy = 1).
  c_COV_21_2: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && tx_busy && binary && reading && pending_xfer);

  // Plan COV-21. Corner cases CC-14.
  // Referenced plan signals: rx_data, new_rx_data, tx_busy, tx_sm, main_sm, new_tx_data.
  // Intent: New RX bytes arrive via new_rx_data while tx_sm is actively transmitting a text read response, binary read response, or 0x5A ACK byte (tx_busy = 1).
  c_COV_21_3: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && tx_busy && binary && request_ack && tx_count == expected_tx_count);

  // Plan COV-22. Corner cases CC-15.
  // Referenced plan signals: rx_data, new_rx_data, int_req, int_gnt, read_req, write_req, addr_param, data_param.
  // Intent: A new text or binary command starts arriving on rx_data/new_rx_data while a previous text bus request is still pending (int_req = 1, int_gnt = 0).
  c_COV_22_1: cover property (@(posedge clock) disable iff (reset)
    stalled && !binary && command_start);

  // Plan COV-23. Corner cases CC-16.
  // Referenced plan signals: tx_busy, tx_end_p, new_tx_data, tx_data, tx_sm.
  // Intent: tx_busy is already high when uart_parser finishes a read or ACK-enabled command and needs to transmit the first response byte or 0x5A ACK byte.
  c_COV_23_1: cover property (@(posedge clock) disable iff (reset)
    tx_busy && read_done_s && tx_sm == TX_IDLE);

  // Plan COV-23. Corner cases CC-16.
  // Referenced plan signals: tx_busy, tx_end_p, new_tx_data, tx_data, tx_sm.
  // Intent: tx_busy is already high when uart_parser finishes a read or ACK-enabled command and needs to transmit the first response byte or 0x5A ACK byte.
  c_COV_23_2: cover property (@(posedge clock) disable iff (reset)
    tx_busy && options && rx_data[5:4] == 0 && rx_data[0]);

  // Plan COV-24. Corner cases CC-17.
  // Referenced plan signals: int_req, int_gnt, int_read, tx_data, new_tx_data, tx_busy, tx_end_p, rx_data, new_rx_data.
  // Intent: During a multi-byte binary READ, UART TX serialization of read bytes alternates with bus read requests/grants while unrelated RX bytes arrive concurrently via new_rx_data.
  c_COV_24_1: cover property (@(posedge clock) disable iff (reset)
    (binary && read_flow && int_read) ##[1:$] (new_tx_data && tx_count < length_count) ##[1:$] (tx_busy && new_rx_data) ##[1:$] read_next ##[1:$] int_read);

  // Plan COV-25. Corner cases CC-18.
  // Referenced plan signals: main_sm, addr_auto_inc, send_stat_flag, int_address, tx_data, new_tx_data.
  // Intent: Consecutive commands switch from binary WRITE (auto-inc disabled, ACK enabled) to binary READ (auto-inc enabled, ACK disabled) to text READ to text WRITE.
  c_COV_25_1: cover property (@(posedge clock) disable iff (reset)
    (checked_completion && binary && writing && hold_address && request_ack) ##[1:$] (checked_completion && binary && reading && !hold_address && !request_ack) ##[1:$] (checked_completion && !binary && reading) ##[1:$] (checked_completion && !binary && writing));

  // Plan COV-26. Corner cases CC-19.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req.
  // Intent: A 0x00 byte arrives while main_sm is in the middle of an active text READ or WRITE command (not in IDLE), followed by CR or LF and a subsequent valid command.
  c_COV_26_1: cover property (@(posedge clock) disable iff (reset)
    (new_rx_data && text_parse && rx_data == 0) ##1 (main_sm == MAIN_EOL) ##[1:$] (new_rx_data && main_sm == MAIN_EOL && eol) ##[1:$] command_start);

  // Plan COV-27. Corner cases CC-20.
  // Referenced plan signals: reset, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data, bin_byte_count.
  // Intent: Asynchronous active-high reset asserts mid-text parse, mid-binary reception, while int_req waits for int_gnt, on the int_read strobe cycle, and mid-TX transmission, followed by normal command execution after reset release.
  c_COV_27_1: cover property (@(posedge clock)
    (text_parse && !reset) ##1 reset ##[1:$] (!reset && checked_completion));

  // Plan COV-27. Corner cases CC-20.
  // Referenced plan signals: reset, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data, bin_byte_count.
  // Intent: Asynchronous active-high reset asserts mid-text parse, mid-binary reception, while int_req waits for int_gnt, on the int_read strobe cycle, and mid-TX transmission, followed by normal command execution after reset release.
  c_COV_27_2: cover property (@(posedge clock)
    (bin_write_op && !reset) ##1 reset ##[1:$] (!reset && checked_completion));

  // Plan COV-27. Corner cases CC-20.
  // Referenced plan signals: reset, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data, bin_byte_count.
  // Intent: Asynchronous active-high reset asserts mid-text parse, mid-binary reception, while int_req waits for int_gnt, on the int_read strobe cycle, and mid-TX transmission, followed by normal command execution after reset release.
  c_COV_27_3: cover property (@(posedge clock)
    (stalled && !reset) ##1 reset ##[1:$] (!reset && checked_completion));

  // Plan COV-27. Corner cases CC-20.
  // Referenced plan signals: reset, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data, bin_byte_count.
  // Intent: Asynchronous active-high reset asserts mid-text parse, mid-binary reception, while int_req waits for int_gnt, on the int_read strobe cycle, and mid-TX transmission, followed by normal command execution after reset release.
  c_COV_27_4: cover property (@(posedge clock)
    (int_read && !reset) ##1 reset ##[1:$] (!reset && checked_completion));

  // Plan COV-27. Corner cases CC-20.
  // Referenced plan signals: reset, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data, bin_byte_count.
  // Intent: Asynchronous active-high reset asserts mid-text parse, mid-binary reception, while int_req waits for int_gnt, on the int_read strobe cycle, and mid-TX transmission, followed by normal command execution after reset release.
  c_COV_27_5: cover property (@(posedge clock)
    (tx_busy && !reset) ##1 reset ##[1:$] (!reset && checked_completion));

  // Plan COV-28. Corner cases CC-21.
  // Referenced plan signals: int_gnt, int_req, int_read, int_write, new_rx_data, read_req, write_req.
  // Intent: int_gnt is already asserted on the exact clock cycle a bus read or write request is generated by text EOL, binary READ length byte, or binary WRITE payload byte.
  c_COV_28_1: cover property (@(posedge clock) disable iff (reset)
    int_gnt && good_text_eol);

  // Plan COV-28. Corner cases CC-21.
  // Referenced plan signals: int_gnt, int_req, int_read, int_write, new_rx_data, read_req, write_req.
  // Intent: int_gnt is already asserted on the exact clock cycle a bus read or write request is generated by text EOL, binary READ length byte, or binary WRITE payload byte.
  c_COV_28_2: cover property (@(posedge clock) disable iff (reset)
    int_gnt && bin_len && bin_read_op);

  // Plan COV-28. Corner cases CC-21.
  // Referenced plan signals: int_gnt, int_req, int_read, int_write, new_rx_data, read_req, write_req.
  // Intent: int_gnt is already asserted on the exact clock cycle a bus read or write request is generated by text EOL, binary READ length byte, or binary WRITE payload byte.
  c_COV_28_3: cover property (@(posedge clock) disable iff (reset)
    int_gnt && bin_payload);

  // Plan COV-29. Corner cases CC-22.
  // Referenced plan signals: int_gnt, new_rx_data, tx_busy, tx_end_p, int_write, int_read, int_req.
  // Intent: int_gnt asserts on the exact same clock cycle as new_rx_data (next binary WRITE payload byte) and on the exact same clock cycle as tx_end_p (binary READ).
  c_COV_29_1: cover property (@(posedge clock) disable iff (reset)
    int_gnt && bin_payload && write_req);

  // Plan COV-29. Corner cases CC-22.
  // Referenced plan signals: int_gnt, new_rx_data, tx_busy, tx_end_p, int_write, int_read, int_req.
  // Intent: int_gnt asserts on the exact same clock cycle as new_rx_data (next binary WRITE payload byte) and on the exact same clock cycle as tx_end_p (binary READ).
  c_COV_29_2: cover property (@(posedge clock) disable iff (reset)
    int_gnt && read_next && read_req);

  // Plan COV-30. Corner cases CC-23.
  // Referenced plan signals: rx_data, new_rx_data, int_req, int_gnt, int_write, tx_data, new_tx_data, send_stat_flag, bin_last_byte.
  // Intent: In an ACK-enabled binary WRITE, the final payload byte (bin_last_byte) is received while int_gnt is 0, followed later by int_gnt assertion and 0x5A transmission.
  c_COV_30_1: cover property (@(posedge clock) disable iff (reset)
    (bin_payload && bin_last_byte && send_stat_flag && !int_gnt) ##[1:$] (int_gnt && write_req) ##[0:$] (new_tx_data && tx_data == 8'h5a));

  // Plan COV-31. Corner cases CC-24.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write.
  // Intent: An illegal character or invalid syntax occurs in text mode (in IDLE, whitespace, data, and address fields), followed by extra garbage characters, CR or LF recovery, and a subsequent valid text or binary command.
  c_COV_31_1: cover property (@(posedge clock) disable iff (reset)
    bad_recovery);

  // Plan COV-32. Corner cases CC-25.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, new_tx_data.
  // Intent: A binary command frame is received with undefined Byte 2 command type bits [5:4] = 11, followed by a subsequent normal command.
  c_COV_32_1: cover property (@(posedge clock) disable iff (reset)
    (options && rx_data[5:4] == 3) ##[1:$] (!bin_read_op && !bin_write_op && command_start));

  // Plan COV-33. Corner cases CC-26.
  // Referenced plan signals: int_gnt, int_req, read_req, write_req, int_read, int_write.
  // Intent: int_gnt asserts spuriously while int_req, read_req, and write_req are all deasserted.
  c_COV_33_1: cover property (@(posedge clock) disable iff (reset)
    int_gnt && !int_req && !read_req && !write_req);

  // Plan COV-34. Corner cases CC-27.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary NOP command (Byte 2 bits [5:4] = 00) is received with non-zero address bytes and non-zero length byte, both with ACK enabled and ACK disabled.
  c_COV_34_1: cover property (@(posedge clock) disable iff (reset)
    (options && rx_data[5:4] == 0 && rx_data[0]) ##[1:$] (new_rx_data && rx_data != 0)[->3]);

  // Plan COV-34. Corner cases CC-27.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, tx_data, new_tx_data, send_stat_flag.
  // Intent: A binary NOP command (Byte 2 bits [5:4] = 00) is received with non-zero address bytes and non-zero length byte, both with ACK enabled and ACK disabled.
  c_COV_34_2: cover property (@(posedge clock) disable iff (reset)
    (options && rx_data[5:4] == 0 && !rx_data[0]) ##[1:$] (new_rx_data && rx_data != 0)[->3]);

  // Plan COV-35. Corner cases CC-28.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag.
  // Intent: A binary NOP, READ, or WRITE command is received with non-zero unused Byte 2 bits [7:6] and [3:2].
  c_COV_35_1: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 && {rx_data[7:6],rx_data[3:2]} != 0);

  // Plan COV-35. Corner cases CC-28.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag.
  // Intent: A binary NOP, READ, or WRITE command is received with non-zero unused Byte 2 bits [7:6] and [3:2].
  c_COV_35_2: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 1 && {rx_data[7:6],rx_data[3:2]} != 0);

  // Plan COV-35. Corner cases CC-28.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_auto_inc, send_stat_flag.
  // Intent: A binary NOP, READ, or WRITE command is received with non-zero unused Byte 2 bits [7:6] and [3:2].
  c_COV_35_3: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 2 && {rx_data[7:6],rx_data[3:2]} != 0);

  // Plan COV-36. Corner cases CC-29.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, bin_byte_count, int_read, int_write.
  // Intent: Multi-byte binary READ and WRITE commands (length = 2..255 and length = 0 for 256 bytes) complete with auto-increment disabled (Byte 2 bit [1] = 1) targeting the same int_address.
  c_COV_36_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && hold_address && length_count > 1 && reading);

  // Plan COV-36. Corner cases CC-29.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, bin_byte_count, int_read, int_write.
  // Intent: Multi-byte binary READ and WRITE commands (length = 2..255 and length = 0 for 256 bytes) complete with auto-increment disabled (Byte 2 bit [1] = 1) targeting the same int_address.
  c_COV_36_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && hold_address && length_count > 1 && writing);

  // Plan COV-37. Corner cases CC-30.
  // Referenced plan signals: int_rd_data, tx_nibble, tx_char, tx_data, new_tx_data.
  // Intent: Text READ commands return int_rd_data boundary values 0x00, 0x09, 0x9A, 0xAF, and 0xFF and transmit the corresponding uppercase ASCII hex pairs plus CR and LF.
  c_COV_37_1: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && expected_read == 8'h00);

  // Plan COV-37. Corner cases CC-30.
  // Referenced plan signals: int_rd_data, tx_nibble, tx_char, tx_data, new_tx_data.
  // Intent: Text READ commands return int_rd_data boundary values 0x00, 0x09, 0x9A, 0xAF, and 0xFF and transmit the corresponding uppercase ASCII hex pairs plus CR and LF.
  c_COV_37_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && expected_read == 8'h09);

  // Plan COV-37. Corner cases CC-30.
  // Referenced plan signals: int_rd_data, tx_nibble, tx_char, tx_data, new_tx_data.
  // Intent: Text READ commands return int_rd_data boundary values 0x00, 0x09, 0x9A, 0xAF, and 0xFF and transmit the corresponding uppercase ASCII hex pairs plus CR and LF.
  c_COV_37_3: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && expected_read == 8'h9a);

  // Plan COV-37. Corner cases CC-30.
  // Referenced plan signals: int_rd_data, tx_nibble, tx_char, tx_data, new_tx_data.
  // Intent: Text READ commands return int_rd_data boundary values 0x00, 0x09, 0x9A, 0xAF, and 0xFF and transmit the corresponding uppercase ASCII hex pairs plus CR and LF.
  c_COV_37_4: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && expected_read == 8'haf);

  // Plan COV-37. Corner cases CC-30.
  // Referenced plan signals: int_rd_data, tx_nibble, tx_char, tx_data, new_tx_data.
  // Intent: Text READ commands return int_rd_data boundary values 0x00, 0x09, 0x9A, 0xAF, and 0xFF and transmit the corresponding uppercase ASCII hex pairs plus CR and LF.
  c_COV_37_5: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && expected_read == 8'hff);

  // Plan COV-38. Corner cases CC-31.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, addr_param, data_param, main_sm.
  // Intent: Text READ and WRITE commands exercise R, r, W, w, mixed-case hex digits (0-9, A-F, a-f), and immediately adjacent non-hex ASCII codes (0x2F, 0x3A, 0x40, 0x47, 0x60, 0x67).
  c_COV_38_1: cover property (@(posedge clock) disable iff (reset)
    command_start && read_letter);

  // Plan COV-38. Corner cases CC-31.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, addr_param, data_param, main_sm.
  // Intent: Text READ and WRITE commands exercise R, r, W, w, mixed-case hex digits (0-9, A-F, a-f), and immediately adjacent non-hex ASCII codes (0x2F, 0x3A, 0x40, 0x47, 0x60, 0x67).
  c_COV_38_2: cover property (@(posedge clock) disable iff (reset)
    command_start && write_letter);

  // Plan COV-38. Corner cases CC-31.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, addr_param, data_param, main_sm.
  // Intent: Text READ and WRITE commands exercise R, r, W, w, mixed-case hex digits (0-9, A-F, a-f), and immediately adjacent non-hex ASCII codes (0x2F, 0x3A, 0x40, 0x47, 0x60, 0x67).
  c_COV_38_3: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse && rx_data inside {8'h2f,8'h3a,8'h40,8'h47,8'h60,8'h67});

  // Activation for NL-13, a_NL_13_1.
  act_a_NL_13_1: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !options);

  // Plan NL-43. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_param, addr_auto_inc, int_address, int_req, int_gnt, int_read, int_write.
  // Intent: [cover] in uart_parser, that a valid text read command, a valid text write command, and a multi-byte auto-incrementing binary READ or WRITE command each parse their address into addr_param and complete granted bus transfers on int_address with int_gnt asserted happens. Signals: rx_data, new_rx_data, main_sm, addr_param, addr_auto_inc, int_address, int_req, int_gnt, int_read, int_write. Source: spec 4.2.1, 4.2.2, 4.3, 5.2. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  c_NL_43_1: cover property (@(posedge clock) disable iff (reset)
    (checked_completion && !binary && reading) ##[1:$] (checked_completion && !binary && writing) ##[1:$] (checked_completion && binary && !hold_address && length_count > 1));

  // Activation for NL-59, a_NL_59_1.
  act_a_NL_59_1: cover property (@(posedge clock) disable iff (reset)
    nop_start);

  // Activation for NL-59, a_NL_59_2.
  act_a_NL_59_2: cover property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte));

  // Activation for NL-83, a_NL_83_1.
  act_a_NL_83_1: cover property (@(posedge clock) disable iff (reset)
    rx_data inside {[8'h41:8'h46],[8'h61:8'h66]});

  // Activation for NL-84, a_NL_84_1.
  act_a_NL_84_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm inside {MAIN_BIN_CMD,MAIN_BIN_ADRH,MAIN_BIN_ADRL,MAIN_BIN_LEN,MAIN_BIN_DATA});

  // Activation for NL-85, a_NL_85_1.
  act_a_NL_85_1: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm inside {MAIN_DATA,MAIN_ADDR} && !hex_byte && !ws && !eol);

  // Plan NL-87. Corner cases none.
  // Referenced plan signals: main_sm, new_rx_data, rx_data, data_in_hex_range, data_nibble, addr_param, data_param, read_req, write_req.
  // Intent: [cover] in uart_parser, that boundary ASCII hex digits ('0' 0x30, '9' 0x39, 'A' 0x41, 'F' 0x46, 'a' 0x61, 'f' 0x66) are received with new_rx_data while data_in_hex_range is high in text mode and complete a text read command asserting read_req and a text write command asserting write_req happens. Signals: main_sm, new_rx_data, rx_data, data_in_hex_range, data_nibble, addr_param, data_param, read_req, write_req. Source: spec 4.2, 4.2.1, 4.2.2, US-ASCII (ANSI X3.4). Env: ENV-1, ENV-2, ENV-7. Check: none.
  c_NL_87_1: cover property (@(posedge clock) disable iff (reset)
    (new_rx_data && text_parse && rx_data inside {8'h30,8'h39,8'h41,8'h46,8'h61,8'h66} && data_in_hex_range) ##[1:$] (checked_completion && !binary));

  // Plan NL-88. Corner cases none.
  // Referenced plan signals: main_sm, new_rx_data, rx_data, data_in_hex_range.
  // Intent: [cover] in uart_parser, that an immediately adjacent non-hex ASCII code (0x2F, 0x3A, 0x40, 0x47, 0x60, or 0x67) is received with new_rx_data during text hex parsing while data_in_hex_range is low, transitioning main_sm to the end-of-line wait state, followed by CR (0x0D) or LF (0x0A) returning main_sm to IDLE happens. Signals: main_sm, new_rx_data, rx_data, data_in_hex_range. Source: spec 4.2, 4.2.3, US-ASCII (ANSI X3.4). Env: ENV-1, ENV-2, ENV-7. Check: none.
  c_NL_88_1: cover property (@(posedge clock) disable iff (reset)
    (new_rx_data && text_parse && rx_data inside {8'h2f,8'h3a,8'h40,8'h47,8'h60,8'h67} && !data_in_hex_range) ##1 (main_sm == MAIN_EOL) ##[1:$] (new_rx_data && eol && main_sm == MAIN_EOL) ##1 (main_sm == MAIN_IDLE) ##[1:$] checked_completion);

  // Activation for NL-195, a_NL_195_1.
  act_a_NL_195_1: cover property (@(posedge clock) disable iff (reset)
    int_req && int_gnt && !req_start);

  // Activation for NL-403, a_NL_403_1.
  act_a_NL_403_1: cover property (@(posedge clock) disable iff (reset)
    read_done_s && tx_sm == TX_IDLE);

  // Activation for NL-426, a_NL_426_1.
  act_a_NL_426_1: cover property (@(posedge clock) disable iff (reset)
    !read_done);

  // Activation for NL-427, a_NL_427_1.
  act_a_NL_427_1: cover property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT && int_read);

  // Activation for NL-428, a_NL_428_1.
  act_a_NL_428_1: cover property (@(posedge clock) disable iff (reset)
    binary && read_flow && bus_count > 0 && tx_count < bus_count);

  // Activation for NL-429, a_NL_429_1.
  act_a_NL_429_1: cover property (@(posedge clock)
    $fell(reset));

  // Activation for NL-429, a_NL_429_2.
  act_a_NL_429_2: cover property (@(posedge clock) disable iff (reset)
    !pending_xfer && !req_start && !options && !read_done_s && tx_sm == TX_IDLE);

  // Activation for NL-434, a_NL_434_1.
  act_a_NL_434_1: cover property (@(posedge clock) disable iff (reset)
    !read_done && !int_read);

  // Activation for NL-435, a_NL_435_1.
  act_a_NL_435_1: cover property (@(posedge clock) disable iff (reset)
    int_write && !int_read);

  // Activation for NL-436, a_NL_436_1.
  act_a_NL_436_1: cover property (@(posedge clock)
    $fell(reset));

  // Activation for NL-437, a_NL_437_1.
  act_a_NL_437_1: cover property (@(posedge clock) disable iff (reset)
    read_done && !int_read);

  // Activation for NL-438, a_NL_438_1.
  act_a_NL_438_1: cover property (@(posedge clock) disable iff (reset)
    !binary && reading && read_flow && read_done);

  // Activation for NL-439, a_NL_439_1.
  act_a_NL_439_1: cover property (@(posedge clock) disable iff (reset)
    binary && reading && read_flow && read_done);

  // Plan NL-440. Corner cases none.
  // Referenced plan signals: read_op, int_req, int_gnt, int_read, read_done, read_done_s, int_rd_data, read_data_s.
  // Intent: [cover] in uart_parser, that a valid text-mode read command with read_op high completes its bus handshake on int_req and int_gnt, asserts int_read, and on the next clock cycle asserts read_done while sampling int_rd_data into read_data_s happens. Signals: read_op, int_req, int_gnt, int_read, read_done, read_done_s, int_rd_data, read_data_s. Source: spec 3.2, 4.2.1, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  c_NL_440_1: cover property (@(posedge clock) disable iff (reset)
    (read_op && int_req && int_gnt) ##1 int_read ##1 read_done ##1 (read_data_s == $past(int_rd_data)));

  // Plan NL-441. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, bin_read_op, int_read, read_done, int_rd_data, read_data_s, tx_end_p.
  // Intent: [cover] in uart_parser, that a binary-mode READ command (Byte 2 bits [5:4] = 01) with bin_read_op high and transfer length greater than 1 produces at least two int_read strobes, each followed on the next clock cycle by read_done asserting and int_rd_data being sampled into read_data_s happens. Signals: rx_data, new_rx_data, bin_read_op, int_read, read_done, int_rd_data, read_data_s, tx_end_p. Source: spec 3.2, 4.3, 4.3.1, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. Check: none.
  c_NL_441_1: cover property (@(posedge clock) disable iff (reset)
    (bin_read_op && int_read && length_count > 1) ##1 read_done ##1 (read_data_s == $past(int_rd_data)) ##[1:$] int_read ##1 read_done ##1 (read_data_s == $past(int_rd_data)));

  // Plan NL-442. Corner cases none.
  // Referenced plan signals: read_req, int_req, int_gnt, int_read, read_done.
  // Intent: [cover] in uart_parser, that read_req and int_req remain asserted while int_gnt is low for at least one clock cycle, then int_gnt asserts, int_read strobes for one cycle, and read_done asserts on the next clock cycle happens. Signals: read_req, int_req, int_gnt, int_read, read_done. Source: spec 3.2, 5.2, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  c_NL_442_1: cover property (@(posedge clock) disable iff (reset)
    (read_req && stalled) ##[1:$] (read_req && int_req && int_gnt) ##1 int_read ##1 (read_done && !int_read));

  // Activation for NL-456, a_NL_456_1.
  act_a_NL_456_1: cover property (@(posedge clock) disable iff (reset)
    read_req && !int_gnt && !new_rx_data);

  // Activation for NL-457, a_NL_457_1.
  act_a_NL_457_1: cover property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte));

  // Plan NL-458. Corner cases none.
  // Referenced plan signals: read_req, int_req, int_gnt, int_read.
  // Intent: [cover] in uart_parser, that read_req and int_req are high while int_gnt is low for at least one cycle and then int_gnt asserts to trigger a one-cycle int_read pulse happens. Signals: read_req, int_req, int_gnt, int_read. Source: spec 3.2, 5.2. Env: ENV-1, ENV-2, ENV-7. Check: none.
  c_NL_458_1: cover property (@(posedge clock) disable iff (reset)
    (read_req && stalled) ##[1:$] (read_req && int_gnt) ##1 int_read ##1 !int_read);

  // Activation for NL-473, a_NL_473_1.
  act_a_NL_473_1: cover property (@(posedge clock)
    $fell(reset));

  // Activation for NL-473, a_NL_473_2.
  act_a_NL_473_2: cover property (@(posedge clock) disable iff (reset)
    (!send_stat_flag && options && rx_data[5:4] == 0 && !rx_data[0]));

  // Activation for NL-506, a_NL_506_1.
  act_a_NL_506_1: cover property (@(posedge clock) disable iff (reset)
    good_text_eol && write_command);

  // Activation for NL-547, a_NL_547_1.
  act_a_NL_547_1: cover property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte));

  // Activation for NL-547, a_NL_547_2.
  act_a_NL_547_2: cover property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0);

  // Activation for NL-564, a_NL_564_1.
  act_a_NL_564_1: cover property (@(posedge clock) disable iff (reset)
    write_req && !int_gnt);

  // Activation for NL-565, a_NL_565_1.
  act_a_NL_565_1: cover property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte));

  // Plan NL-570. Corner cases none.
  // Referenced plan signals: clock, reset, write_req, int_req, int_gnt, int_write.
  // Intent: [cover] in uart_parser, that write_req and int_req remain high while int_gnt is low for at least one clock cycle, followed by int_gnt asserting high and int_write pulsing high happens. Signals: clock, reset, write_req, int_req, int_gnt, int_write. Source: spec 3.2, 5.2. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  c_NL_570_1: cover property (@(posedge clock) disable iff (reset)
    (write_req && stalled) ##[1:$] (write_req && int_req && int_gnt) ##1 int_write ##1 !int_write);
