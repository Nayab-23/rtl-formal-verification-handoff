  // V-MM-1 / P151 / MM-1
  // Source §4.1, §4.3, §4.4; MM-1
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL, IDLE, START
  // Intent Programming REGISTER_CONFIG[1:0] == 2'b10 enables transmit operation (state_tx advances from IDLE to START when TX FIFO is non-empty and timeout allows, driving TX SDA/SCL while state_rx remains IDLE), and programming REGISTER_CONFIG[1:0] == 2'b01 enables receive operation (state_rx is enabled while state_tx remains IDLE).
  a_V_MM_1_P151: assert property (@(posedge PCLK) disable iff (!PRESETn)
    ready_to_transmit && !rx_active |=> tx_start && !rx_active);

  // V-MM-1 / P151 / MM-1
  // Source §4.1, §4.3, §4.4; MM-1
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL, IDLE, START
  // Intent Programming REGISTER_CONFIG[1:0] == 2'b10 enables transmit operation (state_tx advances from IDLE to START when TX FIFO is non-empty and timeout allows, driving TX SDA/SCL while state_rx remains IDLE), and programming REGISTER_CONFIG[1:0] == 2'b01 enables receive operation (state_rx is enabled while state_tx remains IDLE).
  a_V_MM_1_P151_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !tx_active |=> !tx_active);

  // V-MM-2 / P36 / MM-2
  // Source §4.2, §6.3, §8; MM-2
  // Corner case IDs none
  // Signals RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.counter, INT_RX, PRDATA
  // Intent Upon completing a valid 32-bit serial reception in RX mode while RX_F_FULL==0, RX_WRITE_ENA (DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en) must assert to push RX_DATA_IN into DUT_FIFO_RX so INT_RX deasserts and an accepted APB read at 0x0000_0004 returns the received word on PRDATA.
  // DEPENDS ON open Vplan wording
  // Uses the RX STOP marker and checks push and APB ordering fragments. Exact independent peer framing requires a resolved line model.
  a_V_MM_2_P36: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) && !rx_f_full |-> strong(rx_push_valid[->1] ##1 !INT_RX));

  // V-MM-2 / P36 / MM-2
  // Source §4.2, §6.3, §8; MM-2
  // Corner case IDs none
  // Signals RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.counter, INT_RX, PRDATA
  // Intent Upon completing a valid 32-bit serial reception in RX mode while RX_F_FULL==0, RX_WRITE_ENA (DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en) must assert to push RX_DATA_IN into DUT_FIFO_RX so INT_RX deasserts and an accepted APB read at 0x0000_0004 returns the received word on PRDATA.
  // DEPENDS ON open Vplan wording
  // Uses the RX STOP marker and checks push and APB ordering fragments. Exact independent peer framing requires a resolved line model.
  a_V_MM_2_P36_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid |-> rx_ordered && PRDATA == rx_data_out);

  // V-MM-3 / P600 / MM-3
  // Source §4.4, §5.4; MM-3
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DELAY_BYTES, DATA1_1
  // Intent In RX mode DELAY_BYTES when count_rx == 2'd1 and count_receive_data == DATA_CONFIG_REG[13:2], count_rx must increment to 2'd2 on posedge PCLK independently of count_tx so RX progresses to DATA1_* and STOP instead of looping in DATA0_*.
  // Diagnostic antecedent follows the RX FSM regardless of mode so the mode swap cannot conceal a secondary defect.
  a_V_MM_3_P600: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == DELAY_BYTES && core_count_rx == 1 && core_count_receive_data == divisor |=> core_count_rx == 2);

  // V-MM-4 / P152 / MM-4
  // Source §4.4; MM-4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, REGISTER_CONFIG, RESPONSE_DATA1_1, RESPONSE_DATA0_1
  // Intent While state_rx == RESPONSE_DATA1_1 and count_receive_data != DATA_CONFIG_REG[13:2], next_state_rx must remain RESPONSE_DATA1_1 and never jump back to RESPONSE_DATA0_1.
  // DEPENDS ON Q3
  a_V_MM_4_P152: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == ACK_D1 && core_count_receive_data != divisor |-> next_rx == ACK_D1);

  // V-MM-5 / P602 / MM-5
  // Source §4.4; MM-5
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_rx, NACK, STOP, IDLE
  // Intent When state_rx branches to NACK from any RX RESPONSE_* state, the RX FSM must execute a dedicated NACK handling arm and transition cleanly to STOP or IDLE with count_receive_data reset to 0 (never 12'd4095) and count_rx cleared to 2'd0.
  // DEPENDS ON Q4
  // The consequence checks recovery state and counters. The existence of a dedicated RTL case arm is a structural review.
  a_V_MM_5_P602: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx == NACK && $rose(core_state_rx == NACK) |-> strong(((core_state_rx inside {STOP,IDLE}) && core_count_receive_data == 0 && core_count_rx == 0)[->1]));

  // V-MM-6 / P199 / MM-6
  // Source §4.4, §5.4; MM-6
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1
  // Intent In RX RESPONSE_* states (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), the acknowledge decision must be sampled from SDA during the active RX frame rather than reusing a stale RESPONSE value left over from a prior TX transfer.
  // DEPENDS ON Q4
  // SCL-high ACK candidate with divisor alignment. Peer SDA drive ownership is not observable at the resolved wire.
  a_V_MM_6_P199: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_ack && SCL && core_count_receive_data == divisor |=> core_RESPONSE == $past(SDA));

  // V-MM-7 / P417 / MM-7
  // Source §4.3; MM-7
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, NACK
  // Intent When TX state_tx exits NACK back to the retried byte phase (CONTROLIN_1, ADDRESS_1, DATA0_1, or DATA1_1), count_send_data must reset to 12'd0 and SDA_OUT must load the first bit of the retried byte on the exit clock edge so the retried byte begins with full valid timing.
  // DEPENDS ON Q5,Q13
  a_V_MM_7_P417: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx inside {6'd2,6'd11,6'd20,6'd29} |=> core_count_send_data == 0);

  // V-MM-7 / P417 / MM-7
  // Source §4.3; MM-7
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, NACK
  // Intent When TX state_tx exits NACK back to the retried byte phase (CONTROLIN_1, ADDRESS_1, DATA0_1, or DATA1_1), count_send_data must reset to 12'd0 and SDA_OUT must load the first bit of the retried byte on the exit clock edge so the retried byte begins with full valid timing.
  // DEPENDS ON Q5,Q13
  a_V_MM_7_P417_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd2 |=> tx_sda == $past(TX_DATA_OUT[7]));

  // V-MM-7 / P417 / MM-7
  // Source §4.3; MM-7
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, NACK
  // Intent When TX state_tx exits NACK back to the retried byte phase (CONTROLIN_1, ADDRESS_1, DATA0_1, or DATA1_1), count_send_data must reset to 12'd0 and SDA_OUT must load the first bit of the retried byte on the exit clock edge so the retried byte begins with full valid timing.
  // DEPENDS ON Q5,Q13
  a_V_MM_7_P417_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd11 |=> tx_sda == $past(TX_DATA_OUT[15]));

  // V-MM-7 / P417 / MM-7
  // Source §4.3; MM-7
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, NACK
  // Intent When TX state_tx exits NACK back to the retried byte phase (CONTROLIN_1, ADDRESS_1, DATA0_1, or DATA1_1), count_send_data must reset to 12'd0 and SDA_OUT must load the first bit of the retried byte on the exit clock edge so the retried byte begins with full valid timing.
  // DEPENDS ON Q5,Q13
  a_V_MM_7_P417_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd20 |=> tx_sda == $past(TX_DATA_OUT[23]));

  // V-MM-7 / P417 / MM-7
  // Source §4.3; MM-7
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, NACK
  // Intent When TX state_tx exits NACK back to the retried byte phase (CONTROLIN_1, ADDRESS_1, DATA0_1, or DATA1_1), count_send_data must reset to 12'd0 and SDA_OUT must load the first bit of the retried byte on the exit clock edge so the retried byte begins with full valid timing.
  // DEPENDS ON Q5,Q13
  a_V_MM_7_P417_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && next_tx == 6'd29 |=> tx_sda == $past(TX_DATA_OUT[31]));

  // V-MM-8 / P8 / MM-8
  // Source §4.3; MM-8
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.state_tx, NACK
  // Intent While state_tx == NACK, SDA_OUT restart timing must be controlled by TX timing counter count_send_data (independent of RX counter count_receive_data) and generate a valid SDA HIGH-to-LOW restart transition while SCL is HIGH.
  // DEPENDS ON Q5
  // Checks externally visible restart. Independence from the RX timer is a structural finding or a relational check.
  a_V_MM_8_P8: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor != 0 && $rose(core_state_tx == NACK) |-> strong((core_state_tx == NACK)[*0:$] ##1 (bus_start && core_state_tx == NACK)));

  // V-MM-9 / P200 / MM-9
  // Source §4.3; MM-9
  // Corner case IDs none
  // Signals TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.rd_ptr, RESPONSE_DATA1_1
  // Intent In TX RESPONSE_DATA1_1 when count_send_data == DATA_CONFIG_REG[13:2] and RESPONSE == 1'b1 (NACK), TX_RD_EN (DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en) must remain 0 and DUT_FIFO_TX.rd_ptr must not advance.
  a_V_MM_9_P200: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == ACK_D1 && tx_response_complete && core_RESPONSE |=> !TX_RD_EN);

  // V-MM-9 / P200 / MM-9
  // Source §4.3; MM-9
  // Corner case IDs none
  // Signals TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.rd_ptr, RESPONSE_DATA1_1
  // Intent In TX RESPONSE_DATA1_1 when count_send_data == DATA_CONFIG_REG[13:2] and RESPONSE == 1'b1 (NACK), TX_RD_EN (DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en) must remain 0 and DUT_FIFO_TX.rd_ptr must not advance.
  a_V_MM_9_P200_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == ACK_D1 && tx_response_complete && core_RESPONSE && !TX_RD_EN |=> $stable(tx_rd_ptr));

  // V-MM-10 / P153 / MM-10
  // Source §4.1, §5.4; MM-10
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.state_tx, NACK
  // Intent For large 12-bit timing divisor values DATA_CONFIG_REG[13:2] (>= 12'd1366 and >= 12'd2048), TX NACK duration and restart phase transitions must not truncate or wrap prematurely due to 12-bit multiplication overflow.
  // DEPENDS ON Q12
  // Candidate uses a widened twice-divisor threshold. Exact retry timing is open; the expression-width risk is independent.
  a_V_MM_10_P153: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == NACK && divisor >= 12'd2048 && {2'b0,core_count_send_data} < retry_ticks |=> core_state_tx == NACK);

  // V-MM-11 / P9 / MM-11
  // Source §3, §4.3, §4.4, §5.4, I2C-bus Specification (UM10204); MM-11
  // Corner case IDs none
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent During TX RESPONSE_* states (on SDA) and throughout RX mode (on SDA and SCL), module_i2c must release the bidirectional bus lines to high-impedance (1'bz) rather than actively driving SDA_OUT_RX or BR_CLK_O_RX onto the pins.
  // DEPENDS ON Q6
  // Four-state pin-release candidate. VC Formal may abstract Z and resolved peer drive; verify the continuous drivers structurally.
  a_V_MM_11_P9: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack |-> SDA === 1'bz);

  // V-MM-11 / P9 / MM-11
  // Source §3, §4.3, §4.4, §5.4, I2C-bus Specification (UM10204); MM-11
  // Corner case IDs none
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent During TX RESPONSE_* states (on SDA) and throughout RX mode (on SDA and SCL), module_i2c must release the bidirectional bus lines to high-impedance (1'bz) rather than actively driving SDA_OUT_RX or BR_CLK_O_RX onto the pins.
  // DEPENDS ON Q6
  // Four-state pin-release candidate. VC Formal may abstract Z and resolved peer drive; verify the continuous drivers structurally.
  a_V_MM_11_P9_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_ack |-> SDA === 1'bz && SCL === 1'bz);

  // V-MM-12 / P710 / MM-12
  // Source §5.3; MM-12
  // Corner case IDs none
  // Signals DUT_FIFO_TX.w_counter, DUT_FIFO_TX.counter, DUT_FIFO_RX.w_counter, DUT_FIFO_RX.counter
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, w_counter must be a purely combinational loop-free function of counter, wr_en, rd_en, f_full, and f_empty (never depending on itself), holding counter unchanged when neither write-only nor read-only occurs.
  // DEPENDS ON Q7
  // Functional idle-value candidate. Self-dependence is structural, and w_counter is unconsumed in the idle branch.
  a_V_MM_12_P710: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en |-> tx_next_count == tx_counter);

  // V-MM-12 / P710 / MM-12
  // Source §5.3; MM-12
  // Corner case IDs none
  // Signals DUT_FIFO_TX.w_counter, DUT_FIFO_TX.counter, DUT_FIFO_RX.w_counter, DUT_FIFO_RX.counter
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, w_counter must be a purely combinational loop-free function of counter, wr_en, rd_en, f_full, and f_empty (never depending on itself), holding counter unchanged when neither write-only nor read-only occurs.
  // DEPENDS ON Q7
  // Functional idle-value candidate. Self-dependence is structural, and w_counter is unconsumed in the idle branch.
  a_V_MM_12_P710_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en |-> rx_next_count == rx_counter);

  // V-MM-13 / P279 / MM-13
  // Source §5.3, FIFO Queue Semantics; MM-13
  // Corner case IDs none
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When wr_en==1 and rd_en==1 simultaneously on DUT_FIFO_TX or DUT_FIFO_RX, counter must increment by 1 if f_empty==1 (only write accepted), decrement by 1 if f_full==1 (only read accepted), and remain unchanged if neither empty nor full, always matching (wr_ptr - rd_ptr) modulo 16.
  // DEPENDS ON Q7
  a_V_MM_13_P279: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_empty |=> tx_counter == $past(tx_counter) + 4'd1);

  // V-MM-13 / P279 / MM-13
  // Source §5.3, FIFO Queue Semantics; MM-13
  // Corner case IDs none
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When wr_en==1 and rd_en==1 simultaneously on DUT_FIFO_TX or DUT_FIFO_RX, counter must increment by 1 if f_empty==1 (only write accepted), decrement by 1 if f_full==1 (only read accepted), and remain unchanged if neither empty nor full, always matching (wr_ptr - rd_ptr) modulo 16.
  // DEPENDS ON Q7
  a_V_MM_13_P279_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_full |=> tx_counter == $past(tx_counter) - 4'd1);

  // V-MM-13 / P279 / MM-13
  // Source §5.3, FIFO Queue Semantics; MM-13
  // Corner case IDs none
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When wr_en==1 and rd_en==1 simultaneously on DUT_FIFO_TX or DUT_FIFO_RX, counter must increment by 1 if f_empty==1 (only write accepted), decrement by 1 if f_full==1 (only read accepted), and remain unchanged if neither empty nor full, always matching (wr_ptr - rd_ptr) modulo 16.
  // DEPENDS ON Q7
  a_V_MM_13_P279_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty |=> rx_counter == $past(rx_counter) + 4'd1);

  // V-MM-13 / P279 / MM-13
  // Source §5.3, FIFO Queue Semantics; MM-13
  // Corner case IDs none
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When wr_en==1 and rd_en==1 simultaneously on DUT_FIFO_TX or DUT_FIFO_RX, counter must increment by 1 if f_empty==1 (only write accepted), decrement by 1 if f_full==1 (only read accepted), and remain unchanged if neither empty nor full, always matching (wr_ptr - rd_ptr) modulo 16.
  // DEPENDS ON Q7
  a_V_MM_13_P279_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full |=> rx_counter == $past(rx_counter) - 4'd1);

  // V-MM-13 / P279 / MM-13
  // Source §5.3, FIFO Queue Semantics; MM-13
  // Corner case IDs none
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When wr_en==1 and rd_en==1 simultaneously on DUT_FIFO_TX or DUT_FIFO_RX, counter must increment by 1 if f_empty==1 (only write accepted), decrement by 1 if f_full==1 (only read accepted), and remain unchanged if neither empty nor full, always matching (wr_ptr - rd_ptr) modulo 16.
  // DEPENDS ON Q7
  a_V_MM_13_P279_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_empty && !tx_f_full |=> $stable(tx_counter));

  // V-MM-13 / P279 / MM-13
  // Source §5.3, FIFO Queue Semantics; MM-13
  // Corner case IDs none
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When wr_en==1 and rd_en==1 simultaneously on DUT_FIFO_TX or DUT_FIFO_RX, counter must increment by 1 if f_empty==1 (only write accepted), decrement by 1 if f_full==1 (only read accepted), and remain unchanged if neither empty nor full, always matching (wr_ptr - rd_ptr) modulo 16.
  // DEPENDS ON Q7
  a_V_MM_13_P279_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && !rx_f_empty && !rx_f_full |=> $stable(rx_counter));

  // V-MM-14 / P458 / MM-14
  // Source §4.1, §4.5, §6.3; MM-14
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent DUT_I2C_INTERNAL_RX_TX.count_timeout must support comparisons across the full 14-bit range of TIMEOUT_CONFIG (TIMEOUT_TX, 0..16383) without 12-bit wraparound disabling timeout gating when TIMEOUT_TX >= 14'd4095.
  // DEPENDS ON Q11
  // Advancing past 4095 exercises the programmed width under the candidate counting condition. Expiration at equality is open.
  a_V_MM_14_P458: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG >= 14'd4096 && core_count_timeout == 12'hfff |=> timeout_count == 14'd4096);

  // V-MM-15 / P22 / MM-15
  // Source §4.1, §4.5; MM-15
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, IDLE
  // Intent When REGISTER_CONFIG[1:0] == 2'b11 (error mode) and state_rx == IDLE, RX IDLE must remain quiescent without sampling SDA/SCL into SDA_OUT_RX/BR_CLK_O_RX or incrementing count_receive_data.
  // DEPENDS ON Q15
  a_V_MM_15_P22: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !rx_active |=> !rx_active && $stable({core_count_receive_data,rx_sda,rx_scl}));

  // V-MM-16 / P420 / MM-16
  // Source §4.3, §4.5; MM-16
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, IDLE
  // Intent When state_tx == IDLE and TX transfer start is blocked by timeout gating (count_timeout >= TIMEOUT_TX), SDA_OUT must remain at bus-idle HIGH (1) and count_send_data must remain 0 rather than pulling SDA_OUT low and counting while stuck in IDLE.
  // DEPENDS ON Q11
  a_V_MM_16_P420: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && tx_pending && timeout_count >= TIMEOUT_CONFIG |=> !tx_active && tx_sda && core_count_send_data == 0);

  // V-MM-17 / P24 / MM-17
  // Source §4.4, I2C-bus Specification (UM10204); MM-17
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_F_FULL, DUT_FIFO_RX.f_full, SDA, SCL, IDLE, START
  // Intent In RX mode after reset with no I2C START condition (no HIGH-to-LOW SDA transition while SCL is HIGH), or when RX_F_FULL==1, state_rx must remain in IDLE rather than immediately entering START on reset values SDA_OUT_RX==0 and BR_CLK_O_RX==0.
  // DEPENDS ON Q16
  // Checks spec RX entry, plus a mode-independent diagnostic for unsolicited RX START before a bus START.
  a_V_MM_17_P24: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_active && (!bus_start || rx_f_full) |=> !rx_active);

  // V-MM-17 / P24 / MM-17
  // Source §4.4, I2C-bus Specification (UM10204); MM-17
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_F_FULL, DUT_FIFO_RX.f_full, SDA, SCL, IDLE, START
  // Intent In RX mode after reset with no I2C START condition (no HIGH-to-LOW SDA transition while SCL is HIGH), or when RX_F_FULL==1, state_rx must remain in IDLE rather than immediately entering START on reset values SDA_OUT_RX==0 and BR_CLK_O_RX==0.
  // DEPENDS ON Q16
  // Checks spec RX entry, plus a mode-independent diagnostic for unsolicited RX START before a bus START.
  a_V_MM_17_P24_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_active && !bus_start |=> !rx_active);

  // V-MM-18 / P218 / MM-18
  // Source §4.6; MM-18
  // Corner case IDs none
  // Signals PCLK, PRESETn, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in
  // Intent When PRESETn == 0 at posedge PCLK, RX_DATA_IN (DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in[31:0]) must be reset to a known clean value (0) along with the rest of RX control state.
  // DEPENDS ON Q16
  // Zero reset is an open candidate. Lack of a reset assignment is a structural fact.
  a_V_MM_18_P218: assert property (@(posedge PCLK)
    !PRESETn |=> RX_DATA_IN == 0);

  // V-MM-19 / P10 / MM-19
  // Source §4.1, §5.4; MM-19
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in
  // Intent When timing divisor REGISTER_CONFIG[13:2] is programmed to small values (0, 1, 2, or 3), unsigned timing comparisons must not underflow so TX still toggles BR_CLK_O (SCL), clears count_tx in START, samples RESPONSE, and raises SDA_OUT in STOP, and RX still samples incoming SDA bits.
  // DEPENDS ON Q12
  // Exercises clock/STOP/receive-level progress under a small divisor. The supported divisor range and peer timing remain open.
  a_V_MM_19_P10: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor <= 3 && $rose(tx_start) |-> strong((tx_scl && tx_start)[->1]));

  // V-MM-19 / P10 / MM-19
  // Source §4.1, §5.4; MM-19
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in
  // Intent When timing divisor REGISTER_CONFIG[13:2] is programmed to small values (0, 1, 2, or 3), unsigned timing comparisons must not underflow so TX still toggles BR_CLK_O (SCL), clears count_tx in START, samples RESPONSE, and raises SDA_OUT in STOP, and RX still samples incoming SDA bits.
  // DEPENDS ON Q12
  // Exercises clock/STOP/receive-level progress under a small divisor. The supported divisor range and peer timing remain open.
  a_V_MM_19_P10_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor <= 3 && $rose(tx_stop) |-> strong(bus_stop[->1]));

  // V-MM-19 / P10 / MM-19
  // Source §4.1, §5.4; MM-19
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.count_tx, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in
  // Intent When timing divisor REGISTER_CONFIG[13:2] is programmed to small values (0, 1, 2, or 3), unsigned timing comparisons must not underflow so TX still toggles BR_CLK_O (SCL), clears count_tx in START, samples RESPONSE, and raises SDA_OUT in STOP, and RX still samples incoming SDA bits.
  // DEPENDS ON Q12
  // Exercises clock/STOP/receive-level progress under a small divisor. The supported divisor range and peer timing remain open.
  a_V_MM_19_P10_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor <= 3 && $rose(rx_bits) |-> s_eventually $rose(SCL));

  // V-MM-20 / P11 / MM-20
  // Source §4.3, §5.4, I2C-bus Specification (UM10204); MM-20
  // Corner case IDs none
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent In TX RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, and RESPONSE_DATA1_1, DUT_I2C_INTERNAL_RX_TX.RESPONSE must sample SDA only while BR_CLK_O (SCL) is HIGH and must hold its sampled value after BR_CLK_O returns LOW.
  // DEPENDS ON Q14
  a_V_MM_20_P11: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_ack && !tx_scl |=> $stable(core_RESPONSE));

  // V-MM-20 / P11 / MM-20
  // Source §4.3, §5.4, I2C-bus Specification (UM10204); MM-20
  // Corner case IDs none
  // Signals SDA, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent In TX RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, and RESPONSE_DATA1_1, DUT_I2C_INTERNAL_RX_TX.RESPONSE must sample SDA only while BR_CLK_O (SCL) is HIGH and must hold its sampled value after BR_CLK_O returns LOW.
  // DEPENDS ON Q14
  a_V_MM_20_P11_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_ack && tx_scl |=> core_RESPONSE == $past(SDA));

  // V-MM-21 / P76 / MM-21
  // Source §3.1, §4.1; MM-21
  // Corner case IDs none
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PRDATA
  // Intent APB read transfers (PWRITE=0) to write-only addresses 0x0000_0008 and 0x0000_000C must not silently complete with PREADY=1 returning RX FIFO data on PRDATA, and unsupported transfer directions across 0x0, 0x4, 0x8, and 0xC must be handled consistently.
  // DEPENDS ON Q10
  // Tests response consistency and no silent success. The unsupported-access policy, including a stall versus an error, remains open.
  a_V_MM_21_P76: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !PWRITE && PADDR inside {32'h8,32'hc} |-> !PREADY || PSLVERR);

  // V-MM-21 / P76 / MM-21
  // Source §3.1, §4.1; MM-21
  // Corner case IDs none
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PRDATA
  // Intent APB read transfers (PWRITE=0) to write-only addresses 0x0000_0008 and 0x0000_000C must not silently complete with PREADY=1 returning RX FIFO data on PRDATA, and unsupported transfer directions across 0x0, 0x4, 0x8, and 0xC must be handled consistently.
  // DEPENDS ON Q10
  // Tests response consistency and no silent success. The unsupported-access policy, including a stall versus an error, remains open.
  a_V_MM_21_P76_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal && PREADY |-> PSLVERR);

  // V-MM-22 / P220 / MM-22
  // Source §4.3, §4.4, §8, I2C-bus Specification (UM10204); MM-22
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_IN, SDA, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Within each 8-bit serial byte phase (CONTROLIN_1..8, ADDRESS_1..8, DATA0_1..8, DATA1_1..8), TX serializes bits from TX_DATA_OUT onto SDA MSB-first and RX deserializes bits from SDA into RX_DATA_IN MSB-first per standard I2C framing.
  // DEPENDS ON Q13
  // MSB-first candidate. Uses the four 8-bit groups in packed-word order; bus bit map and sample alignment are open.
  a_V_MM_22_P220: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && SCL |-> SDA == TX_DATA_OUT[tx_msb_index]);

  // V-MM-22 / P220 / MM-22
  // Source §4.3, §4.4, §8, I2C-bus Specification (UM10204); MM-22
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_IN, SDA, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent Within each 8-bit serial byte phase (CONTROLIN_1..8, ADDRESS_1..8, DATA0_1..8, DATA1_1..8), TX serializes bits from TX_DATA_OUT onto SDA MSB-first and RX deserializes bits from SDA into RX_DATA_IN MSB-first per standard I2C framing.
  // DEPENDS ON Q13
  // MSB-first candidate. Uses the four 8-bit groups in packed-word order; bus bit map and sample alignment are open.
  a_V_MM_22_P220_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_bits && SCL && core_count_receive_data == divisor |=> RX_DATA_IN[$past(rx_msb_index)] == $past(SDA));

  // V-MM-23 / P263 / MM-23
  // Source §5.3, §8; MM-23
  // Corner case IDs none
  // Signals DUT_FIFO_TX.mem, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, TX_F_FULL, DUT_FIFO_RX.mem, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, RX_F_FULL
  // Intent 'Open: confirm whether DUT_FIFO_TX and DUT_FIFO_RX effective usable depth is 15 entries (f_full at counter==4''d15) or 16 entries in the 16-entry memory.'
  // DEPENDS ON Q8
  // 15-entry candidate from the plan; a nominal 16-entry memory does not by itself fix usable capacity.
  a_V_MM_23_P263: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 15 |-> tx_f_full);

  // V-MM-23 / P263 / MM-23
  // Source §5.3, §8; MM-23
  // Corner case IDs none
  // Signals DUT_FIFO_TX.mem, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, TX_F_FULL, DUT_FIFO_RX.mem, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, RX_F_FULL
  // Intent 'Open: confirm whether DUT_FIFO_TX and DUT_FIFO_RX effective usable depth is 15 entries (f_full at counter==4''d15) or 16 entries in the 16-entry memory.'
  // DEPENDS ON Q8
  // 15-entry candidate from the plan; a nominal 16-entry memory does not by itself fix usable capacity.
  a_V_MM_23_P263_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 15 |-> rx_f_full);

  // V-MM-24 / P77 / MM-24
  // Source §3.1, §5.3; MM-24
  // Corner case IDs none
  // Signals PREADY, PSLVERR, PRDATA, TX_WRITE_ENA, RX_RD_EN, TX_F_FULL, RX_F_EMPTY, DUT_FIFO_TX.f_full, DUT_FIFO_RX.f_empty
  // Intent 'Open: decide required APB response (PREADY=0 stall, PSLVERR=1 error, or silent drop/stale read) when writing to 0x0 while TX_F_FULL==1 or reading from 0x4 while RX_F_EMPTY==1.'
  // DEPENDS ON Q9
  a_V_MM_24_P77: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && ((tx_addr && tx_f_full) || (rx_addr && rx_f_empty)) |-> !PREADY || PSLVERR);

  // V-MM-25 / P97 / MM-25
  // Source §3.1, §8; MM-25
  // Corner case IDs none
  // Signals PADDR, PSELx, PENABLE, PREADY, PSLVERR
  // Intent 'Open: decide required APB response for unimplemented addresses outside {0x0, 0x4, 0x8, 0xC} (assert PREADY=1 with PSLVERR=1, complete silently, or hold PREADY=0).'
  // DEPENDS ON Q10
  // Error completion is an open policy candidate and uses strong eventuality with no invented latency.
  a_V_MM_25_P97: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !(PADDR inside {32'h0,32'h4,32'h8,32'hc}) |-> s_eventually (accepted && PSLVERR));

  // V-MM-26 / P341 / MM-26
  // Source §3, §5.4; MM-26
  // Corner case IDs none
  // Signals SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent 'Open: define exact polarity and per-state assertion conditions for SDA_ENABLE (ENABLE_SDA) and SCL_ENABLE (ENABLE_SCL) across all TX and RX phases.'
  // DEPENDS ON Q6
  a_V_MM_26_P341: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits |-> SDA_ENABLE && SCL_ENABLE);

  // V-MM-26 / P341 / MM-26
  // Source §3, §5.4; MM-26
  // Corner case IDs none
  // Signals SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent 'Open: define exact polarity and per-state assertion conditions for SDA_ENABLE (ENABLE_SDA) and SCL_ENABLE (ENABLE_SCL) across all TX and RX phases.'
  // DEPENDS ON Q6
  a_V_MM_26_P341_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack |-> !SDA_ENABLE);

  // V-MM-26 / P341 / MM-26
  // Source §3, §5.4; MM-26
  // Corner case IDs none
  // Signals SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent 'Open: define exact polarity and per-state assertion conditions for SDA_ENABLE (ENABLE_SDA) and SCL_ENABLE (ENABLE_SCL) across all TX and RX phases.'
  // DEPENDS ON Q6
  a_V_MM_26_P341_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits |-> !SDA_ENABLE && !SCL_ENABLE);

  // V-MM-27 / P324 / MM-27
  // Source §4.5, §5.4; MM-27
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL
  // Intent 'Open: define exact increment condition and post-expiration behavior (saturate/error vs reset to 0) of count_timeout when reaching TIMEOUT_TX.'
  // DEPENDS ON Q11
  a_V_MM_27_P324: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && timeout_count == TIMEOUT_CONFIG && TIMEOUT_CONFIG != 0 |=> $stable(core_count_timeout));

  // V-MM-28 / P156 / MM-28
  // Source §4.1, §4.3, §4.4; MM-28
  // Corner case IDs none
  // Signals REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, TX_RD_EN, SDA, SCL
  // Intent 'Open: define required hardware behavior when software updates REGISTER_CONFIG (mode or timing divisor) or TIMEOUT_CONFIG while a TX or RX transfer is in progress.'
  // DEPENDS ON Q15
  // Candidate defers new mode until frame end; immediate live reconfiguration is unresolved.
  a_V_MM_28_P156: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) |=> $stable(mode) until (!tx_active && !rx_active));

  // V-MM-29 / P12 / MM-29
  // Source §3.1, §4.6; MM-29
  // Corner case IDs none
  // Signals REGISTER_CONFIG, TIMEOUT_CONFIG, PRDATA, SDA, SCL, PSLVERR, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX
  // Intent 'Open: define exact reset values of REGISTER_CONFIG, TIMEOUT_CONFIG, PRDATA, and idle-mode SDA/SCL (bus-free HIGH/1''bz vs driven LOW), and confirm whether PSLVERR is continuous in mode 2''b11 or APB access-phase qualified.'
  // DEPENDS ON Q17
  // Bus-free high candidate and separately specified continuous PSLVERR. Generic APB qualification is superseded by the design specification.
  a_V_MM_29_P12: assert property (@(posedge PCLK)
    !PRESETn |=> SDA && SCL);

  // V-MM-29 / P12 / MM-29
  // Source §3.1, §4.6; MM-29
  // Corner case IDs none
  // Signals REGISTER_CONFIG, TIMEOUT_CONFIG, PRDATA, SDA, SCL, PSLVERR, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX
  // Intent 'Open: define exact reset values of REGISTER_CONFIG, TIMEOUT_CONFIG, PRDATA, and idle-mode SDA/SCL (bus-free HIGH/1''bz vs driven LOW), and confirm whether PSLVERR is continuous in mode 2''b11 or APB access-phase qualified.'
  // DEPENDS ON Q17
  // Bus-free high candidate and separately specified continuous PSLVERR. Generic APB qualification is superseded by the design specification.
  a_V_MM_29_P12_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 |-> PSLVERR);

  // V-MM-30 / P13 / MM-30
  // Source §3.1, §5.2, §5.4; MM-30
  // Corner case IDs none
  // Signals TX_DATA_IN, PRDATA, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, IDLE
  // Intent When TX FIFO becomes empty while state_tx==IDLE, SDA_OUT and BR_CLK_O return to clean idle levels and count_send_data clears to 0; and if state_tx or state_rx recovers through its default arm, count_send_data and count_receive_data clear to 0 (not 12'd4095).
  // DEPENDS ON Q18
  a_V_MM_30_P13: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && tx_f_empty |=> tx_sda && tx_scl && core_count_send_data == 0);

  // V-MM-30 / P13 / MM-30
  // Source §3.1, §5.2, §5.4; MM-30
  // Corner case IDs none
  // Signals TX_DATA_IN, PRDATA, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, IDLE
  // Intent When TX FIFO becomes empty while state_tx==IDLE, SDA_OUT and BR_CLK_O return to clean idle levels and count_send_data clears to 0; and if state_tx or state_rx recovers through its default arm, count_send_data and count_receive_data clear to 0 (not 12'd4095).
  // DEPENDS ON Q18
  a_V_MM_30_P13_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx > STOP |=> !tx_active && core_count_send_data == 0);

  // V-MM-30 / P13 / MM-30
  // Source §3.1, §5.2, §5.4; MM-30
  // Corner case IDs none
  // Signals TX_DATA_IN, PRDATA, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, IDLE
  // Intent When TX FIFO becomes empty while state_tx==IDLE, SDA_OUT and BR_CLK_O return to clean idle levels and count_send_data clears to 0; and if state_tx or state_rx recovers through its default arm, count_send_data and count_receive_data clear to 0 (not 12'd4095).
  // DEPENDS ON Q18
  a_V_MM_30_P13_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_rx > STOP |=> !rx_active && core_count_receive_data == 0);

  // V-MM-31 / P119 / MM-31
  // Source §4.3, §4.5; MM-31
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, error, PSLVERR, NACK
  // Intent 'Open: decide whether persistent consecutive TX NACKs must be bounded by a retry limit and/or assert ERROR and PSLVERR.'
  // DEPENDS ON Q5
  // Candidate eventual STOP/error during persistent retry. The spec does not promise a retry limit or terminal error.
  a_V_MM_31_P119: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && core_RESPONSE) ##[1:$] (core_state_tx == NACK) ##[1:$] (tx_ack && core_RESPONSE) |-> s_eventually (tx_stop || PSLVERR));
