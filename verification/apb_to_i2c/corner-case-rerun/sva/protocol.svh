  // Plan V-APB-1. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PADDR, PWRITE, PREADY.
  // Intent: Whenever PSELx is 1, PENABLE is 1, and PADDR equals 0x0000_0000, 0x0000_0004, 0x0000_0008, or 0x0000_000C for an implemented access, PREADY is asserted high in the same cycle.
  a_V_APB_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> PREADY);

  // Plan V-APB-2. Corner cases none.
  // Referenced plan signals: PCLK, PSELx, PENABLE, PREADY, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: During APB idle (PSELx=0) or APB setup phase (PSELx=1, PENABLE=0), DUT_APB.WR_ENA and DUT_APB.RD_ENA remain low and neither DUT_APB.INTERNAL_I2C_REGISTER_CONFIG nor DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT updates on PCLK.
  a_V_APB_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |-> !TX_WRITE_ENA && !RX_RD_EN);

  // Plan V-APB-2. Corner cases none.
  // Referenced plan signals: PCLK, PSELx, PENABLE, PREADY, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: During APB idle (PSELx=0) or APB setup phase (PSELx=1, PENABLE=0), DUT_APB.WR_ENA and DUT_APB.RD_ENA remain low and neither DUT_APB.INTERNAL_I2C_REGISTER_CONFIG nor DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT updates on PCLK.
  a_V_APB_2_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |=> $stable({REGISTER_CONFIG,TIMEOUT_CONFIG}));

  // Plan V-APB-3. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WR_ENA, TX_WRITE_ENA, DUT_APB.WRITE_DATA_ON_TX, TX_DATA_IN, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.data_in.
  // Intent: Whenever PSELx=1, PENABLE=1, PWRITE=1, and PADDR=0x0000_0000, DUT_APB.WR_ENA (TX_WRITE_ENA, DUT_FIFO_TX.wr_en) is asserted high combinationally in the same cycle and DUT_APB.WRITE_DATA_ON_TX (TX_DATA_IN, DUT_FIFO_TX.data_in) equals PWDATA unchanged.
  a_V_APB_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr |-> apb_WR_ENA && TX_WRITE_ENA && tx_wr_en && apb_WRITE_DATA_ON_TX == PWDATA && tx_data_in == PWDATA);

  // Plan V-APB-4. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, DUT_APB.WR_ENA, TX_WRITE_ENA.
  // Intent: DUT_APB.WR_ENA is never asserted high unless PSELx=1, PENABLE=1, PWRITE=1, and PADDR=0x0000_0000 in the same cycle.
  a_V_APB_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA |-> access_phase && tx_addr);

  // Plan V-APB-5. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA, DUT_APB.RD_ENA, RX_RD_EN, DUT_FIFO_RX.rd_en, DUT_APB.READ_DATA_ON_RX, RX_DATA_OUT, DUT_FIFO_RX.data_out.
  // Intent: Whenever PSELx=1, PENABLE=1, PWRITE=0, and PADDR=0x0000_0004, DUT_APB.RD_ENA (RX_RD_EN, DUT_FIFO_RX.rd_en) is asserted high combinationally in the same cycle and PRDATA equals DUT_APB.READ_DATA_ON_RX (RX_DATA_OUT, DUT_FIFO_RX.data_out) while PREADY is high.
  a_V_APB_5_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && rx_addr |-> apb_RD_ENA && RX_RD_EN && rx_rd_en && (!PREADY || PRDATA == rx_data_out));

  // Plan V-APB-6. Corner cases none.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, DUT_APB.RD_ENA, RX_RD_EN.
  // Intent: DUT_APB.RD_ENA is never asserted high unless PSELx=1, PENABLE=1, PWRITE=0, and PADDR=0x0000_0004 in the same cycle.
  a_V_APB_6_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RD_EN |-> access_phase && rx_addr);

  // Plan V-APB-7. Corner cases none.
  // Referenced plan signals: PCLK, PSELx, PENABLE, PWRITE, PADDR, PREADY, PRDATA, DUT_APB.READ_DATA_ON_RX, DUT_FIFO_RX.data_out.
  // Intent: PRDATA is driven from DUT_APB.READ_DATA_ON_RX (DUT_FIFO_RX.data_out) and holds the valid RX FIFO word on the rising edge of PCLK when an APB read at PADDR=0x0000_0004 completes with PSELx=1, PENABLE=1, PWRITE=0, and PREADY=1.
  a_V_APB_7_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr |-> PRDATA == rx_data_out && PRDATA == apb_READ_DATA_ON_RX);

  // Plan V-I2C-1. Corner cases none.
  // Referenced plan signals: SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: DUT_I2C_INTERNAL_RX_TX selects SDA/SCL drive paths according to DATA_CONFIG_REG[1:0] and generates SDA_ENABLE (ENABLE_SDA) and SCL_ENABLE (ENABLE_SCL) to indicate active SDA and SCL drive-control phases.
  a_V_I2C_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits |-> SDA == tx_sda && SCL == tx_scl && SDA_ENABLE && SCL_ENABLE);

  // Plan V-I2C-1. Corner cases none.
  // Referenced plan signals: SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: DUT_I2C_INTERNAL_RX_TX selects SDA/SCL drive paths according to DATA_CONFIG_REG[1:0] and generates SDA_ENABLE (ENABLE_SDA) and SCL_ENABLE (ENABLE_SCL) to indicate active SDA and SCL drive-control phases.
  a_V_I2C_1_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_active |-> SDA == rx_sda && SCL == rx_scl);

  // Plan V-I2C-2. Corner cases none.
  // Referenced plan signals: SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, START, STOP.
  // Intent: During a TX START phase, the controller drives a HIGH-to-LOW transition on SDA while SCL is HIGH; during a TX STOP phase, the controller drives a LOW-to-HIGH transition on SDA while SCL is HIGH.
  a_V_I2C_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_start) |-> strong(tx_start[*0:$] ##1 (SCL && $fell(SDA))));

  // Plan V-I2C-2. Corner cases none.
  // Referenced plan signals: SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, START, STOP.
  // Intent: During a TX START phase, the controller drives a HIGH-to-LOW transition on SDA while SCL is HIGH; during a TX STOP phase, the controller drives a LOW-to-HIGH transition on SDA while SCL is HIGH.
  a_V_I2C_2_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_stop) |-> strong(tx_stop[*0:$] ##1 (SCL && $rose(SDA))));

  // Plan V-I2C-3. Corner cases none.
  // Referenced plan signals: SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*.
  // Intent: During TX byte-serialization phases (CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*), when the controller drives SDA and SCL, SDA remains stable whenever SCL is HIGH and transitions only while SCL is LOW.
  a_V_I2C_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && SDA_ENABLE && SCL_ENABLE && SCL && $past(SCL) |-> $stable(SDA));

  // Plan V-I2C-4. Corner cases none.
  // Referenced plan signals: SDA, SCL, SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL.
  // Intent: 'Open: the exact polarity and drive semantics of SDA_ENABLE (ENABLE_SDA) and SCL_ENABLE (ENABLE_SCL) and whether SDA and SCL are driven open-drain or push-pull must be decided.'
  a_V_I2C_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    SDA_ENABLE == core_ENABLE_SDA && SCL_ENABLE == core_ENABLE_SCL);

  // Plan V-TX-2. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_empty, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, IDLE.
  // Intent: In TX mode, while DUT_I2C_INTERNAL_RX_TX.state_tx is in IDLE and DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_empty is 1, state_tx stays in IDLE and DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en is never asserted.
  a_V_TX_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_f_empty |=> !tx_active && !core_fifo_tx_rd_en);

  // Plan V-TX-3. Corner cases none.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, response state.
  // Intent: During TX operation, in each byte response state following CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_*, DUT_I2C_INTERNAL_RX_TX.RESPONSE captures the acknowledge level sampled from SDA.
  a_V_TX_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL |=> core_RESPONSE == $past(SDA));

  // Plan V-TX-4. Corner cases none.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, NACK, START, STOP.
  // Intent: During TX operation, when NACK is sampled into DUT_I2C_INTERNAL_RX_TX.RESPONSE during a byte response state, DUT_I2C_INTERNAL_RX_TX.state_tx enters the NACK restart/retry path without prematurely asserting fifo_tx_rd_en and re-attempts transfer progression using internal phase counters (generating STOP or repeated START per I2C).
  a_V_TX_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_response_complete && core_RESPONSE |=> core_state_tx == NACK && !core_fifo_tx_rd_en);

  // Plan V-TX-5. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, TX_RD_EN, DUT_FIFO_TX.rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DATA1_*, response state.
  // Intent: In TX mode, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en (TX_RD_EN, DUT_FIFO_TX.rd_en) is asserted only after the final byte response phase (after DATA1_*) completes with acknowledge, and asserts at most once per completed 32-bit TX transfer.
  a_V_TX_5_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && core_fifo_tx_rd_en |-> tx_frame_open && tx_final_ack);

  // Plan V-TX-6. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, IDLE.
  // Intent: While DUT_I2C_INTERNAL_RX_TX.state_tx is in IDLE in TX mode, DUT_I2C_INTERNAL_RX_TX.count_timeout is maintained and compared against DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX as a guard for leaving IDLE.
  a_V_TX_6_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && timeout_count <= core_TIMEOUT_TX && !SDA && !SCL |=> core_count_timeout == $past(core_count_timeout) + 12'd1);

  // Plan V-TX-6. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, IDLE.
  // Intent: While DUT_I2C_INTERNAL_RX_TX.state_tx is in IDLE in TX mode, DUT_I2C_INTERNAL_RX_TX.count_timeout is maintained and compared against DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX as a guard for leaving IDLE.
  a_V_TX_6_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && timeout_count >= core_TIMEOUT_TX |=> !tx_active);

  // Plan V-TX-7. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.fifo_tx_data_out, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*.
  // Intent: 'Open: how DUT_I2C_INTERNAL_RX_TX.fifo_tx_data_out[31:0] maps to CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* bytes and the per-byte bit ordering (MSB-first vs LSB-first) serialized onto SDA must be decided.'
  a_V_TX_7_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL && SDA_ENABLE |-> SDA == core_fifo_tx_data_out[tx_bit_index]);

  // Plan V-RX-2. Corner cases none.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_DATA_IN.
  // Intent: In RX mode, bits sampled from SDA across CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* phases are assembled into the 32-bit word DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in (RX_DATA_IN).
  a_V_RX_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && SCL && core_count_receive_data == divisor |=> RX_DATA_IN[$past(rx_bit_index)] == $past(SDA));

  // Plan V-RX-3. Corner cases none.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_rx, response state, delay, NACK, STOP, IDLE.
  // Intent: During RX response phases, DUT_I2C_INTERNAL_RX_TX.state_rx evaluates acknowledge state (RESPONSE) and either continues normal byte progression on ACK or branches through delay or NACK handling before transitioning to STOP/IDLE.
  a_V_RX_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_response_complete && core_RESPONSE |=> core_state_rx inside {NACK,DELAY_BYTES,STOP});

  // Plan V-RX-4. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, IDLE.
  // Intent: When DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is not 2'b01 (not RX mode) and DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE, state_rx never starts a new receive sequence.
  a_V_RX_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> !rx_active);

  // Plan V-RX-6. Corner cases none.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*.
  // Intent: 'Open: how received CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* bytes map into DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in[31:0] and the per-byte bit ordering (MSB-first vs LSB-first) sampled from SDA must be decided.'
  a_V_RX_6_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && SCL && core_count_receive_data == divisor |=> core_fifo_rx_data_in[$past(rx_bit_index)] == $past(SDA));

  // Plan NL-7. Corner cases none.
  // Referenced plan signals: PRESETn, ERROR, PSLVERR, PSELx, PENABLE, PREADY.
  // Intent: [property] in apb, that while PRESETn is high, PSLVERR equals ERROR combinationally in the same cycle regardless of PSELx, PENABLE, or PREADY. Signals: PRESETn, ERROR, PSLVERR, PSELx, PENABLE, PREADY. Source: spec 3, 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_7_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSLVERR == apb_ERROR);

  // Plan NL-8. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PREADY, PWRITE, PADDR, PWDATA, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR.
  // Intent: [property] in i2c, that while PRESETn is high, when an APB write completes with PSELx high, PENABLE high, PREADY high, PWRITE high, PADDR equal to 0x0000_0008, and PWDATA[1:0] equal to 2'b11, DUT_I2C_INTERNAL_RX_TX.ERROR and PSLVERR are high from the next clock edge until another accepted write to PADDR 0x0000_0008 changes PWDATA[1:0] or PRESETn goes low. Signals: PRESETn, PSELx, PENABLE, PREADY, PWRITE, PADDR, PWDATA, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR. Source: spec 3.1, 4.1, 4.5, 5.2, APB1, APB5. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_8_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3 |=> core_ERROR && PSLVERR);

  // Plan NL-9. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR.
  // Intent: [property] in i2c, that on the first rising PCLK edge after PRESETn transitions from low to high before any accepted APB write to PADDR 0x0000_0008, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG[1:0] is cleared to 2'b00 and DUT_I2C_INTERNAL_RX_TX.ERROR and PSLVERR are low in the same cycle. Signals: PCLK, PRESETn, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.ERROR, PSLVERR. Source: spec 4.1, 4.5, 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_9_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> mode == 0 && !core_ERROR && !PSLVERR);

  // Plan NL-51. Corner cases none.
  // Referenced plan signals: PRESETn, INT_RX, RX_EMPTY, PSELx, PENABLE.
  // Intent: [property] in apb, that while PRESETn is high, INT_RX combinationally equals RX_EMPTY in the same cycle regardless of whether an APB transfer is active on PSELx and PENABLE. Signals: PRESETn, INT_RX, RX_EMPTY, PSELx, PENABLE. Source: spec 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_51_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_RX == apb_RX_EMPTY);

  // Plan NL-52. Corner cases none.
  // Referenced plan signals: PRESETn, INT_RX, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_empty.
  // Intent: [property] in i2c, that while PRESETn remains high, INT_RX behaves as a level status flag rather than an edge-qualified pulse by remaining high in every cycle where DUT_FIFO_RX.counter equals 0 and remaining low in every cycle where DUT_FIFO_RX.counter is non-zero. Signals: PRESETn, INT_RX, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_empty. Source: spec 4.5, 5.3, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_52_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_RX == (rx_counter == 0));

  // Plan NL-62. Corner cases none.
  // Referenced plan signals: PRESETn, INT_TX, TX_EMPTY, PSELx, PENABLE, PREADY.
  // Intent: [property] in apb, that while PRESETn is high (1), INT_TX combinationally mirrors TX_EMPTY in the same cycle regardless of PSELx, PENABLE, or PREADY. Signals: PRESETn, INT_TX, TX_EMPTY, PSELx, PENABLE, PREADY. Source: spec 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_62_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_TX == apb_TX_EMPTY);

  // Plan NL-63. Corner cases none.
  // Referenced plan signals: PRESETn, INT_TX, TX_RD_EN, PSELx, PENABLE, PWRITE, PREADY, PADDR, DUT_APB.WR_ENA.
  // Intent: [property] in i2c, that when PRESETn is high (1), INT_TX is high (1), TX_RD_EN is low (0), and an APB write to PADDR=0x0000_0000 is accepted (PSELx=1, PENABLE=1, PWRITE=1, PREADY=1), DUT_APB.WR_ENA is high (1) in the same cycle and INT_TX deasserts low (0) from the next rising PCLK edge. Signals: PRESETn, INT_TX, TX_RD_EN, PSELx, PENABLE, PWRITE, PREADY, PADDR, DUT_APB.WR_ENA. Source: spec 3.1, 4.1, 4.5, 5.2, 5.3, AMBA APB (APB1, APB5). Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_63_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (INT_TX && !TX_RD_EN && accepted && tx_addr) |-> apb_WR_ENA ##1 !INT_TX);

  // Plan NL-64. Corner cases none.
  // Referenced plan signals: PRESETn, INT_TX, PSELx, PENABLE, PADDR, PWRITE, DUT_APB.WR_ENA.
  // Intent: [property] in i2c, that when PRESETn is high (1), INT_TX is high (1), and the APB bus is in idle (PSELx=0) or setup phase (PSELx=1, PENABLE=0) with PADDR=0x0000_0000 and PWRITE=1, DUT_APB.WR_ENA remains low (0) in the same cycle and INT_TX remains high (1) on the next rising PCLK edge. Signals: PRESETn, INT_TX, PSELx, PENABLE, PADDR, PWRITE, DUT_APB.WR_ENA. Source: spec 3.1, 4.5, 5.2, AMBA APB (APB5). Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_64_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (INT_TX && !access_phase && tx_addr) |-> !apb_WR_ENA ##1 INT_TX);

  // Plan NL-78. Corner cases none.
  // Referenced plan signals: PRESETn, PRDATA, READ_DATA_ON_RX.
  // Intent: [property] in apb, that while PRESETn is high, PRDATA equals READ_DATA_ON_RX combinationally in the same cycle. Signals: PRESETn, PRDATA, READ_DATA_ON_RX. Source: spec 3.1, 5.2, 6.1. Env: ENV-1, ENV-2. Check: none.
  a_NL_78_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_PRDATA == apb_READ_DATA_ON_RX);

  // Plan NL-104. Corner cases none.
  // Referenced plan signals: PRESETn, PREADY, DUT_APB.PREADY.
  // Intent: [property] in i2c, that while PRESETn is high, top-level PREADY equals DUT_APB.PREADY in the same cycle. Signals: PRESETn, PREADY, DUT_APB.PREADY. Source: spec 5.1, 5.2, 6.1. Env: ENV-1, ENV-2. Check: none.
  a_NL_104_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PREADY == apb_PREADY);

  // Plan NL-105. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PADDR, PWRITE, PREADY.
  // Intent: [property][open] in apb, that while PRESETn is high, PREADY is asserted high in the same cycle whenever PSELx is high, PENABLE is high, and PADDR and PWRITE select one of the four implemented operations. Open: the specification does not explicitly state whether PREADY must be driven low during APB idle (PSELx low) or setup (PSELx high, PENABLE low) phases. Signals: PRESETn, PSELx, PENABLE, PADDR, PWRITE, PREADY. Source: spec 3.1, 5.2; AMBA APB. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_105_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> apb_PREADY);

  // Plan NL-117. Corner cases none.
  // Referenced plan signals: PSLVERR, ERROR, PSELx, PENABLE, PREADY.
  // Intent: [property] in apb, that PSLVERR combinationally equals ERROR in the same cycle regardless of PSELx, PENABLE, and PREADY. Signals: PSLVERR, ERROR, PSELx, PENABLE, PREADY. Source: spec 3.1, 5.2, 6.1. Env: ENV-1, ENV-2. Check: none.
  a_NL_117_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_PSLVERR == apb_ERROR);

  // Plan NL-139. Corner cases none.
  // Referenced plan signals: PRESETn, RD_ENA, WR_ENA.
  // Intent: [property] in apb, that whenever PRESETn is high, RD_ENA and WR_ENA are never both high in the same cycle. Signals: PRESETn, RD_ENA, WR_ENA. Source: spec 3.1, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_139_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(apb_RD_ENA && apb_WR_ENA));

  // Plan NL-161. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, state_tx, state_rx, RESPONSE, SDA.
  // Intent: [property][open] in module_i2c, that while PRESETn remains high, DATA_CONFIG_REG[1:0] is 2'b00 (idle mode), and both state_tx and state_rx are in IDLE, from the next clock edge RESPONSE does not sample transitions on SDA. Open: the specification does not state the reset value of RESPONSE or whether RESPONSE holds its previous value or clears outside response states. Signals: PRESETn, DATA_CONFIG_REG, state_tx, state_rx, RESPONSE, SDA. Source: spec 4.1, 4.6, 5.4. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_161_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active |=> $stable(core_RESPONSE));

  // Plan NL-168. Corner cases none.
  // Referenced plan signals: PRESETn, INT_RX, RX_EMPTY, PSELx, PENABLE, PREADY.
  // Intent: [property] in apb, that whenever PRESETn is HIGH, INT_RX combinationally equals RX_EMPTY in the same cycle regardless of PSELx, PENABLE, and PREADY, reflecting a direct level status mapping rather than an APB-gated or edge-pulsed output. Signals: PRESETn, INT_RX, RX_EMPTY, PSELx, PENABLE, PREADY. Source: spec 3, 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_168_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_RX == apb_RX_EMPTY);

  // Plan NL-169. Corner cases none.
  // Referenced plan signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG.
  // Intent: [property] in module_i2c, that whenever PRESETn is HIGH, RX_EMPTY combinationally equals fifo_rx_f_empty in the same cycle across all modes selected by DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11). Signals: PRESETn, RX_EMPTY, fifo_rx_f_empty, DATA_CONFIG_REG. Source: spec 3.1, 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  a_NL_169_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_RX_EMPTY == core_fifo_rx_f_empty);

  // Plan NL-170. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, DUT_APB.RX_EMPTY.
  // Intent: [property] in i2c, that on the first rising PCLK edge after PRESETn deasserts from LOW to HIGH, DUT_FIFO_RX.counter is 0 and both DUT_I2C_INTERNAL_RX_TX.RX_EMPTY and DUT_APB.RX_EMPTY are HIGH in the same cycle. Signals: PCLK, PRESETn, DUT_FIFO_RX.counter, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, DUT_APB.RX_EMPTY. Source: spec 4.5, 4.6, 5.3, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_170_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> rx_counter == 0 && core_RX_EMPTY && apb_RX_EMPTY);

  // Plan NL-171. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, DUT_APB.RX_EMPTY, DUT_FIFO_RX.counter.
  // Intent: [property] in i2c, that whenever PRESETn remains HIGH after reset deassertion, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY and DUT_APB.RX_EMPTY are HIGH if and only if DUT_FIFO_RX.counter is 0, and are LOW whenever DUT_FIFO_RX.counter is non-zero, in the same cycle. Signals: PRESETn, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, DUT_APB.RX_EMPTY, DUT_FIFO_RX.counter. Source: spec 4.5, 5.3, 8. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_171_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_RX_EMPTY == (rx_counter == 0) && apb_RX_EMPTY == (rx_counter == 0));

  // Plan NL-172. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, DUT_APB.RX_EMPTY, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en.
  // Intent: [property] in i2c, that whenever PRESETn remains HIGH and DUT_I2C_INTERNAL_RX_TX.RX_EMPTY is HIGH, if a write-only push to the RX FIFO occurs with DUT_FIFO_RX.wr_en HIGH and DUT_FIFO_RX.rd_en LOW, then DUT_I2C_INTERNAL_RX_TX.RX_EMPTY and DUT_APB.RX_EMPTY deassert LOW from the next rising PCLK edge. Signals: PCLK, PRESETn, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, DUT_APB.RX_EMPTY, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en. Source: spec 4.5, 5.3, 6.2, 6.3. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_172_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_RX_EMPTY && rx_wr_en && !rx_rd_en |=> !core_RX_EMPTY && !apb_RX_EMPTY);

  // Plan NL-173. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DUT_FIFO_RX.counter, DUT_APB.RX_EMPTY, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, PSELx, PENABLE, PREADY, PWRITE, PADDR, DUT_FIFO_RX.wr_en.
  // Intent: [property] in i2c, that whenever PRESETn remains HIGH and DUT_FIFO_RX.counter is 1 with DUT_APB.RX_EMPTY LOW, if an accepted APB read at PADDR equal to 0x0000_0004 (PSELx HIGH, PENABLE HIGH, PREADY HIGH, PWRITE LOW) occurs while DUT_FIFO_RX.wr_en is LOW, then DUT_APB.RX_EMPTY and DUT_I2C_INTERNAL_RX_TX.RX_EMPTY assert HIGH from the next rising PCLK edge. Signals: PCLK, PRESETn, DUT_FIFO_RX.counter, DUT_APB.RX_EMPTY, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, PSELx, PENABLE, PREADY, PWRITE, PADDR, DUT_FIFO_RX.wr_en. Source: spec 3.1, 4.1, 4.5, 5.2, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_173_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && accepted && rx_addr && !rx_wr_en |=> core_RX_EMPTY && apb_RX_EMPTY);

  // Plan NL-174. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, INT_RX.
  // Intent: [property][open] in i2c, that whenever PRESETn remains HIGH in receive mode (DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] equal to 2'b01) and DUT_I2C_INTERNAL_RX_TX.RX_EMPTY is HIGH, when an assembled word on DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in is pushed into the RX FIFO by asserting DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en HIGH without a simultaneous read, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY and INT_RX deassert LOW from the next rising PCLK edge. Open: the specification (§8) states it needs confirmation whether fifo_rx_wr_en is asserted in normal receive sequencing, so it is undecided whether RX_EMPTY ever deasserts LOW during normal receive operation. Signals: PCLK, PRESETn, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_I2C_INTERNAL_RX_TX.RX_EMPTY, INT_RX. Source: spec 4.2, 4.4, 4.5, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-8, ENV-10, ENV-12, ENV-13. Check: none.
  a_NL_174_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_RX_EMPTY && rx_push_valid |=> !core_RX_EMPTY && !apb_RX_EMPTY);

  // Plan NL-204. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, state_tx, fifo_tx_f_empty, SDA, SCL.
  // Intent: [property] in module_i2c, that when PRESETn is HIGH, DATA_CONFIG_REG[1:0] is 2'b00 (idle mode), and state_tx is in IDLE, state_tx remains in IDLE on the next clock edge and does not initiate a START condition on SDA and SCL even while fifo_tx_f_empty is LOW. Signals: PRESETn, DATA_CONFIG_REG, state_tx, fifo_tx_f_empty, SDA, SCL. Source: spec 4.1, 4.3. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  a_NL_204_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active |=> !tx_active && !(SCL && $fell(SDA)));

  // Plan NL-223. Corner cases none.
  // Referenced plan signals: PRESETn, PCLK, SCL, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data.
  // Intent: [property][open] in i2c, that while PRESETn remains HIGH (1) and DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b10 during an active TX transfer when SCL_ENABLE indicates i2c is driving SCL, i2c advances serial phases using DUT_I2C_INTERNAL_RX_TX.count_send_data compared against DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[13:2] on rising PCLK edges. Open: whether i2c supports slave clock stretching by pausing DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.count_send_data when an external I2C slave holds SCL LOW is not specified. Signals: PRESETn, PCLK, SCL, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data. Source: spec 4.3, 5.4, I2C (UM10204). Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-11, ENV-13. Check: none.
  // Interpretation: Checks timing-match state advance. Independent peer clock release is unavailable.
  a_NL_223_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL_ENABLE && core_count_send_data == divisor |=> $changed(core_state_tx));

  // Plan NL-251. Corner cases none.
  // Referenced plan signals: PRESETn, SDA, DUT_I2C_INTERNAL_RX_TX.SDA.
  // Intent: [property] in i2c, that while PRESETn is 1, top-level SDA directly mirrors DUT_I2C_INTERNAL_RX_TX.SDA in the same cycle without intervening inversion or gating logic. Signals: PRESETn, SDA, DUT_I2C_INTERNAL_RX_TX.SDA. Source: spec 3, 5.1, 8. Env: ENV-1, ENV-2, ENV-6. Check: none.
  a_NL_251_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    SDA == core_SDA);

  // Plan NL-270. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, SDA, SCL, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: [property][open] in i2c, that while PRESETn remains high (1) and DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b00 with DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx in IDLE, no transfer start condition is initiated on SDA and SCL and SDA_ENABLE remains steady across consecutive rising PCLK edges. Open: the specification does not state the exact logic level of SDA_ENABLE while in idle mode (2'b00). Signals: PCLK, PRESETn, SDA, SCL, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  a_NL_270_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active |=> !(SCL && $fell(SDA)) && !SDA_ENABLE && !SCL_ENABLE);

  // Plan NL-271. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, SDA, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE.
  // Intent: [property][open] in i2c, that while PRESETn remains high (1) and DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[1:0] is 2'b10, whenever DUT_I2C_INTERNAL_RX_TX.state_tx enters a byte response state after CONTROLIN_*, ADDRESS_*, DATA0_*, or DATA1_*, DUT_I2C_INTERNAL_RX_TX sets SDA_ENABLE for acknowledge sampling on SDA into DUT_I2C_INTERNAL_RX_TX.RESPONSE, and when NACK is sampled DUT_I2C_INTERNAL_RX_TX.state_tx subsequently enters NACK to retry the transfer. Open: the specification does not define the exact SDA_ENABLE logic level indicating SDA release during the TX acknowledge response state. Signals: PCLK, PRESETn, SDA, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE. Source: spec 4.3, 5.4, I2C (UM10204) I2C6. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-11, ENV-13. Check: none.
  a_NL_271_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && !$past(tx_ack) |-> strong((tx_ack && SCL && !SDA)[->1] ##1 !core_RESPONSE));

  // Plan NL-275. Corner cases none.
  // Referenced plan signals: PRESETn, INT_TX, TX_EMPTY, PSELx, PENABLE, PREADY, PWRITE.
  // Intent: [property] in apb, that while PRESETn is high, INT_TX equals TX_EMPTY in the same clock cycle regardless of PSELx, PENABLE, PREADY, or PWRITE. Signals: PRESETn, INT_TX, TX_EMPTY, PSELx, PENABLE, PREADY, PWRITE. Source: spec 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_275_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_TX == apb_TX_EMPTY);

  // Plan NL-276. Corner cases none.
  // Referenced plan signals: PRESETn, TX_EMPTY, fifo_tx_f_empty, DATA_CONFIG_REG.
  // Intent: [property] in module_i2c, that while PRESETn is high, TX_EMPTY equals fifo_tx_f_empty in the same clock cycle across all operating modes selected by DATA_CONFIG_REG[1:0] (2'b00, 2'b01, 2'b10, and 2'b11). Signals: PRESETn, TX_EMPTY, fifo_tx_f_empty, DATA_CONFIG_REG. Source: spec 4.1, 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  a_NL_276_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_TX_EMPTY == core_fifo_tx_f_empty);

  // Plan NL-277. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, TX_EMPTY, fifo_tx_f_empty.
  // Intent: [property] in module_i2c, that while PRESETn is high, whenever fifo_tx_f_empty remains high across consecutive rising edges of PCLK, TX_EMPTY remains continuously high as a level status output rather than a single-cycle pulse in every cycle that fifo_tx_f_empty is high. Signals: PCLK, PRESETn, TX_EMPTY, fifo_tx_f_empty. Source: spec 4.5, 6.3, 8. Env: ENV-1, ENV-2. Check: none.
  a_NL_277_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_tx_f_empty |-> core_TX_EMPTY);

  // Plan NL-278. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, TX_WRITE_ENA, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY.
  // Intent: [property] in i2c, that on the first rising edge of PCLK after PRESETn deasserts from low to high while TX_WRITE_ENA is low, DUT_FIFO_TX.counter is zero, DUT_FIFO_TX.f_empty is high, and DUT_I2C_INTERNAL_RX_TX.TX_EMPTY and DUT_APB.TX_EMPTY are high in the same cycle. Signals: PCLK, PRESETn, TX_WRITE_ENA, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY. Source: spec 4.5, 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_278_1: assert property (@(posedge PCLK)
    $rose(PRESETn) && !TX_WRITE_ENA |-> tx_counter == 0 && tx_f_empty && core_TX_EMPTY && apb_TX_EMPTY);

  // Plan NL-279. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY, INT_TX.
  // Intent: [property] in i2c, that while PRESETn is high, when DUT_I2C_INTERNAL_RX_TX.TX_EMPTY is high and an APB write to PADDR equal to 0x0000_0000 is accepted (PSELx, PENABLE, PWRITE, and PREADY all high) while TX_RD_EN is low, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY, and INT_TX are low from the next rising edge of PCLK. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY, INT_TX. Source: spec 3.1, 4.1, 4.5, 5.2, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_279_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_TX_EMPTY && accepted && tx_addr && !TX_RD_EN |=> !core_TX_EMPTY && !apb_TX_EMPTY && !INT_TX);

  // Plan NL-280. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DUT_FIFO_TX.counter, TX_RD_EN, TX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY, INT_TX.
  // Intent: [property] in i2c, that while PRESETn is high, when DUT_FIFO_TX.counter is 1, TX_RD_EN is high, and TX_WRITE_ENA is low, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY, and INT_TX transition from low to high from the next rising edge of PCLK. Signals: PCLK, PRESETn, DUT_FIFO_TX.counter, TX_RD_EN, TX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.TX_EMPTY, DUT_APB.TX_EMPTY, INT_TX. Source: spec 4.3, 4.5, 5.3, 6.3. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_280_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && TX_RD_EN && !TX_WRITE_ENA |=> core_TX_EMPTY && apb_TX_EMPTY && INT_TX);

  // Plan NL-281. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, TX_EMPTY, fifo_tx_f_empty.
  // Intent: [property] in module_i2c, that while PRESETn is high and DATA_CONFIG_REG[1:0] is 2'b10, when state_tx is in IDLE and TX_EMPTY and fifo_tx_f_empty are high, state_tx remains in IDLE and does not advance to START on the next rising edge of PCLK. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, TX_EMPTY, fifo_tx_f_empty. Source: spec 4.1, 4.3, 6.3. Env: ENV-1, ENV-2. Check: none.
  a_NL_281_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && core_TX_EMPTY && core_fifo_tx_f_empty |=> !tx_active);

  // Plan NL-285. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, WR_ENA, WRITE_DATA_ON_TX.
  // Intent: [property] in apb, that whenever PRESETn is high, PSELx is 1, PENABLE is 1, PWRITE is 1, and PADDR equals 0x0000_0000, PREADY and WR_ENA are high and WRITE_DATA_ON_TX equals PWDATA in the same cycle. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, WR_ENA, WRITE_DATA_ON_TX. Source: spec 3.1, 4.1, 5.2, 6.1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_285_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr |-> apb_PREADY && apb_WR_ENA && apb_WRITE_DATA_ON_TX == PWDATA);

  // Plan NL-286. Corner cases none.
  // Referenced plan signals: PRESETn, DUT_APB.WRITE_DATA_ON_TX, TX_DATA_IN, DUT_FIFO_TX.data_in.
  // Intent: [property] in i2c, that whenever PRESETn is high, DUT_APB.WRITE_DATA_ON_TX, TX_DATA_IN, and DUT_FIFO_TX.data_in carry the same 32-bit value in the same cycle. Signals: PRESETn, DUT_APB.WRITE_DATA_ON_TX, TX_DATA_IN, DUT_FIFO_TX.data_in. Source: spec 3.1, 5.1, 6.1, 6.2. Env: ENV-1, ENV-2. Check: none.
  a_NL_286_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_WRITE_DATA_ON_TX == TX_DATA_IN && TX_DATA_IN == tx_data_in);

  // Plan NL-287. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WRITE_DATA_ON_TX, DUT_FIFO_TX.f_full, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.mem.
  // Intent: [property] in i2c, that when PRESETn is high, DUT_FIFO_TX.f_full is 0, and an APB write to 0x0000_0000 completes with PSELx equal to 1, PENABLE equal to 1, PWRITE equal to 1, PADDR equal to 0x0000_0000, and PREADY equal to 1, the value on DUT_APB.WRITE_DATA_ON_TX (matching PWDATA) is stored in DUT_FIFO_TX.mem at the pre-write DUT_FIFO_TX.wr_ptr from the next clock edge. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WRITE_DATA_ON_TX, DUT_FIFO_TX.f_full, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.mem. Source: spec 3.1, 4.1, 5.3, 6.1, 6.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_287_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && tx_addr && !tx_f_full |=> tx_mem[{$past(tx_wr_ptr),5'b0} +: 32] == $past(apb_WRITE_DATA_ON_TX));

  // Plan NL-288. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, WR_ENA, WRITE_DATA_ON_TX.
  // Intent: [property] in apb, that when PRESETn is high and an APB write to 0x0000_0000 is in the setup phase with PSELx equal to 1, PENABLE equal to 0, PWRITE equal to 1, and PADDR equal to 0x0000_0000, WR_ENA is low in the same cycle so WRITE_DATA_ON_TX is not pushed during setup, and on the next clock edge when PENABLE is 1 with PWDATA unchanged, WR_ENA is high and WRITE_DATA_ON_TX equals PWDATA. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, WR_ENA, WRITE_DATA_ON_TX. Source: spec 3.1, 5.2, AMBA APB. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_288_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    setup_phase && tx_addr |-> !apb_WR_ENA);

  // Plan NL-289. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, WR_ENA, WRITE_DATA_ON_TX.
  // Intent: [property][open] in apb, that when PRESETn is high and any of PSELx is 0, PENABLE is 0, PWRITE is 0, or PADDR is not equal to 0x0000_0000, WR_ENA is low in the same cycle regardless of WRITE_DATA_ON_TX. Open: the specification does not state whether WRITE_DATA_ON_TX continuously mirrors PWDATA, holds its last value, or is gated to zero when WR_ENA is low. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, WR_ENA, WRITE_DATA_ON_TX. Source: spec 3.1, 5.2, 6.1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_289_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(access_phase && tx_addr) |-> !apb_WR_ENA);

  // Plan NL-290. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PWDATA, WR_ENA, WRITE_DATA_ON_TX.
  // Intent: [property][open] in apb, that on the first rising PCLK edge after PRESETn rises from 0 to 1, WR_ENA is low so WRITE_DATA_ON_TX is not qualified as a TX FIFO write. Open: the specification does not state whether WRITE_DATA_ON_TX is cleared to zero by PRESETn being 0 or is a combinational pass-through of PWDATA. Signals: PCLK, PRESETn, PWDATA, WR_ENA, WRITE_DATA_ON_TX. Source: spec 4.6, 5.2, 6.1, 7. Env: ENV-1, ENV-2, ENV-4. Check: none.
  // Interpretation: Reset release can coincide with an Access in the baseline. Use the APB legal profile for the required startup assumption.
  a_NL_290_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> !apb_WR_ENA);

  // Plan NL-312. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, count_receive_data.
  // Intent: [property][open] in module_i2c, that on the first rising PCLK edge after PRESETn transitions from low to high, count_receive_data is in its cleared reset state. Open: the specification does not state the exact numeric reset value of count_receive_data. Signals: PCLK, PRESETn, count_receive_data. Source: spec 4.6, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_312_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> core_count_receive_data == 0);

  // Plan NL-313. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, count_receive_data, count_send_data, state_rx.
  // Intent: [property][open] in module_i2c, that when PRESETn remains high and DATA_CONFIG_REG[1:0] is 2'b00 (idle mode), 2'b10 (TX mode), or 2'b11 (error mode), from the next rising PCLK edge state_rx does not start an RX transfer and count_receive_data does not govern TX serial phase timing (count_send_data governs TX timing). Open: the specification does not state whether count_receive_data is held unchanged or cleared to its reset value outside RX mode (DATA_CONFIG_REG[1:0]=2'b01). Signals: PCLK, PRESETn, DATA_CONFIG_REG, count_receive_data, count_send_data, state_rx. Source: spec 4.1, 4.4, 5.4. Env: ENV-1, ENV-2. Check: none.
  // Interpretation: RX state selection fragment. Divisor-to-TX cross-dependence review remains external.
  a_NL_313_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> !rx_active);

  // Plan NL-323. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, count_rx, state_rx.
  // Intent: [property][open] in module_i2c, that on the first rising PCLK edge after PRESETn deasserts from low to high, count_rx and state_rx are initialized to their reset state with no RX byte-group sequence in progress. Open: the specification states that PRESETn=0 resets TX/RX control state but does not specify the exact numeric reset value of count_rx. Signals: PCLK, PRESETn, count_rx, state_rx. Source: spec 4.6, 5.4, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_323_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> core_count_rx == 0 && !rx_active);

  // Plan NL-324. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, count_rx.
  // Intent: [property] in module_i2c, that while PRESETn remains high, state_rx is in IDLE, and DATA_CONFIG_REG[1:0] is 2'b00, 2'b10, or 2'b11, count_rx remains unchanged on the next rising PCLK edge because RX receive operation is only enabled when DATA_CONFIG_REG[1:0] is 2'b01. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, count_rx. Source: spec 4.1, 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_324_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> $stable(core_count_rx));

  // Plan NL-338. Corner cases none.
  // Referenced plan signals: PRESETn, PCLK, count_send_data, state_tx.
  // Intent: [property][open] in module_i2c, that after PRESETn is asserted low across a rising PCLK edge and deasserted high, count_send_data is in its reset state on the clock edge following reset deassertion alongside state_tx in IDLE. Open: the specification states that PRESETn low resets TX control state but does not state the exact numeric reset value of count_send_data. Signals: PRESETn, PCLK, count_send_data, state_tx. Source: spec 4.6, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_338_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> core_count_send_data == 0 && !tx_active);

  // Plan NL-339. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, state_tx, count_send_data.
  // Intent: [property][open] in module_i2c, that while PRESETn remains high, DATA_CONFIG_REG[1:0] is 2'b00 (idle mode), and state_tx is in IDLE, state_tx remains in IDLE on the next clock edge and count_send_data does not cause TX serial phase progression. Open: the specification does not state whether count_send_data is held at its reset value or unchanged while state_tx is in IDLE in mode 2'b00, 2'b01, or 2'b11. Signals: PRESETn, DATA_CONFIG_REG, state_tx, count_send_data. Source: spec 4.1, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_NL_339_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active |=> !tx_active);

  // Plan NL-348. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, count_timeout, state_tx.
  // Intent: [property][open] in module_i2c, that after PRESETn is asserted low across a rising PCLK edge and then deasserts high, count_timeout and state_tx start from their reset TX control state on the first rising PCLK edge with PRESETn high. Open: the specification states that PRESETn=0 resets TX control state but does not specify the exact numeric reset value of count_timeout. Signals: PCLK, PRESETn, count_timeout, state_tx. Source: spec 4.6, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_348_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> core_count_timeout == 0 && !tx_active);

  // Plan NL-364. Corner cases none.
  // Referenced plan signals: PRESETn, state_tx, count_tx.
  // Intent: [property][open] in module_i2c, that on the first rising PCLK edge after PRESETn deasserts from LOW to HIGH, TX control state including state_tx and count_tx is in its reset state before transfer progression begins. Open: the specification does not state the exact numeric reset value of count_tx. Signals: PRESETn, state_tx, count_tx. Source: spec 4.6, 5.4, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_364_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> core_count_tx == 0 && !tx_active);

  // Plan NL-461. Corner cases none.
  // Referenced plan signals: PRESETn, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_FIFO_RX.data_in.
  // Intent: [property] in i2c, that on every rising PCLK edge while PRESETn is high, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_DATA_IN, and DUT_FIFO_RX.data_in are equal in the same cycle. Signals: PRESETn, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_FIFO_RX.data_in. Source: spec 5.1, 6.2, 6.3. Env: ENV-1, ENV-2. Check: none.
  a_NL_461_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_data_in == RX_DATA_IN && RX_DATA_IN == rx_data_in);

  // Plan NL-462. Corner cases none.
  // Referenced plan signals: PRESETn, DATA_CONFIG_REG, state_rx, fifo_rx_data_in.
  // Intent: [property][open] in module_i2c, that after PRESETn is deasserted high and while DATA_CONFIG_REG[1:0] remains 2'b00, state_rx remains in IDLE and fifo_rx_data_in is not updated by RX serial sampling from the next clock edge onward. Open: the specification states PRESETn=0 resets TX/RX control state but does not specify the exact reset value of fifo_rx_data_in or whether fifo_rx_data_in is cleared or held when DATA_CONFIG_REG[1:0] is not 2'b01. Signals: PRESETn, DATA_CONFIG_REG, state_rx, fifo_rx_data_in. Source: spec 4.1, 4.4, 4.6, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_462_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active |=> !rx_active && $stable(core_fifo_rx_data_in));

  // Plan NL-474. Corner cases none.
  // Referenced plan signals: PRESETn, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_FIFO_RX.wr_en.
  // Intent: [property] in i2c, that on every clock cycle while PRESETn is high, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_WRITE_ENA, and DUT_FIFO_RX.wr_en have the same value in the same cycle. Signals: PRESETn, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_FIFO_RX.wr_en. Source: spec 5.1, 6.2, 6.3. Env: ENV-1, ENV-2. Check: none.
  a_NL_474_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_wr_en == RX_WRITE_ENA && RX_WRITE_ENA == rx_wr_en);

  // Plan NL-475. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, fifo_rx_wr_en.
  // Intent: [property] in module_i2c, that on the first rising edge of PCLK after PRESETn deasserts high, fifo_rx_wr_en is low, and whenever state_rx is in IDLE and DATA_CONFIG_REG[1:0] is not 2'b01 (2'b00, 2'b10, or 2'b11), fifo_rx_wr_en remains low in the same cycle. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, fifo_rx_wr_en. Source: spec 4.1, 4.4, 4.6, 6.3. Env: ENV-1, ENV-2. Check: none.
  a_NL_475_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> !core_fifo_rx_wr_en);

  // Plan NL-475. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, fifo_rx_wr_en.
  // Intent: [property] in module_i2c, that on the first rising edge of PCLK after PRESETn deasserts high, fifo_rx_wr_en is low, and whenever state_rx is in IDLE and DATA_CONFIG_REG[1:0] is not 2'b01 (2'b00, 2'b10, or 2'b11), fifo_rx_wr_en remains low in the same cycle. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, fifo_rx_wr_en. Source: spec 4.1, 4.4, 4.6, 6.3. Env: ENV-1, ENV-2. Check: none.
  a_NL_475_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |-> !core_fifo_rx_wr_en);

  // Plan NL-486. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, state_tx, fifo_tx_rd_en.
  // Intent: [property] in module_i2c, that on the first rising PCLK edge after PRESETn deasserts from low to high, state_tx is in IDLE and fifo_tx_rd_en is low. Signals: PCLK, PRESETn, state_tx, fifo_tx_rd_en. Source: spec 4.3, 4.6, 7. Env: ENV-1, ENV-2. Check: none.
  a_NL_486_1: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> !tx_active && !core_fifo_tx_rd_en);

  // Plan NL-487. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, fifo_tx_rd_en.
  // Intent: [property] in module_i2c, that while PRESETn remains high, state_tx is in IDLE, and DATA_CONFIG_REG[1:0] is 2'b01 or 2'b11, fifo_tx_rd_en is low on the same cycle and from the next rising PCLK edge state_tx remains in IDLE and fifo_tx_rd_en remains low. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, fifo_tx_rd_en. Source: spec 4.1, 4.3, 4.4, 4.5. Env: ENV-1, ENV-2. Check: none.
  // Interpretation: Keeps the generated plan mode restriction, which conflicts with the RTL mode-01 TX START guard.
  a_NL_487_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && mode inside {2'd1,2'd3} |-> !core_fifo_tx_rd_en ##1 (!tx_active && !core_fifo_tx_rd_en));

  // Plan NL-505. Corner cases none.
  // Referenced plan signals: PRESETn, PSELx, PENABLE, DUT_APB.RD_ENA, DUT_FIFO_RX.rd_ptr.
  // Intent: [property] in i2c, that while PRESETn is high, during an APB idle or setup phase (PSELx is low or PENABLE is low), DUT_APB.RD_ENA is low in the same cycle and DUT_FIFO_RX.rd_ptr remains unchanged on the next clock edge. Signals: PRESETn, PSELx, PENABLE, DUT_APB.RD_ENA, DUT_FIFO_RX.rd_ptr. Source: AMBA APB, spec 3.1, 5.2, 5.3. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_NL_505_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |-> !apb_RD_ENA ##1 $stable(rx_rd_ptr));

  // Plan NL-566. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, fifo_tx_rd_en.
  // Intent: [property] in module_i2c, that while PRESETn remains high, when state_tx is in IDLE and DATA_CONFIG_REG[1:0] is 2'b01 or 2'b11, state_tx remains in IDLE on the next clock edge and fifo_tx_rd_en stays low in the same cycle. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, fifo_tx_rd_en. Source: spec 4.1, 4.3, 4.4, 4.5. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  // Interpretation: Keeps the generated plan mode restriction, which conflicts with the RTL mode-01 TX START guard.
  a_NL_566_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && mode inside {2'd1,2'd3} |-> !core_fifo_tx_rd_en ##1 !tx_active);

  // Plan NL-595. Corner cases none.
  // Referenced plan signals: PCLK, PRESETn, PSELx, PENABLE, PADDR, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.wr_ptr.
  // Intent: [property] in i2c, that while PRESETn is high (1), during an APB idle cycle (PSELx low (0)) or an APB setup phase (PSELx high (1) and PENABLE low (0)) for any address including PADDR equal to 0x0000_0000, DUT_FIFO_TX.wr_en is low (0) in the same cycle and DUT_FIFO_TX.wr_ptr remains unchanged on the next rising PCLK edge. Signals: PCLK, PRESETn, PSELx, PENABLE, PADDR, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.wr_ptr. Source: spec 3.1, 5.2, AMBA APB. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. Check: none.
  a_NL_595_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |-> !tx_wr_en ##1 $stable(tx_wr_ptr));

  // Plan NL-415. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [property] in fifo, that while reset is 0, when wr_en is 0 and rd_en is 0, counter and f_empty remain unchanged on the next clock edge; when counter is 0 (f_empty is 1), wr_en is 1, and rd_en is 0, f_empty deasserts to 0 on the next clock edge; and when counter is 1, wr_en is 0, and rd_en is 1, f_empty asserts to 1 on the next clock edge. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_415_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en |=> $stable({tx_counter,tx_f_empty}));

  // Plan NL-415. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [property] in fifo, that while reset is 0, when wr_en is 0 and rd_en is 0, counter and f_empty remain unchanged on the next clock edge; when counter is 0 (f_empty is 1), wr_en is 1, and rd_en is 0, f_empty deasserts to 0 on the next clock edge; and when counter is 1, wr_en is 0, and rd_en is 1, f_empty asserts to 1 on the next clock edge. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_415_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_push_valid && !tx_rd_en |=> !tx_f_empty);

  // Plan NL-415. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [property] in fifo, that while reset is 0, when wr_en is 0 and rd_en is 0, counter and f_empty remain unchanged on the next clock edge; when counter is 0 (f_empty is 1), wr_en is 1, and rd_en is 0, f_empty deasserts to 0 on the next clock edge; and when counter is 1, wr_en is 0, and rd_en is 1, f_empty asserts to 1 on the next clock edge. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_415_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && tx_pop_valid && !tx_wr_en |=> tx_f_empty);

  // Plan NL-415. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [property] in fifo, that while reset is 0, when wr_en is 0 and rd_en is 0, counter and f_empty remain unchanged on the next clock edge; when counter is 0 (f_empty is 1), wr_en is 1, and rd_en is 0, f_empty deasserts to 0 on the next clock edge; and when counter is 1, wr_en is 0, and rd_en is 1, f_empty asserts to 1 on the next clock edge. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_415_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en |=> $stable({rx_counter,rx_f_empty}));

  // Plan NL-415. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [property] in fifo, that while reset is 0, when wr_en is 0 and rd_en is 0, counter and f_empty remain unchanged on the next clock edge; when counter is 0 (f_empty is 1), wr_en is 1, and rd_en is 0, f_empty deasserts to 0 on the next clock edge; and when counter is 1, wr_en is 0, and rd_en is 1, f_empty asserts to 1 on the next clock edge. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_415_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_push_valid && !rx_rd_en |=> !rx_f_empty);

  // Plan NL-415. Corner cases none.
  // Referenced plan signals: reset, wr_en, rd_en, counter, f_empty.
  // Intent: [property] in fifo, that while reset is 0, when wr_en is 0 and rd_en is 0, counter and f_empty remain unchanged on the next clock edge; when counter is 0 (f_empty is 1), wr_en is 1, and rd_en is 0, f_empty deasserts to 0 on the next clock edge; and when counter is 1, wr_en is 0, and rd_en is 1, f_empty asserts to 1 on the next clock edge. Signals: reset, wr_en, rd_en, counter, f_empty. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_NL_415_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && rx_pop_valid && !rx_wr_en |=> rx_f_empty);
