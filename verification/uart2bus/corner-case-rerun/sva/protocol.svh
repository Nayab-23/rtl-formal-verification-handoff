  // Plan V-BUS-2. Corner cases none.
  // Referenced plan signals: int_req, int_gnt.
  // Intent: Once int_req is asserted for a pending read or write operation, int_req remains continuously asserted until int_gnt is observed asserted.
  a_V_BUS_2_1: assert property (@(posedge clock) disable iff (reset)
    stalled |=> int_req);

  // Plan V-BUS-3. Corner cases none.
  // Referenced plan signals: int_gnt, read_req, int_req, int_read, int_write.
  // Intent: When int_gnt is observed asserted for a pending read request (read_req), uart_parser issues an exact one-cycle pulse on int_read and does not assert int_write for that read request.
  a_V_BUS_3_1: assert property (@(posedge clock) disable iff (reset)
    read_req && int_gnt |=> (int_read && !int_write) ##1 !int_read);

  // Plan V-BUS-4. Corner cases none.
  // Referenced plan signals: int_gnt, write_req, int_req, int_write, int_read.
  // Intent: When int_gnt is observed asserted for a pending write request (write_req), uart_parser issues an exact one-cycle pulse on int_write and does not assert int_read for that write request.
  a_V_BUS_4_1: assert property (@(posedge clock) disable iff (reset)
    write_req && int_gnt |=> (int_write && !int_read) ##1 !int_write);

  // Plan V-BUS-5. Corner cases none.
  // Referenced plan signals: int_read, int_write, int_gnt.
  // Intent: int_read and int_write are never both asserted in the same clock cycle, and a single granted transfer never holds int_read or int_write asserted for more than one clock cycle.
  a_V_BUS_5_1: assert property (@(posedge clock) disable iff (reset)
    !(int_read && int_write));

  // Plan V-BUS-5. Corner cases none.
  // Referenced plan signals: int_read, int_write, int_gnt.
  // Intent: int_read and int_write are never both asserted in the same clock cycle, and a single granted transfer never holds int_read or int_write asserted for more than one clock cycle.
  a_V_BUS_5_2: assert property (@(posedge clock) disable iff (reset)
    int_read |=> !int_read);

  // Plan V-BUS-5. Corner cases none.
  // Referenced plan signals: int_read, int_write, int_gnt.
  // Intent: int_read and int_write are never both asserted in the same clock cycle, and a single granted transfer never holds int_read or int_write asserted for more than one clock cycle.
  a_V_BUS_5_3: assert property (@(posedge clock) disable iff (reset)
    int_write |=> !int_write);

  // Plan V-BUS-6. Corner cases none.
  // Referenced plan signals: int_read, int_write, int_gnt, int_req, read_req, write_req.
  // Intent: Neither int_read nor int_write is ever asserted unless int_gnt has been asserted for a pending read or write request.
  a_V_BUS_6_1: assert property (@(posedge clock) disable iff (reset)
    reset_history && int_read |-> $past(int_gnt && read_req));

  // Plan V-BUS-6. Corner cases none.
  // Referenced plan signals: int_read, int_write, int_gnt, int_req, read_req, write_req.
  // Intent: Neither int_read nor int_write is ever asserted unless int_gnt has been asserted for a pending read or write request.
  a_V_BUS_6_2: assert property (@(posedge clock) disable iff (reset)
    reset_history && int_write |-> $past(int_gnt && write_req));

  // Plan V-BUS-7. Corner cases none.
  // Referenced plan signals: int_read, int_rd_data, read_data_s, read_done, read_done_s.
  // Intent: On the clock cycle immediately following int_read assertion, uart_parser samples int_rd_data into internal read data storage (read_data_s) and marks the read done internally (read_done, read_done_s).
  a_V_BUS_7_1: assert property (@(posedge clock) disable iff (reset)
    int_read |=> read_done ##1 (read_data_s == $past(int_rd_data)));

  // Plan V-BUS-8. Corner cases none.
  // Referenced plan signals: int_gnt, int_req, int_read, int_write, int_address, int_wr_data.
  // Intent: When int_gnt is tied high continuously, every pending read or write request is granted without waiting and produces an exact one-cycle int_read or int_write strobe with the requested address and write data.
  a_V_BUS_8_1: assert property (@(posedge clock) disable iff (reset)
    int_req && int_gnt |=> int_read || int_write);

  // Plan V-BUS-9. Corner cases none.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write, int_address, int_wr_data.
  // Intent: 'Open: whether int_address and, for write transactions, int_wr_data must remain stable throughout the entire interval int_req is asserted until the corresponding int_read or int_write strobe completes must be decided.'
  a_V_BUS_9_1: assert property (@(posedge clock) disable iff (reset)
    stalled |=> $stable(int_address));

  // Plan V-BUS-9. Corner cases none.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write, int_address, int_wr_data.
  // Intent: 'Open: whether int_address and, for write transactions, int_wr_data must remain stable throughout the entire interval int_req is asserted until the corresponding int_read or int_write strobe completes must be decided.'
  a_V_BUS_9_2: assert property (@(posedge clock) disable iff (reset)
    write_req && !int_gnt |=> $stable(int_wr_data));

  // Plan V-TXT-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_param, data_param, bin_byte_count.
  // Intent: uart_parser consumes rx_data only when new_rx_data is asserted; while new_rx_data is deasserted, rx_data values do not advance main_sm or alter addr_param, data_param, or bin_byte_count.
  a_V_TXT_1_1: assert property (@(posedge clock) disable iff (reset)
    !new_rx_data |=> $stable({main_sm,addr_param,data_param}));

  // Plan V-TXT-2. Corner cases none.
  // Referenced plan signals: new_rx_data, rx_data, main_sm.
  // Intent: 'Open: whether new_rx_data is guaranteed to be a single-cycle pulse per received byte or requires rising-edge detection inside uart_parser must be decided.'
  // Interpretation: Input-pulse trial for the open wording. ENV-9 can instead supply the interface contract. There is no edge detector in the parser.
  a_V_TXT_2_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data |=> !new_rx_data);

  // Plan V-TXT-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, read_op.
  // Intent: While main_sm is in IDLE, receiving R (0x52) or r (0x72) on rx_data with new_rx_data selects text mode and enters text read command parsing.
  a_V_TXT_3_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_IDLE && read_letter |=> main_sm == MAIN_WHITE2 && read_op);

  // Plan V-TXT-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, write_op.
  // Intent: While main_sm is in IDLE, receiving W (0x57) or w (0x77) on rx_data with new_rx_data selects text mode and enters text write command parsing.
  a_V_TXT_4_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_IDLE && write_letter |=> main_sm == MAIN_WHITE1 && write_op);

  // Plan V-TXT-5. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, main_sm.
  // Intent: In text mode, space (0x20) and tab (0x09) are recognized as whitespace delimiters, CR (0x0D) and LF (0x0A) are recognized as EOL, and ASCII 0-9 (0x30..0x39), A-F (0x41..0x46), and a-f (0x61..0x66) are recognized as valid hex digits via data_in_hex_range and decoded into data_nibble.
  a_V_TXT_5_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse |-> data_in_hex_range == hex_byte);

  // Plan V-TXT-5. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, main_sm.
  // Intent: In text mode, space (0x20) and tab (0x09) are recognized as whitespace delimiters, CR (0x0D) and LF (0x0A) are recognized as EOL, and ASCII 0-9 (0x30..0x39), A-F (0x41..0x46), and a-f (0x61..0x66) are recognized as valid hex digits via data_in_hex_range and decoded into data_nibble.
  a_V_TXT_5_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm inside {MAIN_WHITE1,MAIN_DATA,MAIN_WHITE2} |=> main_sm inside {MAIN_WHITE1,MAIN_WHITE2});

  // Plan V-TXT-5. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, main_sm.
  // Intent: In text mode, space (0x20) and tab (0x09) are recognized as whitespace delimiters, CR (0x0D) and LF (0x0A) are recognized as EOL, and ASCII 0-9 (0x30..0x39), A-F (0x41..0x46), and a-f (0x61..0x66) are recognized as valid hex digits via data_in_hex_range and decoded into data_nibble.
  a_V_TXT_5_3: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && text_parse |=> main_sm == MAIN_IDLE);

  // Plan V-TXT-6. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, main_sm, read_req, int_req, int_gnt, int_read, int_address.
  // Intent: Upon receiving EOL (CR 0x0D or LF 0x0A) after a valid text read command (R or r, one or more whitespace characters, and a valid hexadecimal address accumulated into addr_param), uart_parser raises a single read request (read_req, int_req) and upon int_gnt issues exactly one int_read strobe with int_address equal to the parsed address.
  a_V_TXT_6_1: assert property (@(posedge clock) disable iff (reset)
    good_text_eol && !write_command |=> int_req && read_req && int_address == expected_address);

  // Plan V-TXT-7. Corner cases none.
  // Referenced plan signals: int_rd_data, read_data_s, tx_data, new_tx_data, tx_busy, tx_sm.
  // Intent: 'After a text read command samples int_rd_data, uart_parser transmits on tx_data with new_tx_data exactly four bytes in order: uppercase ASCII hex character for int_rd_data[7:4], uppercase ASCII hex character for int_rd_data[3:0], CR (0x0D), and LF (0x0A).'
  // Interpretation: Byte correctness and order are checked here. Completion and exact total are covered by V-E2E-1.
  a_V_TXT_7_1: assert property (@(posedge clock) disable iff (reset)
    !binary && read_flow && new_tx_data |-> coherent_tx);

  // Plan V-TXT-8. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, data_param, addr_param, main_sm, write_req, int_req, int_gnt, int_write, int_address, int_wr_data.
  // Intent: Upon receiving EOL (CR 0x0D or LF 0x0A) after a valid text write command (W or w, whitespace, a valid hexadecimal data byte accumulated into data_param, whitespace, and a valid hexadecimal address accumulated into addr_param), uart_parser raises a single write request (write_req, int_req) and upon int_gnt issues exactly one int_write strobe with int_address equal to the parsed address and int_wr_data equal to the parsed data byte.
  a_V_TXT_8_1: assert property (@(posedge clock) disable iff (reset)
    good_text_eol && write_command |=> int_req && write_req && int_address == expected_address && int_wr_data == expected_write);

  // Plan V-TXT-9. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_write, new_tx_data.
  // Intent: A valid text write command never produces a UART TX response (new_tx_data remains deasserted for the write command).
  a_V_TXT_9_1: assert property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing |-> !new_tx_data);

  // Plan V-TXT-10. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: In text mode, whenever an illegal character or invalid field sequence is received, main_sm transitions to the end-of-line wait state, ignores all subsequent RX bytes until CR (0x0D) or LF (0x0A) is received, issues no bus request (int_req, int_read, int_write) and no TX byte (new_tx_data) for the malformed line, and returns to IDLE upon CR or LF.
  a_V_TXT_10_1: assert property (@(posedge clock) disable iff (reset)
    intended_bad_line |=> main_sm == MAIN_EOL && bus_idle && !new_tx_data);

  // Plan V-TXT-10. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: In text mode, whenever an illegal character or invalid field sequence is received, main_sm transitions to the end-of-line wait state, ignores all subsequent RX bytes until CR (0x0D) or LF (0x0A) is received, issues no bus request (int_req, int_read, int_write) and no TX byte (new_tx_data) for the malformed line, and returns to IDLE upon CR or LF.
  a_V_TXT_10_2: assert property (@(posedge clock) disable iff (reset)
    main_sm == MAIN_EOL && !(new_rx_data && eol) |=> main_sm == MAIN_EOL && bus_idle && !new_tx_data);

  // Plan V-TXT-11. Corner cases none.
  // Referenced plan signals: main_sm, tx_sm.
  // Intent: 'Open: complete state definitions and transition conditions for main_sm and tx_sm (referencing the missing §4.4 parser state diagram) must be provided.'
  // Interpretation: EOL recovery fragment of incomplete state-table policy.
  a_V_TXT_11_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_EOL && eol |=> main_sm == MAIN_IDLE);

  // Plan V-BIN-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_param, bin_byte_count.
  // Intent: While main_sm is in IDLE, receiving 0x00 on rx_data with new_rx_data enters binary mode and parses Byte 2 (command/options), Byte 3 (address high byte), Byte 4 (address low byte), and Byte 5 (length byte), storing the 16-bit address in addr_param and the length in bin_byte_count.
  a_V_BIN_1_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_IDLE && rx_data == 0 |=> main_sm == MAIN_BIN_CMD);

  // Plan V-BIN-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_param, bin_byte_count.
  // Intent: While main_sm is in IDLE, receiving 0x00 on rx_data with new_rx_data enters binary mode and parses Byte 2 (command/options), Byte 3 (address high byte), Byte 4 (address low byte), and Byte 5 (length byte), storing the 16-bit address in addr_param and the length in bin_byte_count.
  a_V_BIN_1_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_BIN_ADRH |=> main_sm == MAIN_BIN_ADRL && addr_param[15:8] == $past(rx_data));

  // Plan V-BIN-1. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, addr_param, bin_byte_count.
  // Intent: While main_sm is in IDLE, receiving 0x00 on rx_data with new_rx_data enters binary mode and parses Byte 2 (command/options), Byte 3 (address high byte), Byte 4 (address low byte), and Byte 5 (length byte), storing the 16-bit address in addr_param and the length in bin_byte_count.
  a_V_BIN_1_3: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_BIN_ADRL |=> main_sm == MAIN_BIN_LEN && addr_param[7:0] == $past(rx_data));

  // Plan V-BIN-2. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_read_op, bin_write_op, addr_auto_inc, send_stat_flag.
  // Intent: In binary mode Byte 2, bits [5:4] select NOP (00), READ (01, bin_read_op), or WRITE (10, bin_write_op), bit [1] selects address auto-increment enabled (0) or disabled (1) via addr_auto_inc, and bit [0] selects ACK 0x5A enabled (1) or disabled (0) via send_stat_flag.
  a_V_BIN_2_1: assert property (@(posedge clock) disable iff (reset)
    options && valid_options |=> bin_read_op == ($past(rx_data[5:4]) == 1) && bin_write_op == ($past(rx_data[5:4]) == 2) && addr_auto_inc == !$past(rx_data[1]) && send_stat_flag == $past(rx_data[0]));

  // Plan V-BIN-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_write.
  // Intent: In binary READ and binary WRITE commands, a length byte (Byte 5) of 0 selects a 256-byte transfer, and any non-zero length byte L in 1..255 selects a transfer of exactly L bytes tracked by bin_byte_count.
  // Interpretation: Counter encoding and overrun fragments. Exact completion checked by V-E2E-3 and V-E2E-4.
  a_V_BIN_3_1: assert property (@(posedge clock) disable iff (reset)
    bin_len |=> bin_byte_count == $past(rx_data));

  // Plan V-BIN-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_write.
  // Intent: In binary READ and binary WRITE commands, a length byte (Byte 5) of 0 selects a 256-byte transfer, and any non-zero length byte L in 1..255 selects a transfer of exactly L bytes tracked by bin_byte_count.
  // Interpretation: Counter encoding and overrun fragments. Exact completion checked by V-E2E-3 and V-E2E-4.
  a_V_BIN_3_2: assert property (@(posedge clock) disable iff (reset)
    bin_last_byte == (bin_byte_count == 1));

  // Plan V-BIN-3. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_write.
  // Intent: In binary READ and binary WRITE commands, a length byte (Byte 5) of 0 selects a 256-byte transfer, and any non-zero length byte L in 1..255 selects a transfer of exactly L bytes tracked by bin_byte_count.
  // Interpretation: Counter encoding and overrun fragments. Exact completion checked by V-E2E-3 and V-E2E-4.
  a_V_BIN_3_3: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && xfer |-> bus_count < length_count);

  // Plan V-BIN-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, read_req, int_req, int_gnt, int_read, int_address, new_tx_data, tx_busy, tx_end_p.
  // Intent: In a binary READ command, uart_parser issues the first bus read request (read_req, int_req) after receiving Byte 5 (length) at the parsed 16-bit address, and for multi-byte reads issues each subsequent bus read request only after the previous read byte has been transmitted over UART TX.
  a_V_BIN_4_1: assert property (@(posedge clock) disable iff (reset)
    bin_len && bin_read_op |=> int_req && read_req);

  // Plan V-BIN-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, read_req, int_req, int_gnt, int_read, int_address, new_tx_data, tx_busy, tx_end_p.
  // Intent: In a binary READ command, uart_parser issues the first bus read request (read_req, int_req) after receiving Byte 5 (length) at the parsed 16-bit address, and for multi-byte reads issues each subsequent bus read request only after the previous read byte has been transmitted over UART TX.
  a_V_BIN_4_2: assert property (@(posedge clock) disable iff (reset)
    read_next |=> int_req && read_req);

  // Plan V-BIN-4. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, read_req, int_req, int_gnt, int_read, int_address, new_tx_data, tx_busy, tx_end_p.
  // Intent: In a binary READ command, uart_parser issues the first bus read request (read_req, int_req) after receiving Byte 5 (length) at the parsed 16-bit address, and for multi-byte reads issues each subsequent bus read request only after the previous read byte has been transmitted over UART TX.
  a_V_BIN_4_3: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && bus_count > 0 && tx_count < bus_count |-> !int_read && !read_req);

  // Plan V-BIN-5. Corner cases none.
  // Referenced plan signals: int_rd_data, read_data_s, tx_data, new_tx_data, send_stat_flag, bin_last_byte.
  // Intent: In a binary READ command, every sampled int_rd_data byte is transmitted unchanged as a raw binary byte on tx_data with new_tx_data in read order; if Byte 2 bit [0] = 1 (send_stat_flag enabled), exactly one 0x5A byte is transmitted after the final read data byte, and if Byte 2 bit [0] = 0, no 0x5A byte is transmitted.
  a_V_BIN_5_1: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && new_tx_data && tx_count < length_count |-> coherent_tx);

  // Plan V-BIN-6. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, data_param, write_req, int_req, int_gnt, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: In a binary WRITE command, each received payload byte following Byte 5 generates a bus write request (write_req, int_req) and upon int_gnt a one-cycle int_write strobe with int_wr_data equal to that payload byte in arrival order; if Byte 2 bit [0] = 1 (send_stat_flag enabled), exactly one 0x5A byte is transmitted after the final payload byte, and if Byte 2 bit [0] = 0, no TX byte is transmitted.
  a_V_BIN_6_1: assert property (@(posedge clock) disable iff (reset)
    bin_payload |=> write_req && int_req && int_wr_data == $past(rx_data));

  // Plan V-BIN-6. Corner cases none.
  // Referenced plan signals: rx_data, new_rx_data, data_param, write_req, int_req, int_gnt, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: In a binary WRITE command, each received payload byte following Byte 5 generates a bus write request (write_req, int_req) and upon int_gnt a one-cycle int_write strobe with int_wr_data equal to that payload byte in arrival order; if Byte 2 bit [0] = 1 (send_stat_flag enabled), exactly one 0x5A byte is transmitted after the final payload byte, and if Byte 2 bit [0] = 0, no TX byte is transmitted.
  a_V_BIN_6_2: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && writing && int_write |-> coherent_bus);

  // Plan V-BIN-7. Corner cases none.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, int_gnt, int_read, int_write.
  // Intent: In a multi-byte binary READ or binary WRITE with auto-increment enabled (Byte 2 bit [1] = 0), int_address starts at the parsed 16-bit address {Byte 3, Byte 4} and increments by 1 after each granted transfer while within 0x0000..0xFFFF.
  a_V_BIN_7_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && xfer |-> int_address == bus_address);

  // Plan V-BIN-8. Corner cases none.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, int_gnt, int_read, int_write.
  // Intent: In a multi-byte binary READ or binary WRITE with auto-increment disabled (Byte 2 bit [1] = 1), int_address remains equal to the parsed 16-bit address {Byte 3, Byte 4} on every granted transfer of the command.
  a_V_BIN_8_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && hold_address && xfer |-> int_address == expected_address);

  // Plan V-BIN-9. Corner cases none.
  // Referenced plan signals: main_sm, int_req, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: In a binary NOP command (Byte 2 bits [5:4] = 00), no bus transaction is ever issued (int_req, int_read, and int_write remain deasserted); if Byte 2 bit [0] = 1 (send_stat_flag enabled), exactly one 0x5A byte is transmitted on tx_data with new_tx_data, and if Byte 2 bit [0] = 0, no TX byte is transmitted.
  // Interpretation: RTL sends 0x5a for NOP regardless of bit 0. Keep the conditional ACK requirement.
  a_V_BIN_9_1: assert property (@(posedge clock) disable iff (reset)
    binary && ref_state == EXECUTE && opcode == 0 |-> bus_idle);

  // Plan V-BIN-9. Corner cases none.
  // Referenced plan signals: main_sm, int_req, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: In a binary NOP command (Byte 2 bits [5:4] = 00), no bus transaction is ever issued (int_req, int_read, and int_write remain deasserted); if Byte 2 bit [0] = 1 (send_stat_flag enabled), exactly one 0x5A byte is transmitted on tx_data with new_tx_data, and if Byte 2 bit [0] = 0, no TX byte is transmitted.
  // Interpretation: RTL sends 0x5a for NOP regardless of bit 0. Keep the conditional ACK requirement.
  a_V_BIN_9_2: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 && !rx_data[0] |=> !new_tx_data);

  // Plan V-BIN-9. Corner cases none.
  // Referenced plan signals: main_sm, int_req, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: In a binary NOP command (Byte 2 bits [5:4] = 00), no bus transaction is ever issued (int_req, int_read, and int_write remain deasserted); if Byte 2 bit [0] = 1 (send_stat_flag enabled), exactly one 0x5A byte is transmitted on tx_data with new_tx_data, and if Byte 2 bit [0] = 0, no TX byte is transmitted.
  // Interpretation: RTL sends 0x5a for NOP regardless of bit 0. Keep the conditional ACK requirement.
  a_V_BIN_9_3: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 && rx_data[0] |=> new_tx_data && tx_data == 8'h5a);

  // Plan V-TX-1. Corner cases none.
  // Referenced plan signals: tx_busy, s_tx_busy, tx_end_p, tx_sm, new_tx_data, tx_data.
  // Intent: tx_end_p detects the falling edge of tx_busy (tracked via s_tx_busy), and tx_sm advances through consecutive bytes of multi-byte TX responses (text read 4-byte response, multi-byte binary read response, and trailing 0x5A ACK) synchronized to tx_end_p.
  a_V_TX_1_1: assert property (@(posedge clock) disable iff (reset)
    reset_history |-> tx_end_p == (!tx_busy && $past(tx_busy)));

  // Plan V-TX-1. Corner cases none.
  // Referenced plan signals: tx_busy, s_tx_busy, tx_end_p, tx_sm, new_tx_data, tx_data.
  // Intent: tx_end_p detects the falling edge of tx_busy (tracked via s_tx_busy), and tx_sm advances through consecutive bytes of multi-byte TX responses (text read 4-byte response, multi-byte binary read response, and trailing 0x5A ACK) synchronized to tx_end_p.
  a_V_TX_1_2: assert property (@(posedge clock) disable iff (reset)
    tx_sm != TX_IDLE && !tx_end_p |=> $stable(tx_sm));

  // Plan V-TX-2. Corner cases none.
  // Referenced plan signals: tx_nibble, tx_char, tx_data, new_tx_data, tx_sm.
  // Intent: In text read TX formatting, nibble values 0x0..0x9 on tx_nibble are converted to ASCII 0x30..0x39 and nibble values 0xA..0xF are converted to uppercase ASCII 0x41..0x46 on tx_char and tx_data (never lowercase ASCII).
  a_V_TX_2_1: assert property (@(posedge clock) disable iff (reset)
    tx_char == ascii_hex(tx_nibble));

  // Plan V-TX-3. Corner cases none.
  // Referenced plan signals: new_tx_data, tx_sm, main_sm, send_stat_flag.
  // Intent: new_tx_data is never asserted when no text read response byte, binary read data byte, or enabled binary 0x5A ACK byte is pending transmission.
  a_V_TX_3_1: assert property (@(posedge clock) disable iff (reset)
    new_tx_data |-> pending_xfer && coherent_tx);

  // Plan V-TX-4. Corner cases none.
  // Referenced plan signals: tx_data, new_tx_data, tx_busy, tx_end_p, tx_sm.
  // Intent: 'Open: exact UART TX interface handshake rules (whether new_tx_data is always a single-cycle pulse, how long tx_data must remain valid, and required behavior when tx_busy is already high before the first byte of a response or 0x5A ACK) must be decided.'
  a_V_TX_4_1: assert property (@(posedge clock) disable iff (reset)
    new_tx_data |=> !new_tx_data);

  // Plan V-TX-4. Corner cases none.
  // Referenced plan signals: tx_data, new_tx_data, tx_busy, tx_end_p, tx_sm.
  // Intent: 'Open: exact UART TX interface handshake rules (whether new_tx_data is always a single-cycle pulse, how long tx_data must remain valid, and required behavior when tx_busy is already high before the first byte of a response or 0x5A ACK) must be decided.'
  a_V_TX_4_2: assert property (@(posedge clock) disable iff (reset)
    new_tx_data && tx_busy |=> $stable(tx_data));

  // Plan NL-13. Corner cases none.
  // Referenced plan signals: main_sm, addr_auto_inc, bin_read_op, bin_write_op, int_read, int_write.
  // Intent: [property] in uart_parser, that once Byte 2 of a binary READ or binary WRITE command is captured, addr_auto_inc remains unchanged on every subsequent clock edge throughout all transfers of that command until main_sm returns to IDLE. Signals: main_sm, addr_auto_inc, bin_read_op, bin_write_op, int_read, int_write. Source: spec 4.3, 5.2. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  // Interpretation: Uses the reference model transaction lifetime, since main_sm returns to IDLE before a binary READ response finishes.
  a_NL_13_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !options |=> $stable(addr_auto_inc));

  // Plan NL-59. Corner cases none.
  // Referenced plan signals: clock, reset, main_sm, rx_data, new_rx_data, bin_read_op, bin_write_op, send_stat_flag, bin_byte_count, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy.
  // Intent: [property] in uart_parser, that when a valid binary NOP command (initial 0x00 in IDLE, Byte 2 bits [5:4] = 00, unused bits 0) with any Byte 5 length value stored into bin_byte_count is received (with new_rx_data single-cycle, non-consecutive, and quiet while tx_busy or new_tx_data is high), no int_req, int_read, or int_write is asserted on any subsequent clock edge for that command regardless of bin_byte_count, and 0x5A is eventually transmitted on tx_data with new_tx_data if and only if Byte 2 bit [0] = 1 (send_stat_flag). Signals: clock, reset, main_sm, rx_data, new_rx_data, bin_read_op, bin_write_op, send_stat_flag, bin_byte_count, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy. Source: spec 4.3, 4.3.3, 8. Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7, ENV-9, ENV-11, ENV-12. Check: none.
  // Interpretation: Preserves the extra-byte NOP candidate. The RTL exits receive parsing at Byte 2 and treats later bytes as new input.
  a_NL_59_1: assert property (@(posedge clock) disable iff (reset)
    nop_start |=> bus_idle);

  // Plan NL-59. Corner cases none.
  // Referenced plan signals: clock, reset, main_sm, rx_data, new_rx_data, bin_read_op, bin_write_op, send_stat_flag, bin_byte_count, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy.
  // Intent: [property] in uart_parser, that when a valid binary NOP command (initial 0x00 in IDLE, Byte 2 bits [5:4] = 00, unused bits 0) with any Byte 5 length value stored into bin_byte_count is received (with new_rx_data single-cycle, non-consecutive, and quiet while tx_busy or new_tx_data is high), no int_req, int_read, or int_write is asserted on any subsequent clock edge for that command regardless of bin_byte_count, and 0x5A is eventually transmitted on tx_data with new_tx_data if and only if Byte 2 bit [0] = 1 (send_stat_flag). Signals: clock, reset, main_sm, rx_data, new_rx_data, bin_read_op, bin_write_op, send_stat_flag, bin_byte_count, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy. Source: spec 4.3, 4.3.3, 8. Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7, ENV-9, ENV-11, ENV-12. Check: none.
  // Interpretation: Preserves the extra-byte NOP candidate. The RTL exits receive parsing at Byte 2 and treats later bytes as new input.
  a_NL_59_2: assert property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte) |-> bus_idle);

  // Plan NL-83. Corner cases none.
  // Referenced plan signals: rx_data, data_in_hex_range, data_nibble.
  // Intent: [property] in uart_parser, that for every uppercase hexadecimal letter 'A'..'F' (0x41..0x46) and its matching lowercase hexadecimal letter 'a'..'f' (0x61..0x66) on rx_data, data_in_hex_range is asserted high in the same cycle and data_nibble outputs the same 4-bit value (0xA..0xF) in the same cycle. Signals: rx_data, data_in_hex_range, data_nibble. Source: spec 4.2, US-ASCII (ANSI X3.4). Env: ENV-1, ENV-2, ENV-7. Check: none.
  a_NL_83_1: assert property (@(posedge clock) disable iff (reset)
    rx_data inside {[8'h41:8'h46],[8'h61:8'h66]} |-> data_in_hex_range && data_nibble == hex_value(rx_data));

  // Plan NL-84. Corner cases none.
  // Referenced plan signals: main_sm, new_rx_data, rx_data, data_in_hex_range.
  // Intent: [property] in uart_parser, that while main_sm is in binary mode after receiving 0x00 in IDLE and new_rx_data is pulsed for single cycles with no consecutive pulses, any raw byte value 0x00..0xFF on rx_data for command, address, length, or write payload bytes is accepted regardless of whether data_in_hex_range is high or low in that cycle and never causes main_sm to transition to the end-of-line wait state. Signals: main_sm, new_rx_data, rx_data, data_in_hex_range. Source: spec 4.3, 4.4. Env: ENV-1, ENV-2, ENV-7, ENV-9. Check: none.
  a_NL_84_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm inside {MAIN_BIN_CMD,MAIN_BIN_ADRH,MAIN_BIN_ADRL,MAIN_BIN_LEN,MAIN_BIN_DATA} |=> main_sm != MAIN_EOL);

  // Plan NL-85. Corner cases none.
  // Referenced plan signals: main_sm, new_rx_data, rx_data, data_in_hex_range, data_param, addr_param, read_req, write_req.
  // Intent: [property] in uart_parser, that while main_sm is parsing a hexadecimal data or address field in text mode and new_rx_data is pulsed for single cycles with no consecutive pulses, receiving any byte on rx_data for which data_in_hex_range is low and rx_data is neither whitespace (0x20, 0x09) nor EOL (0x0D, 0x0A) transitions main_sm to the end-of-line wait state from the next clock edge without updating data_param or addr_param or asserting read_req or write_req. Signals: main_sm, new_rx_data, rx_data, data_in_hex_range, data_param, addr_param, read_req, write_req. Source: spec 4.2, 4.2.3, US-ASCII (ANSI X3.4). Env: ENV-1, ENV-2, ENV-7, ENV-9. Check: none.
  a_NL_85_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm inside {MAIN_DATA,MAIN_ADDR} && !hex_byte && !ws && !eol |=> main_sm == MAIN_EOL && bus_idle);

  // Plan NL-195. Corner cases none.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write, read_req, write_req.
  // Intent: [property] in uart_parser, that when int_req is asserted and int_gnt is asserted on a clock edge with no new read or write request generated, int_req deasserts from the next clock edge after the pending read_req or write_req converts to an int_read or int_write strobe. Signals: int_req, int_gnt, int_read, int_write, read_req, write_req. Source: spec 3.1, 3.2, 5.2. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  a_NL_195_1: assert property (@(posedge clock) disable iff (reset)
    int_req && int_gnt && !req_start |=> !int_req && xfer);

  // Plan NL-403. Corner cases none.
  // Referenced plan signals: int_read, int_rd_data, read_data_s, read_done, read_done_s, read_op, bin_read_op, tx_sm, tx_data, new_tx_data.
  // Intent: [property] in uart_parser, that after int_read is asserted and int_rd_data is sampled into read_data_s and marked done via read_done and read_done_s, tx_sm initiates transmission of the sampled data on tx_data with new_tx_data asserted (formatted as four ASCII bytes in text mode or as the raw byte in binary mode). Signals: int_read, int_rd_data, read_data_s, read_done, read_done_s, read_op, bin_read_op, tx_sm, tx_data, new_tx_data. Source: spec 3.2, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  a_NL_403_1: assert property (@(posedge clock) disable iff (reset)
    read_done_s && tx_sm == TX_IDLE |=> new_tx_data && tx_data == ($past(bin_read_op) ? $past(read_data_s) : ascii_hex($past(read_data_s[7:4]))));

  // Plan NL-426. Corner cases none.
  // Referenced plan signals: int_read, int_rd_data, read_data_s.
  // Intent: [property] in uart_parser, that on any clock cycle not immediately following an int_read assertion, read_data_s remains unchanged on the next clock edge regardless of changes on int_rd_data. Signals: int_read, int_rd_data, read_data_s. Source: spec 3.2, 5.3. Env: ENV-1, ENV-2, ENV-7. Check: none.
  a_NL_426_1: assert property (@(posedge clock) disable iff (reset)
    !read_done |=> $stable(read_data_s));

  // Plan NL-427. Corner cases none.
  // Referenced plan signals: read_req, int_req, int_gnt, int_read, int_rd_data, read_data_s, read_done, read_done_s.
  // Intent: [property] in uart_parser, that in the immediate bus grant configuration (int_gnt tied continuously high), when a read request (read_req) is queued and granted via int_read, int_rd_data on the immediately following clock cycle is sampled into read_data_s (so read_data_s holds that value from the next clock edge) and marked done internally via read_done and read_done_s. Signals: read_req, int_req, int_gnt, int_read, int_rd_data, read_data_s, read_done, read_done_s. Source: spec 3.2, 5.2, 5.3. Env: ENV-1, ENV-2, ENV-7, ENV-8. Check: none.
  // Interpretation: Requires the UART immediate grant profile.
  a_NL_427_1: assert property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT && int_read |=> read_done ##1 (read_done_s && read_data_s == $past(int_rd_data)));

  // Plan NL-428. Corner cases none.
  // Referenced plan signals: bin_read_op, bin_byte_count, bin_last_byte, int_read, int_rd_data, read_data_s, tx_data, new_tx_data, tx_busy, tx_end_p.
  // Intent: [property][open] in uart_parser, that during a multi-byte binary READ command (bin_read_op active with more than one byte remaining on bin_byte_count), each subsequent int_read strobe is issued only after the previous read_data_s byte has completed UART transmission (tx_busy falling edge on tx_end_p), so read_data_s is not overwritten before its byte is transmitted on tx_data with new_tx_data. Open: the specification does not state the exact cycle latency of tx_busy assertion in response to new_tx_data (ENV-4). Signals: bin_read_op, bin_byte_count, bin_last_byte, int_read, int_rd_data, read_data_s, tx_data, new_tx_data, tx_busy, tx_end_p. Source: spec 4.3.1, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7. Check: none.
  a_NL_428_1: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && bus_count > 0 && tx_count < bus_count |-> !int_read && !read_req);

  // Plan NL-429. Corner cases none.
  // Referenced plan signals: reset, read_data_s, read_done, read_done_s, int_read, new_tx_data, tx_sm.
  // Intent: [property][open] in uart_parser, that when reset is asserted and then deasserted, uart_parser initializes its parser and TX state so that no stale read_data_s value causes new_tx_data to assert before a new bus read or ACK-enabled command completes after reset deassertion. Open: the specification does not state the numeric reset value of read_data_s. Signals: reset, read_data_s, read_done, read_done_s, int_read, new_tx_data, tx_sm. Source: spec 5.3, 7. Env: ENV-1, ENV-3, ENV-7. Check: none.
  // Interpretation: Sampled reset state and no stale launch before a new request. This is a clocked observation.
  a_NL_429_1: assert property (@(posedge clock)
    $fell(reset) |-> !new_tx_data && read_data_s == 0);

  // Plan NL-429. Corner cases none.
  // Referenced plan signals: reset, read_data_s, read_done, read_done_s, int_read, new_tx_data, tx_sm.
  // Intent: [property][open] in uart_parser, that when reset is asserted and then deasserted, uart_parser initializes its parser and TX state so that no stale read_data_s value causes new_tx_data to assert before a new bus read or ACK-enabled command completes after reset deassertion. Open: the specification does not state the numeric reset value of read_data_s. Signals: reset, read_data_s, read_done, read_done_s, int_read, new_tx_data, tx_sm. Source: spec 5.3, 7. Env: ENV-1, ENV-3, ENV-7. Check: none.
  // Interpretation: Sampled reset state and no stale launch before a new request. This is a clocked observation.
  a_NL_429_2: assert property (@(posedge clock) disable iff (reset)
    !pending_xfer && !req_start && !options && !read_done_s && tx_sm == TX_IDLE |=> !new_tx_data);

  // Plan NL-434. Corner cases none.
  // Referenced plan signals: read_done, int_read.
  // Intent: [property] in uart_parser, that when read_done is low and int_read is low on a clock edge, read_done remains low on the next clock edge. Signals: read_done, int_read. Source: spec 3.2, 5.3. Env: ENV-1, ENV-2, ENV-7. Check: none.
  a_NL_434_1: assert property (@(posedge clock) disable iff (reset)
    !read_done && !int_read |=> !read_done);

  // Plan NL-435. Corner cases none.
  // Referenced plan signals: int_write, int_read, read_done.
  // Intent: [property] in uart_parser, that when int_write is asserted and int_read is low on a clock edge, read_done does not assert on the next clock edge. Signals: int_write, int_read, read_done. Source: spec 3.2, 4.2.2, 4.3.2, 5.3. Env: ENV-1, ENV-2, ENV-7. Check: none.
  a_NL_435_1: assert property (@(posedge clock) disable iff (reset)
    int_write && !int_read |=> !read_done);

  // Plan NL-436. Corner cases none.
  // Referenced plan signals: reset, read_done.
  // Intent: [property] in uart_parser, that on the first clock edge after asynchronous active-high reset deasserts, read_done is low. Signals: reset, read_done. Source: spec 7. Env: ENV-1, ENV-3, ENV-7. Check: none.
  a_NL_436_1: assert property (@(posedge clock)
    $fell(reset) |-> !read_done);

  // Plan NL-437. Corner cases none.
  // Referenced plan signals: int_read, read_done, read_done_s, tx_sm.
  // Intent: [property][open] in uart_parser, that after int_read asserts and read_done marks the read done internally, read_done eventually deasserts when no further int_read strobe occurs. Open: the specification does not state whether read_done is a single-cycle pulse or remains asserted until cleared by tx_sm, nor the exact cycle-by-cycle timing relationship between read_done and read_done_s. Signals: int_read, read_done, read_done_s, tx_sm. Source: spec 3.2, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7. Check: none.
  a_NL_437_1: assert property (@(posedge clock) disable iff (reset)
    read_done && !int_read |=> !read_done);

  // Plan NL-438. Corner cases none.
  // Referenced plan signals: read_done, int_read, read_op, new_rx_data, tx_sm, tx_data, new_tx_data, read_data_s, tx_end_p, tx_busy.
  // Intent: [property][open] in uart_parser, that after read_done asserts following int_read during a text-mode read with read_op high and new_rx_data remaining low until the response completes, tx_sm subsequently transmits on tx_data with new_tx_data the high nibble then low nibble of read_data_s as uppercase ASCII hexadecimal characters ('0'..'9' = 0x30..0x39, 'A'..'F' = 0x41..0x46) followed by CR (0x0D) and LF (0x0A), advancing on tx_end_p. Open: the specification does not state the exact cycle latency between read_done and the first new_tx_data assertion, and the tx_busy device model (ENV-4) is open. Signals: read_done, int_read, read_op, new_rx_data, tx_sm, tx_data, new_tx_data, read_data_s, tx_end_p, tx_busy. Source: spec 4.2.1, 5.3, US-ASCII (ANSI X3.4). Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7. Check: none.
  a_NL_438_1: assert property (@(posedge clock) disable iff (reset)
    !binary && reading && read_flow && read_done |-> s_eventually (checked_completion && tx_count == 4));

  // Plan NL-439. Corner cases none.
  // Referenced plan signals: read_done, read_done_s, int_read, bin_read_op, new_rx_data, tx_sm, read_data_s, tx_data, new_tx_data, bin_last_byte, read_req, tx_end_p, tx_busy.
  // Intent: [property][open] in uart_parser, that after read_done asserts following int_read during a binary-mode read with bin_read_op high and new_rx_data remaining low until the response completes, tx_sm subsequently transmits the raw byte from read_data_s on tx_data with new_tx_data, and when bin_last_byte is low issues the next read request on read_req after tx_end_p. Open: the specification does not state the exact cycle latency between read_done and new_tx_data or whether tx_sm triggers from read_done or read_done_s, and the tx_busy device model (ENV-4) is open. Signals: read_done, read_done_s, int_read, bin_read_op, new_rx_data, tx_sm, read_data_s, tx_data, new_tx_data, bin_last_byte, read_req, tx_end_p, tx_busy. Source: spec 4.3.1, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. Check: none.
  a_NL_439_1: assert property (@(posedge clock) disable iff (reset)
    binary && reading && read_flow && read_done |=> (read_done_s && tx_sm == TX_IDLE) ##1 (new_tx_data && tx_data == $past(read_data_s)));

  // Plan NL-456. Corner cases none.
  // Referenced plan signals: read_req, int_gnt, new_rx_data.
  // Intent: [property] in uart_parser, that when read_req is high and int_gnt is low and new_rx_data is low, read_req remains high from the next clock edge. Signals: read_req, int_gnt, new_rx_data. Source: spec 3.2, 5.2, 8. Env: ENV-1, ENV-2, ENV-7. Check: none.
  a_NL_456_1: assert property (@(posedge clock) disable iff (reset)
    read_req && !int_gnt && !new_rx_data |=> read_req);

  // Plan NL-457. Corner cases none.
  // Referenced plan signals: main_sm, rx_data, new_rx_data, read_req.
  // Intent: [property] in uart_parser, that when main_sm is in IDLE and a 5-byte binary NOP frame (0x00, Byte 2 with bits [5:4] equal to 00 and unused bits [7:6] and [3:2] equal to 0, two address bytes, and a length byte) is received on rx_data with single-cycle non-consecutive new_rx_data pulses while no prior request is pending, read_req remains low throughout and after the command. Signals: main_sm, rx_data, new_rx_data, read_req. Source: spec 4.3, 4.3.3. Env: ENV-1, ENV-2, ENV-7, ENV-9, ENV-12. Check: none.
  // Interpretation: Five-byte NOP candidate. RTL completes the command receive path at Byte 2; the following bytes are parsed independently.
  a_NL_457_1: assert property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte) |-> !read_req && !int_read);

  // Plan NL-473. Corner cases none.
  // Referenced plan signals: reset, send_stat_flag, tx_data, new_tx_data, rx_data, new_rx_data.
  // Intent: [property] in uart_parser, that immediately after asynchronous active-high reset is asserted and deasserted, send_stat_flag is initialized to its disabled state so that no 0x5A ACK transmission on tx_data with new_tx_data occurs until a binary command with Byte 2 bit [0] = 1 is received via new_rx_data. Signals: reset, send_stat_flag, tx_data, new_tx_data, rx_data, new_rx_data. Source: spec 4.3, 7. Env: ENV-1, ENV-3, ENV-4, ENV-7. Check: none.
  a_NL_473_1: assert property (@(posedge clock)
    $fell(reset) |-> !send_stat_flag);

  // Plan NL-473. Corner cases none.
  // Referenced plan signals: reset, send_stat_flag, tx_data, new_tx_data, rx_data, new_rx_data.
  // Intent: [property] in uart_parser, that immediately after asynchronous active-high reset is asserted and deasserted, send_stat_flag is initialized to its disabled state so that no 0x5A ACK transmission on tx_data with new_tx_data occurs until a binary command with Byte 2 bit [0] = 1 is received via new_rx_data. Signals: reset, send_stat_flag, tx_data, new_tx_data, rx_data, new_rx_data. Source: spec 4.3, 7. Env: ENV-1, ENV-3, ENV-4, ENV-7. Check: none.
  a_NL_473_2: assert property (@(posedge clock) disable iff (reset)
    (!send_stat_flag && options && rx_data[5:4] == 0 && !rx_data[0]) |=> !(new_tx_data && tx_data == 8'h5a));

  // Plan NL-506. Corner cases none.
  // Referenced plan signals: main_sm, rx_data, new_rx_data, write_op, int_write, tx_data, new_tx_data, tx_busy.
  // Intent: [property] in uart_parser, that when a valid text write command (W or w, space 0x20 or tab 0x09, 1 to 2 ASCII hex digits, space or tab, 1 to 4 ASCII hex digits, and CR 0x0D or LF 0x0A) is received on rx_data with single-cycle non-consecutive new_rx_data pulses while main_sm is in IDLE and no TX response is active, uart_parser does not assert new_tx_data or transmit any response byte on tx_data for that write command. Signals: main_sm, rx_data, new_rx_data, write_op, int_write, tx_data, new_tx_data, tx_busy. Source: spec 4.2.2. Env: ENV-1, ENV-2, ENV-4, ENV-7, ENV-9, ENV-11, ENV-13. Check: none.
  a_NL_506_1: assert property (@(posedge clock) disable iff (reset)
    good_text_eol && write_command |=> write_req && int_req && int_address == expected_address && int_wr_data == expected_write);

  // Plan NL-547. Corner cases none.
  // Referenced plan signals: main_sm, tx_sm, rx_data, new_rx_data, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy, send_stat_flag.
  // Intent: [property] in uart_parser, that when a binary NOP command (initial 0x00, Byte 2 with bits [5:4] = 00 and unused bits [7:6] and [3:2] = 0, 16-bit address, and length byte, with single-cycle non-consecutive new_rx_data pulses and no new_rx_data while tx_busy or new_tx_data is high) is received while main_sm is in IDLE, no int_req, int_read, or int_write is asserted, and tx_sm eventually transmits 0x5A on tx_data with new_tx_data if and only if Byte 2 bit [0] = 1. Signals: main_sm, tx_sm, rx_data, new_rx_data, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy, send_stat_flag. Source: spec 4.3, 4.3.3, 5.3, 8. Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7, ENV-9, ENV-11, ENV-12. Check: none.
  // Interpretation: Five-byte NOP candidate. RTL completes the command receive path at Byte 2; the following bytes are parsed independently.
  a_NL_547_1: assert property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte) |-> bus_idle);

  // Plan NL-547. Corner cases none.
  // Referenced plan signals: main_sm, tx_sm, rx_data, new_rx_data, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy, send_stat_flag.
  // Intent: [property] in uart_parser, that when a binary NOP command (initial 0x00, Byte 2 with bits [5:4] = 00 and unused bits [7:6] and [3:2] = 0, 16-bit address, and length byte, with single-cycle non-consecutive new_rx_data pulses and no new_rx_data while tx_busy or new_tx_data is high) is received while main_sm is in IDLE, no int_req, int_read, or int_write is asserted, and tx_sm eventually transmits 0x5A on tx_data with new_tx_data if and only if Byte 2 bit [0] = 1. Signals: main_sm, tx_sm, rx_data, new_rx_data, int_req, int_read, int_write, tx_data, new_tx_data, tx_busy, send_stat_flag. Source: spec 4.3, 4.3.3, 5.3, 8. Env: ENV-1, ENV-2, ENV-4, ENV-6, ENV-7, ENV-9, ENV-11, ENV-12. Check: none.
  // Interpretation: Five-byte NOP candidate. RTL completes the command receive path at Byte 2; the following bytes are parsed independently.
  a_NL_547_2: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 |=> new_tx_data == $past(rx_data[0]));

  // Plan NL-564. Corner cases none.
  // Referenced plan signals: clock, reset, write_req, int_req, int_gnt.
  // Intent: [property] in uart_parser, that while reset is deasserted, when write_req is high and int_gnt is low on a clock edge, write_req and int_req remain high on the next clock edge. Signals: clock, reset, write_req, int_req, int_gnt. Source: spec 3.2, 5.2, 8. Env: ENV-1, ENV-2, ENV-4, ENV-7. Check: none.
  a_NL_564_1: assert property (@(posedge clock) disable iff (reset)
    write_req && !int_gnt |=> write_req && int_req);

  // Plan NL-565. Corner cases none.
  // Referenced plan signals: clock, reset, main_sm, rx_data, new_rx_data, write_req.
  // Intent: [property] in uart_parser, that while reset is deasserted and write_req is low, when starting with main_sm in IDLE a binary NOP command (Byte 1 = 0x00, Byte 2 with bits [5:4] = 00 and unused bits [7:6] and [3:2] = 0, followed by Bytes 3 to 5) is received on rx_data with single-cycle non-consecutive new_rx_data, write_req remains low throughout the command and on the clock cycles following Byte 5. Signals: clock, reset, main_sm, rx_data, new_rx_data, write_req. Source: spec 4.3, 4.3.3. Env: ENV-1, ENV-2, ENV-4, ENV-7, ENV-9, ENV-12. Check: none.
  // Interpretation: Five-byte NOP candidate. RTL completes the command receive path at Byte 2; the following bytes are parsed independently.
  a_NL_565_1: assert property (@(posedge clock) disable iff (reset)
    (nop_start ##1 next_rx_byte ##1 next_rx_byte ##1 next_rx_byte) |-> !write_req && !int_write);
