  // Plan V-TX-1. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_empty, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, SDA, SCL, IDLE, START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, response state, STOP.
  // Intent: In TX mode (DATA_CONFIG_REG[1:0]=2'b10) with PRESETn=1, when DUT_FIFO_TX is non-empty (fifo_tx_f_empty=0), timeout gating allows progress, and all bytes are acknowledged on SDA, DUT_I2C_INTERNAL_RX_TX.state_tx eventually advances from IDLE through START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_* (each followed by its response state), and STOP in sequence.
  // Interpretation: Spec uses mode 10. RTL TX START branch tests mode 01. The first property preserves progress intent, while the second checks the conflicting RTL IDLE invariant. ACK fairness requires an independent peer model.
  a_V_TX_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_eligible |-> strong(tx_phases));

  // Plan V-TX-1. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_empty, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, SDA, SCL, IDLE, START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, response state, STOP.
  // Intent: In TX mode (DATA_CONFIG_REG[1:0]=2'b10) with PRESETn=1, when DUT_FIFO_TX is non-empty (fifo_tx_f_empty=0), timeout gating allows progress, and all bytes are acknowledged on SDA, DUT_I2C_INTERNAL_RX_TX.state_tx eventually advances from IDLE through START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_* (each followed by its response state), and STOP in sequence.
  // Interpretation: Spec uses mode 10. RTL TX START branch tests mode 01. The first property preserves progress intent, while the second checks the conflicting RTL IDLE invariant. ACK fairness requires an independent peer model.
  a_V_TX_1_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active |=> !tx_active);

  // Plan V-RX-1. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_rx, SDA, SCL, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*.
  // Intent: In RX mode (DATA_CONFIG_REG[1:0]=2'b01) with PRESETn=1, DUT_I2C_INTERNAL_RX_TX.state_rx progresses through CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* phase groups, gating SDA sampling by DUT_I2C_INTERNAL_RX_TX.count_receive_data compared to DATA_CONFIG_REG[13:2] and SCL level checks.
  a_V_RX_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(rx_active) |-> strong(rx_phases));

  // Plan V-RX-5. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_WRITE_ENA, DUT_FIFO_RX.wr_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: 'Open: whether normal RX receive sequencing must assert DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en (RX_WRITE_ENA, DUT_FIFO_RX.wr_en) to push each assembled 32-bit fifo_rx_data_in word into DUT_FIFO_RX, and in which exact RX state/condition it must assert, must be decided.'
  // Interpretation: The first property checks planned frame-to-push delivery. The second checks the conflicting RTL invariant that fifo_rx_wr_en stays zero.
  a_V_RX_5_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) |-> s_eventually core_fifo_rx_wr_en);

  // Plan V-RX-5. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_WRITE_ENA, DUT_FIFO_RX.wr_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: 'Open: whether normal RX receive sequencing must assert DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en (RX_WRITE_ENA, DUT_FIFO_RX.wr_en) to push each assembled 32-bit fifo_rx_data_in word into DUT_FIFO_RX, and in which exact RX state/condition it must assert, must be decided.'
  // Interpretation: The first property checks planned frame-to-push delivery. The second checks the conflicting RTL invariant that fifo_rx_wr_en stays zero.
  a_V_RX_5_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !core_fifo_rx_wr_en);

  // Plan V-E2E-1. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_FIFO_TX.data_out, DUT_I2C_INTERNAL_RX_TX.fifo_tx_data_out, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, SDA, SCL.
  // Intent: Every 32-bit word pushed by an accepted APB write to 0x0000_0000 (while DUT_FIFO_TX is not full and PRESETn stays 1) reaches DUT_I2C_INTERNAL_RX_TX.fifo_tx_data_out in strict FIFO order and, in TX mode with ACK responses and timeout allowing progress, is eventually serialized in one complete START-to-STOP frame on SDA/SCL and popped exactly once via fifo_tx_rd_en with no loss or duplication.
  // Interpretation: Order and drain fragments. Independent bitstream/frame-to-word scoreboard is still required.
  a_V_E2E_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid |-> tx_frame_open && tx_final_ack && tx_ordered);

  // Plan V-E2E-1. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_FIFO_TX.data_out, DUT_I2C_INTERNAL_RX_TX.fifo_tx_data_out, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, SDA, SCL.
  // Intent: Every 32-bit word pushed by an accepted APB write to 0x0000_0000 (while DUT_FIFO_TX is not full and PRESETn stays 1) reaches DUT_I2C_INTERNAL_RX_TX.fifo_tx_data_out in strict FIFO order and, in TX mode with ACK responses and timeout allowing progress, is eventually serialized in one complete START-to-STOP frame on SDA/SCL and popped exactly once via fifo_tx_rd_en with no loss or duplication.
  // Interpretation: Order and drain fragments. Independent bitstream/frame-to-word scoreboard is still required.
  a_V_E2E_1_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_push_valid |-> s_eventually (tx_f_empty && INT_TX));

  // Plan V-E2E-2. Corner cases none.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.data_out, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA.
  // Intent: 'Open: end-to-end RX delivery of every serial frame on SDA/SCL through DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, fifo_rx_wr_en, DUT_FIFO_RX, and APB reads at 0x0000_0004 (PRDATA) in strict FIFO order with no loss or duplication must be decided once fifo_rx_wr_en assertion and bit ordering are confirmed.'
  // Interpretation: Push and APB ordering fragments. No RX FIFO writes are reachable after reset.
  a_V_E2E_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) |-> s_eventually rx_push_valid);

  // Plan V-E2E-2. Corner cases none.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.data_out, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA.
  // Intent: 'Open: end-to-end RX delivery of every serial frame on SDA/SCL through DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, fifo_rx_wr_en, DUT_FIFO_RX, and APB reads at 0x0000_0004 (PRDATA) in strict FIFO order with no loss or duplication must be decided once fifo_rx_wr_en assertion and bit ordering are confirmed.'
  // Interpretation: Push and APB ordering fragments. No RX FIFO writes are reachable after reset.
  a_V_E2E_2_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid |-> rx_ordered && PRDATA == rx_data_out);

  // Plan V-E2E-3. Corner cases none.
  // Referenced plan signals: DUT_FIFO_RX.wr_en, DUT_FIFO_RX.data_in, DUT_FIFO_RX.data_out, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.counter, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA, INT_RX.
  // Intent: Every 32-bit word written into DUT_FIFO_RX via DUT_FIFO_RX.wr_en (while not full and PRESETn stays 1) is returned unchanged and in strict FIFO order on PRDATA by accepted APB reads at 0x0000_0004, each read popping exactly one entry until DUT_FIFO_RX.f_empty and INT_RX assert.
  a_V_E2E_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid |-> rx_ordered && PRDATA == rx_data_out);

  // Plan V-E2E-3. Corner cases none.
  // Referenced plan signals: DUT_FIFO_RX.wr_en, DUT_FIFO_RX.data_in, DUT_FIFO_RX.data_out, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.counter, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA, INT_RX.
  // Intent: Every 32-bit word written into DUT_FIFO_RX via DUT_FIFO_RX.wr_en (while not full and PRESETn stays 1) is returned unchanged and in strict FIFO order on PRDATA by accepted APB reads at 0x0000_0004, each read popping exactly one entry until DUT_FIFO_RX.f_empty and INT_RX assert.
  a_V_E2E_3_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && !rx_wr_en |=> rx_counter == $past(rx_counter) - 4'd1);

  // Plan V-E2E-4. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, INT_TX, SDA, SCL.
  // Intent: Following PRESETn deassertion, programming 0x0000_0008 (TX mode and timing divisor) and 0x0000_000C (timeout) and then pushing TX words via 0x0000_0000 causes module_i2c to execute TX transfers and eventually drain DUT_FIFO_TX until DUT_FIFO_TX.f_empty and INT_TX assert high.
  a_V_E2E_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending |-> s_eventually (tx_f_empty && INT_TX));
