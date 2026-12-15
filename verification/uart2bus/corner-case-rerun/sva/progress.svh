  // Plan V-E2E-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_read, int_address, int_rd_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid text read command received in IDLE (assuming int_gnt eventually asserts and tx_busy completes each transmitted byte), exactly one bus read is issued at the parsed 16-bit address, the sampled 8-bit int_rd_data is eventually transmitted unchanged as two uppercase ASCII hex digits plus CR (0x0D) and LF (0x0A) in exact order with nothing lost or duplicated, and main_sm returns to IDLE.
  a_V_E2E_1_1: assert property (@(posedge clock) disable iff (reset)
    good_text_eol && !write_command |=> s_eventually checked_completion);

  // Plan V-E2E-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_read, int_address, int_rd_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid text read command received in IDLE (assuming int_gnt eventually asserts and tx_busy completes each transmitted byte), exactly one bus read is issued at the parsed 16-bit address, the sampled 8-bit int_rd_data is eventually transmitted unchanged as two uppercase ASCII hex digits plus CR (0x0D) and LF (0x0A) in exact order with nothing lost or duplicated, and main_sm returns to IDLE.
  a_V_E2E_1_2: assert property (@(posedge clock) disable iff (reset)
    !binary && read_flow && xfer |-> coherent_bus);

  // Plan V-E2E-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_read, int_address, int_rd_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid text read command received in IDLE (assuming int_gnt eventually asserts and tx_busy completes each transmitted byte), exactly one bus read is issued at the parsed 16-bit address, the sampled 8-bit int_rd_data is eventually transmitted unchanged as two uppercase ASCII hex digits plus CR (0x0D) and LF (0x0A) in exact order with nothing lost or duplicated, and main_sm returns to IDLE.
  a_V_E2E_1_3: assert property (@(posedge clock) disable iff (reset)
    !binary && read_flow && new_tx_data |-> coherent_tx);

  // Plan V-E2E-2. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_write, int_address, int_wr_data, new_tx_data.
  // Intent: For any valid text write command received in IDLE (assuming int_gnt eventually asserts), exactly one bus write is issued at the parsed 16-bit address carrying the parsed 8-bit data byte unchanged, zero TX bytes are emitted, and main_sm returns to IDLE.
  a_V_E2E_2_1: assert property (@(posedge clock) disable iff (reset)
    good_text_eol && write_command |=> s_eventually checked_completion);

  // Plan V-E2E-2. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_write, int_address, int_wr_data, new_tx_data.
  // Intent: For any valid text write command received in IDLE (assuming int_gnt eventually asserts), exactly one bus write is issued at the parsed 16-bit address carrying the parsed 8-bit data byte unchanged, zero TX bytes are emitted, and main_sm returns to IDLE.
  a_V_E2E_2_2: assert property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing && xfer |-> coherent_bus);

  // Plan V-E2E-2. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_gnt, int_write, int_address, int_wr_data, new_tx_data.
  // Intent: For any valid text write command received in IDLE (assuming int_gnt eventually asserts), exactly one bus write is issued at the parsed 16-bit address carrying the parsed 8-bit data byte unchanged, zero TX bytes are emitted, and main_sm returns to IDLE.
  a_V_E2E_2_3: assert property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing |-> !new_tx_data);

  // Plan V-E2E-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_byte_count, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_read, int_address, int_rd_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid binary READ command of transfer size N (N = 256 when length = 0, else N = 1..255) received in IDLE (assuming int_gnt eventually asserts per read and tx_busy completes each TX byte), exactly N bus reads occur at the commanded address sequence (incrementing or fixed per Byte 2 bit [1]), all N sampled int_rd_data bytes are eventually transmitted unchanged in exact read order followed by 0x5A if and only if Byte 2 bit [0] = 1, with no read or TX byte lost or duplicated.
  a_V_E2E_3_1: assert property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1 |=> s_eventually checked_completion);

  // Plan V-E2E-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_byte_count, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_read, int_address, int_rd_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid binary READ command of transfer size N (N = 256 when length = 0, else N = 1..255) received in IDLE (assuming int_gnt eventually asserts per read and tx_busy completes each TX byte), exactly N bus reads occur at the commanded address sequence (incrementing or fixed per Byte 2 bit [1]), all N sampled int_rd_data bytes are eventually transmitted unchanged in exact read order followed by 0x5A if and only if Byte 2 bit [0] = 1, with no read or TX byte lost or duplicated.
  a_V_E2E_3_2: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && xfer |-> coherent_bus);

  // Plan V-E2E-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_byte_count, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_read, int_address, int_rd_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid binary READ command of transfer size N (N = 256 when length = 0, else N = 1..255) received in IDLE (assuming int_gnt eventually asserts per read and tx_busy completes each TX byte), exactly N bus reads occur at the commanded address sequence (incrementing or fixed per Byte 2 bit [1]), all N sampled int_rd_data bytes are eventually transmitted unchanged in exact read order followed by 0x5A if and only if Byte 2 bit [0] = 1, with no read or TX byte lost or duplicated.
  a_V_E2E_3_3: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && new_tx_data |-> coherent_tx);

  // Plan V-E2E-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_byte_count, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_write, int_address, int_wr_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid binary WRITE command of transfer size N (N = 256 when length = 0, else N = 1..255) received in IDLE (assuming each write is granted before the next payload byte arrives and tx_busy completes any ACK), exactly N bus writes occur at the commanded address sequence (incrementing or fixed per Byte 2 bit [1]) carrying the N payload bytes unchanged in exact arrival order with no write lost or duplicated, and 0x5A is eventually transmitted if and only if Byte 2 bit [0] = 1.
  a_V_E2E_4_1: assert property (@(posedge clock) disable iff (reset)
    last_write |=> s_eventually checked_completion);

  // Plan V-E2E-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_byte_count, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_write, int_address, int_wr_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid binary WRITE command of transfer size N (N = 256 when length = 0, else N = 1..255) received in IDLE (assuming each write is granted before the next payload byte arrives and tx_busy completes any ACK), exactly N bus writes occur at the commanded address sequence (incrementing or fixed per Byte 2 bit [1]) carrying the N payload bytes unchanged in exact arrival order with no write lost or duplicated, and 0x5A is eventually transmitted if and only if Byte 2 bit [0] = 1.
  a_V_E2E_4_2: assert property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && xfer |-> coherent_bus);

  // Plan V-E2E-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_byte_count, addr_auto_inc, send_stat_flag, int_req, int_gnt, int_write, int_address, int_wr_data, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: For any valid binary WRITE command of transfer size N (N = 256 when length = 0, else N = 1..255) received in IDLE (assuming each write is granted before the next payload byte arrives and tx_busy completes any ACK), exactly N bus writes occur at the commanded address sequence (incrementing or fixed per Byte 2 bit [1]) carrying the N payload bytes unchanged in exact arrival order with no write lost or duplicated, and 0x5A is eventually transmitted if and only if Byte 2 bit [0] = 1.
  a_V_E2E_4_3: assert property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && new_tx_data |-> coherent_tx);
