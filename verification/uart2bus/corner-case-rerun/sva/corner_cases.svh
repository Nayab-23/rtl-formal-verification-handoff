  // Plan V-CC-1. Corner cases CC-1.
  // Referenced plan signals: write_req, int_req, int_gnt, rx_data, new_rx_data, data_param, int_write.
  // Intent: 'Open: during a binary WRITE, after one payload byte has set the single pending write request (write_req, int_req = 1; limit: 1 pending write request, structure: write_req, 1 bit; data_param, 8 bits) while int_gnt stays 0, if the next payload byte arrives on rx_data/new_rx_data before the first write is granted, the required behavior (overwrite data_param, drop, stall, or error) must be decided.'
  // Interpretation: Pending-data preservation candidate. The payload branch has priority and can overwrite stalled data.
  a_V_CC_1_1: assert property (@(posedge clock) disable iff (reset)
    bin_payload && stalled && write_req |=> write_req && $stable({int_wr_data,int_address}));

  // Plan V-CC-2. Corner cases CC-2.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, int_read, int_gnt.
  // Intent: 'Open: after a binary READ with auto-increment enabled (Byte 2 bit [1] = 0) starts at int_address = 0xFFFF (16-bit limit, structure: int_address, 16 bits; parameter AW = 16) with length >= 2 and the first read is granted by int_gnt, the required int_address behavior on the second read (wrap to 0x0000, saturate at 0xFFFF, or error) must be decided.'
  // Interpretation: Uses modulo-65536 as candidate policy. Keep the address-policy question open.
  a_V_CC_2_1: assert property (@(posedge clock) disable iff (reset)
    binary && reading && !hold_address && int_read && int_address == 16'hffff && bus_count + 9'd1 < length_count |=> strong((int_read && int_address == 0)[->1]));

  // Plan V-CC-3. Corner cases CC-3.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, int_write, int_gnt.
  // Intent: 'Open: after a binary WRITE with auto-increment enabled (Byte 2 bit [1] = 0) starts at int_address = 0xFFFF (16-bit limit, structure: int_address, 16 bits; parameter AW = 16) with length >= 2 and the first write is granted by int_gnt, the required int_address behavior on the second write (wrap to 0x0000, saturate at 0xFFFF, or error) must be decided.'
  // Interpretation: Uses modulo-65536 as candidate policy. Keep the address-policy question open.
  a_V_CC_3_1: assert property (@(posedge clock) disable iff (reset)
    binary && writing && !hold_address && int_write && int_address == 16'hffff && bus_count + 9'd1 < length_count |=> int_address == 0);

  // Plan V-CC-4. Corner cases CC-4.
  // Referenced plan signals: int_address, addr_param, bin_byte_count, bin_last_byte, addr_auto_inc, int_read, int_write, int_gnt.
  // Intent: 'After a 256-byte (length = 0) binary READ or binary WRITE with auto-increment enabled starts at 0x0000 or 0xFF00 (ending exactly at the 16-bit maximum 0xFFFF, structure: int_address, 16 bits; bin_byte_count, 8 bits), all 256 granted transfers increment int_address consecutively by 1 through 0x00FF or 0xFFFF with bin_last_byte marking the 256th transfer and no transfer lost or duplicated.'
  // Interpretation: Address and upper count checks. Exact completion checks are shared with the 256-byte read/write cases.
  a_V_CC_4_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && length_count == 256 && expected_address inside {16'h0,16'hff00} && xfer |-> coherent_bus && bus_count < 256);

  // Plan V-CC-5. Corner cases CC-4.
  // Referenced plan signals: int_address, addr_param, bin_byte_count, bin_last_byte, addr_auto_inc, int_read, int_write, int_gnt.
  // Intent: 'Open: after a 256-byte (length = 0) binary READ or binary WRITE with auto-increment enabled starts at 0xFF80 and runs across the 16-bit address limit 0xFFFF mid-transfer (structure: int_address, 16 bits; bin_byte_count, 8 bits), whether int_address wraps to 0x0000 or saturates at 0xFFFF for the remaining transfers must be decided.'
  a_V_CC_5_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && length_count == 256 && expected_address == 16'hff80 && xfer |-> int_address == bus_address);

  // Plan V-CC-6. Corner cases CC-5.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_rd_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser issues exactly 256 bus reads (int_read) and transmits exactly 256 raw binary bytes on tx_data/new_tx_data with bin_last_byte indicating the 256th byte, followed by 0x5A if Byte 2 bit [0] = 1 (send_stat_flag) and no extra byte if Byte 2 bit [0] = 0.'
  a_V_CC_6_1: assert property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1 && rx_data == 0 |=> s_eventually checked_completion);

  // Plan V-CC-6. Corner cases CC-5.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_rd_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser issues exactly 256 bus reads (int_read) and transmits exactly 256 raw binary bytes on tx_data/new_tx_data with bin_last_byte indicating the 256th byte, followed by 0x5A if Byte 2 bit [0] = 1 (send_stat_flag) and no extra byte if Byte 2 bit [0] = 0.'
  a_V_CC_6_2: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count == 256 && xfer |-> coherent_bus);

  // Plan V-CC-6. Corner cases CC-5.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_rd_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser issues exactly 256 bus reads (int_read) and transmits exactly 256 raw binary bytes on tx_data/new_tx_data with bin_last_byte indicating the 256th byte, followed by 0x5A if Byte 2 bit [0] = 1 (send_stat_flag) and no extra byte if Byte 2 bit [0] = 0.'
  a_V_CC_6_3: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count == 256 && new_tx_data |-> coherent_tx);

  // Plan V-CC-6. Corner cases CC-5.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_rd_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser issues exactly 256 bus reads (int_read) and transmits exactly 256 raw binary bytes on tx_data/new_tx_data with bin_last_byte indicating the 256th byte, followed by 0x5A if Byte 2 bit [0] = 1 (send_stat_flag) and no extra byte if Byte 2 bit [0] = 0.'
  a_V_CC_6_4: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count == 256 && tx_end_p && tx_count <= 256 |-> bin_last_byte == (tx_count == 256));

  // Plan V-CC-7. Corner cases CC-6.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary WRITE command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE followed by 256 payload bytes, uart_parser issues exactly 256 bus writes (int_write) carrying those 256 bytes unchanged with bin_last_byte indicating the 256th byte, followed by 0x5A on tx_data/new_tx_data if Byte 2 bit [0] = 1 (send_stat_flag) and no TX byte if Byte 2 bit [0] = 0.'
  a_V_CC_7_1: assert property (@(posedge clock) disable iff (reset)
    last_write && length_count == 256 |=> s_eventually checked_completion);

  // Plan V-CC-7. Corner cases CC-6.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary WRITE command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE followed by 256 payload bytes, uart_parser issues exactly 256 bus writes (int_write) carrying those 256 bytes unchanged with bin_last_byte indicating the 256th byte, followed by 0x5A on tx_data/new_tx_data if Byte 2 bit [0] = 1 (send_stat_flag) and no TX byte if Byte 2 bit [0] = 0.'
  a_V_CC_7_2: assert property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && length_count == 256 && xfer |-> coherent_bus);

  // Plan V-CC-7. Corner cases CC-6.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary WRITE command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE followed by 256 payload bytes, uart_parser issues exactly 256 bus writes (int_write) carrying those 256 bytes unchanged with bin_last_byte indicating the 256th byte, followed by 0x5A on tx_data/new_tx_data if Byte 2 bit [0] = 1 (send_stat_flag) and no TX byte if Byte 2 bit [0] = 0.'
  a_V_CC_7_3: assert property (@(posedge clock) disable iff (reset)
    payload_byte && length_count == 256 |-> bin_last_byte == last_write);

  // Plan V-CC-7. Corner cases CC-6.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_write, int_wr_data, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary WRITE command header with length = 0 (representing 256 bytes, structure: bin_byte_count, 8 bits) is received in IDLE followed by 256 payload bytes, uart_parser issues exactly 256 bus writes (int_write) carrying those 256 bytes unchanged with bin_last_byte indicating the 256th byte, followed by 0x5A on tx_data/new_tx_data if Byte 2 bit [0] = 1 (send_stat_flag) and no TX byte if Byte 2 bit [0] = 0.'
  a_V_CC_7_4: assert property (@(posedge clock) disable iff (reset)
    binary && writing && pending_xfer && length_count == 256 && new_tx_data |-> coherent_tx);

  // Plan V-CC-8. Corner cases CC-7.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ or binary WRITE command header with minimum length = 1 or maximum non-zero length = 255 (0xFF, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser performs exactly 1 or 255 bus transfers respectively (never off-by-one and never treating 255 as 256), with bin_last_byte accurate at the final byte and one step before it, followed by 0x5A if and only if Byte 2 bit [0] = 1.'
  a_V_CC_8_1: assert property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1 && rx_data inside {8'd1,8'd255} |=> s_eventually checked_completion);

  // Plan V-CC-8. Corner cases CC-7.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ or binary WRITE command header with minimum length = 1 or maximum non-zero length = 255 (0xFF, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser performs exactly 1 or 255 bus transfers respectively (never off-by-one and never treating 255 as 256), with bin_last_byte accurate at the final byte and one step before it, followed by 0x5A if and only if Byte 2 bit [0] = 1.'
  a_V_CC_8_2: assert property (@(posedge clock) disable iff (reset)
    last_write && length_count inside {9'd1,9'd255} |=> s_eventually checked_completion);

  // Plan V-CC-8. Corner cases CC-7.
  // Referenced plan signals: rx_data, new_rx_data, bin_byte_count, bin_last_byte, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'After a binary READ or binary WRITE command header with minimum length = 1 or maximum non-zero length = 255 (0xFF, structure: bin_byte_count, 8 bits) is received in IDLE, uart_parser performs exactly 1 or 255 bus transfers respectively (never off-by-one and never treating 255 as 256), with bin_last_byte accurate at the final byte and one step before it, followed by 0x5A if and only if Byte 2 bit [0] = 1.'
  a_V_CC_8_3: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && length_count inside {9'd1,9'd255} && xfer |-> coherent_bus);

  // Plan V-CC-9. Corner cases CC-8.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, int_address, main_sm.
  // Intent: 'Open: after entering a text READ or text WRITE command, when the address field supplies 0 hex digits, 1 hex digit, or more than 4 hex digits (e.g., 5 digits, exceeding 16-bit addr_param capacity; structure: addr_param, 16 bits) before CR or LF, the required behavior (zero-extend, keep least-significant 4 hex digits, or reject as illegal syntax) must be decided.'
  a_V_CC_9_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm inside {MAIN_WHITE2,MAIN_ADDR} && address_digits == 0 |=> bus_idle);

  // Plan V-CC-9. Corner cases CC-8.
  // Referenced plan signals: rx_data, new_rx_data, addr_param, int_address, main_sm.
  // Intent: 'Open: after entering a text READ or text WRITE command, when the address field supplies 0 hex digits, 1 hex digit, or more than 4 hex digits (e.g., 5 digits, exceeding 16-bit addr_param capacity; structure: addr_param, 16 bits) before CR or LF, the required behavior (zero-extend, keep least-significant 4 hex digits, or reject as illegal syntax) must be decided.'
  a_V_CC_9_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_ADDR && address_digits inside {3'd1,3'd5} |=> int_address == $past(addr_param));

  // Plan V-CC-10. Corner cases CC-9.
  // Referenced plan signals: rx_data, new_rx_data, data_param, int_wr_data, main_sm.
  // Intent: 'Open: after entering a text WRITE command, when the data byte field supplies 0 hex digits, 1 hex digit, or more than 2 hex digits (e.g., 3 digits, exceeding 8-bit data_param capacity; structure: data_param, 8 bits), the required behavior (zero-extend, keep least-significant 2 hex digits, or reject as illegal syntax) must be decided.'
  a_V_CC_10_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm == MAIN_DATA && data_digits inside {3'd1,3'd3} |=> $stable(data_param));

  // Plan V-CC-10. Corner cases CC-9.
  // Referenced plan signals: rx_data, new_rx_data, data_param, int_wr_data, main_sm.
  // Intent: 'Open: after entering a text WRITE command, when the data byte field supplies 0 hex digits, 1 hex digit, or more than 2 hex digits (e.g., 3 digits, exceeding 8-bit data_param capacity; structure: data_param, 8 bits), the required behavior (zero-extend, keep least-significant 2 hex digits, or reject as illegal syntax) must be decided.'
  a_V_CC_10_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && eol && main_sm == MAIN_WHITE1 && data_digits == 0 |=> bus_idle);

  // Plan V-CC-11. Corner cases CC-10.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_address.
  // Intent: After receiving R or r in IDLE, when multiple consecutive space (0x20) and tab (0x09) bytes arrive in Field 2 followed by a valid hexadecimal address and CR or LF, uart_parser accepts the text READ command and issues one bus read at the parsed address.
  a_V_CC_11_1: assert property (@(posedge clock) disable iff (reset)
    good_text_eol && !write_command && separator_count > 1 |=> read_req && int_address == expected_address);

  // Plan V-CC-12. Corner cases CC-10.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req.
  // Intent: 'Open: whether multiple consecutive space/tab bytes are accepted in text WRITE Fields 2 and 4, and whether leading whitespace in IDLE or trailing whitespace before CR/LF is accepted or treated as an illegal sequence, must be decided.'
  a_V_CC_12_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm inside {MAIN_WHITE1,MAIN_WHITE2} |=> $stable(main_sm));

  // Plan V-CC-12. Corner cases CC-10.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req.
  // Intent: 'Open: whether multiple consecutive space/tab bytes are accepted in text WRITE Fields 2 and 4, and whether leading whitespace in IDLE or trailing whitespace before CR/LF is accepted or treated as an illegal sequence, must be decided.'
  a_V_CC_12_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && ws && main_sm inside {MAIN_IDLE,MAIN_ADDR} |=> main_sm == MAIN_EOL);

  // Plan V-CC-13. Corner cases CC-11.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: 'Open: when the first byte of a second command (text-to-text, binary-to-binary, text-to-binary, binary-to-text, or binary NOP to binary READ/WRITE) arrives on rx_data/new_rx_data on the clock cycle immediately after the previous command finishes with zero idle cycles between them, whether uart_parser must accept and execute both commands without loss must be decided.'
  a_V_CC_13_1: assert property (@(posedge clock) disable iff (reset)
    checked_completion ##1 command_start |=> strong(checked_completion[->1]));

  // Plan V-CC-14. Corner cases CC-12.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req.
  // Intent: 'Open: after a valid text READ or text WRITE command ends with CR (0x0D) and is immediately followed by LF (0x0A) (CRLF) and then another valid text or binary command, whether LF received in IDLE is silently ignored so the next command executes normally or enters the end-of-line wait state must be decided.'
  a_V_CC_14_1: assert property (@(posedge clock) disable iff (reset)
    (checked_completion && !binary) ##1 (new_rx_data && rx_data == 8'h0a && main_sm == MAIN_IDLE) |=> main_sm == MAIN_IDLE && bus_idle);

  // Plan V-CC-15. Corner cases CC-13.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write, int_address, int_wr_data.
  // Intent: After a text or binary read/write command raises int_req while int_gnt remains deasserted for multiple consecutive clock cycles, int_req stays asserted continuously with no int_read or int_write strobe until int_gnt finally asserts, at which point exactly one one-cycle int_read or int_write strobe is issued.
  a_V_CC_15_1: assert property (@(posedge clock) disable iff (reset)
    (stalled)[*2] |=> int_req);

  // Plan V-CC-15. Corner cases CC-13.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write, int_address, int_wr_data.
  // Intent: After a text or binary read/write command raises int_req while int_gnt remains deasserted for multiple consecutive clock cycles, int_req stays asserted continuously with no int_read or int_write strobe until int_gnt finally asserts, at which point exactly one one-cycle int_read or int_write strobe is issued.
  a_V_CC_15_2: assert property (@(posedge clock) disable iff (reset)
    stalled |=> !xfer);

  // Plan V-CC-15. Corner cases CC-13.
  // Referenced plan signals: int_req, int_gnt, int_read, int_write, int_address, int_wr_data.
  // Intent: After a text or binary read/write command raises int_req while int_gnt remains deasserted for multiple consecutive clock cycles, int_req stays asserted continuously with no int_read or int_write strobe until int_gnt finally asserts, at which point exactly one one-cycle int_read or int_write strobe is issued.
  a_V_CC_15_3: assert property (@(posedge clock) disable iff (reset)
    (stalled)[*2] ##1 (int_req && int_gnt) |=> xfer ##1 !xfer);

  // Plan V-CC-16. Corner cases CC-14.
  // Referenced plan signals: rx_data, new_rx_data, tx_busy, tx_sm, main_sm, tx_data, new_tx_data.
  // Intent: 'Open: while tx_sm is still transmitting a 4-byte text read response, a multi-byte binary read response, or a 0x5A ACK byte (tx_busy active), if new RX bytes arrive on rx_data/new_rx_data, whether main_sm accepts the new command concurrently without corrupting TX or ignores/rejects RX input must be decided.'
  a_V_CC_16_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && tx_busy && tx_sm != TX_IDLE |=> $stable(main_sm));

  // Plan V-CC-17. Corner cases CC-15.
  // Referenced plan signals: rx_data, new_rx_data, int_req, int_gnt, read_req, write_req, addr_param, data_param, main_sm.
  // Intent: 'Open: while a previous text read or text write bus request is still pending (int_req = 1, int_gnt = 0), if a new text or binary command begins arriving on rx_data/new_rx_data, whether addr_param, data_param, read_req, and write_req are preserved until granted or overwritten must be decided.'
  a_V_CC_17_1: assert property (@(posedge clock) disable iff (reset)
    stalled && !binary && command_start |=> $stable({addr_param,data_param,read_req,write_req}));

  // Plan V-CC-18. Corner cases CC-16.
  // Referenced plan signals: tx_busy, tx_end_p, new_tx_data, tx_data, tx_sm.
  // Intent: 'Open: when tx_busy is already high at the moment uart_parser finishes a read or ACK-enabled command and needs to transmit the first response byte or 0x5A ACK byte, whether tx_sm waits for tx_busy to deassert (or tx_end_p) before asserting new_tx_data must be decided.'
  // Interpretation: Wait-for-idle candidate. RTL TX_IDLE can launch with tx_busy already asserted.
  a_V_CC_18_1: assert property (@(posedge clock) disable iff (reset)
    tx_busy |-> !new_tx_data);

  // Plan V-CC-19. Corner cases CC-17.
  // Referenced plan signals: int_req, int_gnt, int_read, int_rd_data, tx_data, new_tx_data, tx_busy, tx_end_p, bin_byte_count.
  // Intent: During a multi-byte binary READ, after Byte 5 triggers the first bus read request and that byte is granted, sampled, and sent to UART TX, each subsequent bus read request (int_req, int_read) is issued only after the previous read byte finishes UART TX (tx_end_p), properly interleaving bus reads and TX serialization through the final byte.
  a_V_CC_19_1: assert property (@(posedge clock) disable iff (reset)
    length_byte && opcode == 1 |=> read_req);

  // Plan V-CC-19. Corner cases CC-17.
  // Referenced plan signals: int_req, int_gnt, int_read, int_rd_data, tx_data, new_tx_data, tx_busy, tx_end_p, bin_byte_count.
  // Intent: During a multi-byte binary READ, after Byte 5 triggers the first bus read request and that byte is granted, sampled, and sent to UART TX, each subsequent bus read request (int_req, int_read) is issued only after the previous read byte finishes UART TX (tx_end_p), properly interleaving bus reads and TX serialization through the final byte.
  a_V_CC_19_2: assert property (@(posedge clock) disable iff (reset)
    read_next |=> read_req);

  // Plan V-CC-19. Corner cases CC-17.
  // Referenced plan signals: int_req, int_gnt, int_read, int_rd_data, tx_data, new_tx_data, tx_busy, tx_end_p, bin_byte_count.
  // Intent: During a multi-byte binary READ, after Byte 5 triggers the first bus read request and that byte is granted, sampled, and sent to UART TX, each subsequent bus read request (int_req, int_read) is issued only after the previous read byte finishes UART TX (tx_end_p), properly interleaving bus reads and TX serialization through the final byte.
  a_V_CC_19_3: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && bus_count != 0 && tx_count < bus_count |-> !read_req && !int_read);

  // Plan V-CC-20. Corner cases CC-17.
  // Referenced plan signals: int_req, int_read, tx_data, new_tx_data, tx_busy, tx_end_p, rx_data, new_rx_data, main_sm.
  // Intent: 'Open: during a multi-byte binary READ where UART TX serialization alternates with bus read requests/grants, if unrelated RX bytes arrive concurrently on rx_data/new_rx_data, whether those RX bytes are ignored or alter main_sm or the ongoing binary READ must be decided.'
  a_V_CC_20_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && reading && new_rx_data && tx_busy |=> $stable(main_sm));

  // Plan V-CC-21. Corner cases CC-18.
  // Referenced plan signals: main_sm, addr_auto_inc, send_stat_flag, bin_read_op, bin_write_op, read_op, write_op, int_address, tx_data, new_tx_data.
  // Intent: After executing a binary WRITE with auto-increment disabled (bit [1] = 1) and ACK enabled (bit [0] = 1), immediately followed after completion by a binary READ with auto-increment enabled (bit [1] = 0) and ACK disabled (bit [0] = 0), then a text READ, and then a text WRITE, each command uses only its own mode, auto-increment option (addr_auto_inc), and ACK option (send_stat_flag) with no stale mode or option persisting from an earlier command.
  a_V_CC_21_1: assert property (@(posedge clock) disable iff (reset)
    checked_completion && binary && writing && hold_address && request_ack ##[1:$] (checked_completion && binary && reading && !hold_address && !request_ack) ##[1:$] (checked_completion && !binary && reading) ##[1:$] (checked_completion && !binary && writing) |-> command_matches);

  // Plan V-CC-21. Corner cases CC-18.
  // Referenced plan signals: main_sm, addr_auto_inc, send_stat_flag, bin_read_op, bin_write_op, read_op, write_op, int_address, tx_data, new_tx_data.
  // Intent: After executing a binary WRITE with auto-increment disabled (bit [1] = 1) and ACK enabled (bit [0] = 1), immediately followed after completion by a binary READ with auto-increment enabled (bit [1] = 0) and ACK disabled (bit [0] = 0), then a text READ, and then a text WRITE, each command uses only its own mode, auto-increment option (addr_auto_inc), and ACK option (send_stat_flag) with no stale mode or option persisting from an earlier command.
  a_V_CC_21_2: assert property (@(posedge clock) disable iff (reset)
    options && valid_options |=> addr_auto_inc == !$past(rx_data[1]) && send_stat_flag == $past(rx_data[0]));

  // Plan V-CC-22. Corner cases CC-19.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write.
  // Intent: After entering a text READ or text WRITE command from IDLE (so main_sm is not in IDLE), when a 0x00 byte arrives on rx_data/new_rx_data, uart_parser does not enter binary mode; instead it treats 0x00 as an illegal character, enters the end-of-line wait state, ignores input until CR or LF without issuing any bus request, and then returns to IDLE where a subsequent valid command executes normally.
  a_V_CC_22_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse && rx_data == 0 |=> main_sm == MAIN_EOL && bus_idle);

  // Plan V-CC-23. Corner cases CC-20.
  // Referenced plan signals: reset, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data, bin_byte_count, read_req, write_req.
  // Intent: When asynchronous active-high reset asserts mid-text command parse, mid-binary header or payload reception, while int_req is waiting for int_gnt, on the cycle int_read is asserted before int_rd_data is sampled, or mid-TX response/ACK transmission, parser state (main_sm, tx_sm), bin_byte_count, and handshake control outputs (int_req, int_read, int_write, new_tx_data) are initialized immediately, and after reset deasserts normal text and binary commands execute with no leftover request or stale TX byte.
  // Interpretation: Sampled reset observation. Asynchronous edge behavior and full recovery also require the reset witness scenarios.
  a_V_CC_23_1: assert property (@(posedge clock)
    (reset_activity && !reset) ##1 reset |=> reset_ok);

  // Plan V-CC-24. Corner cases CC-21.
  // Referenced plan signals: int_gnt, int_req, int_read, int_write, new_rx_data, read_req, write_req.
  // Intent: 'Open: when int_gnt is already asserted (e.g., tied high per §3.2) on the exact clock cycle a bus read or write request is generated by text EOL, binary READ Byte 5, or a binary WRITE payload byte, the exact cycle relationship between int_req assertion/deassertion and the one-cycle int_read or int_write strobe must be decided.'
  a_V_CC_24_1: assert property (@(posedge clock) disable iff (reset)
    req_start && int_gnt |=> int_req ##1 xfer ##1 !xfer);

  // Plan V-CC-25. Corner cases CC-22.
  // Referenced plan signals: int_gnt, new_rx_data, tx_busy, tx_end_p, int_write, int_read, int_req.
  // Intent: 'Open: when int_gnt asserts on the exact same clock cycle as new_rx_data delivering the next binary WRITE payload byte, or on the exact same clock cycle as tx_end_p during a binary READ, the required priority and sequencing so no transfer is lost or corrupted must be decided.'
  // Interpretation: Preserve both the granted transfer and the newly generated request. RTL gives new-request generation priority over grant.
  a_V_CC_25_1: assert property (@(posedge clock) disable iff (reset)
    bin_payload && int_gnt && write_req |=> int_write && write_req);

  // Plan V-CC-25. Corner cases CC-22.
  // Referenced plan signals: int_gnt, new_rx_data, tx_busy, tx_end_p, int_write, int_read, int_req.
  // Intent: 'Open: when int_gnt asserts on the exact same clock cycle as new_rx_data delivering the next binary WRITE payload byte, or on the exact same clock cycle as tx_end_p during a binary READ, the required priority and sequencing so no transfer is lost or corrupted must be decided.'
  // Interpretation: Preserve both the granted transfer and the newly generated request. RTL gives new-request generation priority over grant.
  a_V_CC_25_2: assert property (@(posedge clock) disable iff (reset)
    read_next && int_gnt && read_req |=> int_read && read_req);

  // Plan V-CC-26. Corner cases CC-23.
  // Referenced plan signals: rx_data, new_rx_data, int_req, int_gnt, int_write, tx_data, new_tx_data, send_stat_flag, bin_last_byte.
  // Intent: 'Open: in a binary WRITE with ACK enabled (Byte 2 bit [0] = 1), when the final payload byte (bin_last_byte) is received while int_gnt is low (bus write stalled), whether 0x5A ACK transmission on tx_data/new_tx_data starts upon payload reception or waits until the final bus write is granted by int_gnt must be decided.'
  // Interpretation: Candidate requires ACK to wait for final bus grant. RTL can launch ACK on payload arrival.
  a_V_CC_26_1: assert property (@(posedge clock) disable iff (reset)
    bin_payload && bin_last_byte && send_stat_flag && !int_gnt |=> !new_tx_data until int_write);

  // Plan V-CC-27. Corner cases CC-24.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: When an illegal character or invalid syntax occurs in text mode (in IDLE, in a whitespace field, in the data field, or in the address field), followed by extra garbage characters, then CR (0x0D) or LF (0x0A), and then a valid text READ, text WRITE, or binary command, uart_parser ignores all bytes through CR/LF without issuing any bus transaction or TX output, returns to IDLE on CR/LF, and executes the following valid command correctly.
  a_V_CC_27_1: assert property (@(posedge clock) disable iff (reset)
    intended_bad_line |=> main_sm == MAIN_EOL && bus_idle && !new_tx_data);

  // Plan V-CC-27. Corner cases CC-24.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: When an illegal character or invalid syntax occurs in text mode (in IDLE, in a whitespace field, in the data field, or in the address field), followed by extra garbage characters, then CR (0x0D) or LF (0x0A), and then a valid text READ, text WRITE, or binary command, uart_parser ignores all bytes through CR/LF without issuing any bus transaction or TX output, returns to IDLE on CR/LF, and executes the following valid command correctly.
  a_V_CC_27_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && main_sm == MAIN_EOL && eol |=> main_sm == MAIN_IDLE && bus_idle);

  // Plan V-CC-28. Corner cases CC-25.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: 'Open: after receiving 0x00 in IDLE followed by Byte 2 with undefined command type bits [5:4] = 11, the required parser behavior and recovery for subsequent normal commands must be decided.'
  // Interpretation: Immediate recovery candidate. RTL enters MAIN_BIN_ADRH for opcode 11.
  a_V_CC_28_1: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 3 |=> !bin_read_op && !bin_write_op && bus_idle);

  // Plan V-CC-28. Corner cases CC-25.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: 'Open: after receiving 0x00 in IDLE followed by Byte 2 with undefined command type bits [5:4] = 11, the required parser behavior and recovery for subsequent normal commands must be decided.'
  // Interpretation: Immediate recovery candidate. RTL enters MAIN_BIN_ADRH for opcode 11.
  a_V_CC_28_2: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 3 |=> main_sm == MAIN_IDLE);

  // Plan V-CC-29. Corner cases CC-26.
  // Referenced plan signals: int_gnt, int_req, read_req, write_req, int_read, int_write.
  // Intent: While no read or write request is pending (int_req = 0, read_req = 0, write_req = 0), when int_gnt asserts spuriously for one or more cycles, neither int_read nor int_write is asserted.
  a_V_CC_29_1: assert property (@(posedge clock) disable iff (reset)
    int_gnt && !read_req && !write_req && !int_req |=> !xfer);

  // Plan V-CC-30. Corner cases CC-27.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, int_req, int_read, int_write, tx_data, new_tx_data, send_stat_flag.
  // Intent: 'Open: when a binary NOP command (Byte 2 bits [5:4] = 00) is sent with non-zero address bytes (Bytes 3..4) and non-zero length byte (Byte 5), while no bus transaction may occur and 0x5A is transmitted iff bit [0] = 1, whether main_sm consumes Bytes 3..5 before returning to IDLE and transmitting 0x5A or completes immediately after Byte 2 must be decided.'
  // Interpretation: Two-byte NOP interpretation. Additional nonzero traffic is kept as an observation with COV-34. Five-byte consumption policy remains open.
  a_V_CC_30_1: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] == 0 |=> main_sm == MAIN_IDLE && bus_idle && (new_tx_data == $past(rx_data[0])) && (!new_tx_data || tx_data == 8'h5a));

  // Plan V-CC-31. Corner cases CC-28.
  // Referenced plan signals: rx_data, new_rx_data, main_sm, bin_read_op, bin_write_op, addr_auto_inc, send_stat_flag.
  // Intent: 'Open: when a binary NOP, READ, or WRITE command has unused/reserved Byte 2 bits [7:6] or [3:2] set to non-zero values, whether those bits are ignored or treated as an error must be decided.'
  a_V_CC_31_1: assert property (@(posedge clock) disable iff (reset)
    options && rx_data[5:4] != 3 && {rx_data[7:6],rx_data[3:2]} != 0 |=> addr_auto_inc == !$past(rx_data[1]) && send_stat_flag == $past(rx_data[0]) && bin_read_op == ($past(rx_data[5:4]) == 1) && bin_write_op == ($past(rx_data[5:4]) == 2));

  // Plan V-CC-32. Corner cases CC-29.
  // Referenced plan signals: int_address, addr_param, addr_auto_inc, bin_byte_count, int_read, int_write, int_gnt.
  // Intent: After receiving a multi-byte binary READ or binary WRITE command (including length = 2, length = 255, and length = 0 for 256 bytes) with auto-increment disabled (Byte 2 bit [1] = 1), int_address equals the initial parsed 16-bit address on every granted int_read or int_write strobe without incrementing.
  a_V_CC_32_1: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && hold_address && xfer |-> int_address == expected_address);

  // Plan V-CC-33. Corner cases CC-30.
  // Referenced plan signals: int_rd_data, tx_nibble, tx_char, tx_data, new_tx_data.
  // Intent: 'After text READ commands return int_rd_data boundary values 0x00, 0x09, 0x9A, 0xAF, and 0xFF spanning all hex nibble boundaries (structure: tx_nibble, 4 bits; int_rd_data, 8 bits), uart_parser transmits the exact uppercase ASCII hex characters followed by CR (0x0D) and LF (0x0A) on tx_data with new_tx_data.'
  a_V_CC_33_1: assert property (@(posedge clock) disable iff (reset)
    !binary && reading && read_flow && new_tx_data && expected_read inside {8'h00,8'h09,8'h9a,8'haf,8'hff} |-> coherent_tx);

  // Plan V-CC-34. Corner cases CC-31.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, addr_param, data_param, main_sm.
  // Intent: When text READ and text WRITE commands use both upper and lower case command letters (R, r, W, w) and mixed-case hex digits (0-9, A-F, a-f), data_in_hex_range accepts all valid hex digits into addr_param and data_param, whereas immediately adjacent non-hex ASCII codes (0x2F, 0x3A, 0x40, 0x47, 0x60, 0x67) in hex fields are rejected and transition main_sm to the end-of-line wait state until CR or LF.
  a_V_CC_34_1: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse |-> data_in_hex_range == hex_byte);

  // Plan V-CC-34. Corner cases CC-31.
  // Referenced plan signals: rx_data, new_rx_data, data_in_hex_range, data_nibble, addr_param, data_param, main_sm.
  // Intent: When text READ and text WRITE commands use both upper and lower case command letters (R, r, W, w) and mixed-case hex digits (0-9, A-F, a-f), data_in_hex_range accepts all valid hex digits into addr_param and data_param, whereas immediately adjacent non-hex ASCII codes (0x2F, 0x3A, 0x40, 0x47, 0x60, 0x67) in hex fields are rejected and transition main_sm to the end-of-line wait state until CR or LF.
  a_V_CC_34_2: assert property (@(posedge clock) disable iff (reset)
    new_rx_data && text_parse && rx_data inside {8'h2f,8'h3a,8'h40,8'h47,8'h60,8'h67} |=> main_sm == MAIN_EOL);
