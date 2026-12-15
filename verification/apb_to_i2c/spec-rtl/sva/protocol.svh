  // V-APB-1 / P83 / no MM tag
  // Source §3.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PREADY
  // Intent When PSELx=1, PENABLE=1, and PADDR selects an implemented operation (0x0000_0000 with PWRITE=1, 0x0000_0004 with PWRITE=0, 0x0000_0008 with PWRITE=1, or 0x0000_000C with PWRITE=1), PREADY is asserted (1) in the same cycle.
  a_V_APB_1_P83: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> PREADY);

  // V-APB-2 / P84 / no MM tag
  // Source §3.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PREADY, TX_WRITE_ENA, RX_RD_EN, DUT_APB.WR_ENA, DUT_APB.RD_ENA, REGISTER_CONFIG, TIMEOUT_CONFIG
  // Intent When PSELx=0 or during the APB Setup phase (PSELx=1, PENABLE=0), PREADY, TX_WRITE_ENA (DUT_APB.WR_ENA), and RX_RD_EN (DUT_APB.RD_ENA) remain 0 in the same cycle, and REGISTER_CONFIG and TIMEOUT_CONFIG hold their values on the next posedge PCLK (when PRESETn=1).
  a_V_APB_2_P84: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |-> !PREADY && !TX_WRITE_ENA && !RX_RD_EN);

  // V-APB-2 / P84 / no MM tag
  // Source §3.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PREADY, TX_WRITE_ENA, RX_RD_EN, DUT_APB.WR_ENA, DUT_APB.RD_ENA, REGISTER_CONFIG, TIMEOUT_CONFIG
  // Intent When PSELx=0 or during the APB Setup phase (PSELx=1, PENABLE=0), PREADY, TX_WRITE_ENA (DUT_APB.WR_ENA), and RX_RD_EN (DUT_APB.RD_ENA) remain 0 in the same cycle, and REGISTER_CONFIG and TIMEOUT_CONFIG hold their values on the next posedge PCLK (when PRESETn=1).
  a_V_APB_2_P84_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |=> $stable({REGISTER_CONFIG,TIMEOUT_CONFIG}));

  // V-APB-3 / P475 / no MM tag
  // Source §3.1, §4.1, §5.2
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PWDATA, TX_WRITE_ENA, TX_DATA_IN, DUT_APB.WR_ENA, DUT_APB.WRITE_DATA_ON_TX
  // Intent When PSELx=1, PENABLE=1, PWRITE=1, and PADDR=0x0000_0000, TX_WRITE_ENA (DUT_APB.WR_ENA) asserts (1) and TX_DATA_IN (DUT_APB.WRITE_DATA_ON_TX) equals PWDATA[31:0] in the same cycle; for all other input combinations TX_WRITE_ENA is 0.
  a_V_APB_3_P475: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA == (access_phase && tx_addr));

  // V-APB-3 / P475 / no MM tag
  // Source §3.1, §4.1, §5.2
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PWDATA, TX_WRITE_ENA, TX_DATA_IN, DUT_APB.WR_ENA, DUT_APB.WRITE_DATA_ON_TX
  // Intent When PSELx=1, PENABLE=1, PWRITE=1, and PADDR=0x0000_0000, TX_WRITE_ENA (DUT_APB.WR_ENA) asserts (1) and TX_DATA_IN (DUT_APB.WRITE_DATA_ON_TX) equals PWDATA[31:0] in the same cycle; for all other input combinations TX_WRITE_ENA is 0.
  a_V_APB_3_P475_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA |-> TX_DATA_IN == PWDATA && tx_data_in == PWDATA);

  // V-APB-4 / P63 / no MM tag
  // Source §3.1, §4.1, §4.2, §5.2
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PRDATA, RX_RD_EN, RX_DATA_OUT, DUT_APB.RD_ENA, DUT_FIFO_RX.data_out
  // Intent When PSELx=1, PENABLE=1, PWRITE=0, and PADDR=0x0000_0004, RX_RD_EN (DUT_APB.RD_ENA) asserts (1) and PRDATA[31:0] equals RX_DATA_OUT (DUT_FIFO_RX.data_out) in the same cycle; for all other input combinations RX_RD_EN is 0.
  a_V_APB_4_P63: assert property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RD_EN == (access_phase && rx_addr));

  // V-APB-4 / P63 / no MM tag
  // Source §3.1, §4.1, §4.2, §5.2
  // Corner case IDs none
  // Signals PSELx, PENABLE, PWRITE, PADDR, PRDATA, RX_RD_EN, RX_DATA_OUT, DUT_APB.RD_ENA, DUT_FIFO_RX.data_out
  // Intent When PSELx=1, PENABLE=1, PWRITE=0, and PADDR=0x0000_0004, RX_RD_EN (DUT_APB.RD_ENA) asserts (1) and PRDATA[31:0] equals RX_DATA_OUT (DUT_FIFO_RX.data_out) in the same cycle; for all other input combinations RX_RD_EN is 0.
  a_V_APB_4_P63_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RD_EN |-> PRDATA == RX_DATA_OUT && PRDATA == rx_data_out);

  // V-APB-5 / P85 / no MM tag
  // Source §3.1, §4.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG
  // Intent When PRESETn=1 and an APB write to 0x0000_0008 completes (PSELx=1, PENABLE=1, PWRITE=1, PREADY=1, PADDR=0x0000_0008), REGISTER_CONFIG (DUT_APB.INTERNAL_I2C_REGISTER_CONFIG) updates to PWDATA[13:0] on posedge PCLK and remains unchanged on cycles without an accepted write to 0x0000_0008.
  a_V_APB_5_P85: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write |=> REGISTER_CONFIG == $past(PWDATA[13:0]));

  // V-APB-5 / P85 / no MM tag
  // Source §3.1, §4.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG
  // Intent When PRESETn=1 and an APB write to 0x0000_0008 completes (PSELx=1, PENABLE=1, PWRITE=1, PREADY=1, PADDR=0x0000_0008), REGISTER_CONFIG (DUT_APB.INTERNAL_I2C_REGISTER_CONFIG) updates to PWDATA[13:0] on posedge PCLK and remains unchanged on cycles without an accepted write to 0x0000_0008.
  a_V_APB_5_P85_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !cfg_write |=> $stable(REGISTER_CONFIG));

  // V-APB-6 / P86 / no MM tag
  // Source §3.1, §4.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, TIMEOUT_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT
  // Intent When PRESETn=1 and an APB write to 0x0000_000C completes (PSELx=1, PENABLE=1, PWRITE=1, PREADY=1, PADDR=0x0000_000C), TIMEOUT_CONFIG (DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT) updates to PWDATA[13:0] on posedge PCLK and remains unchanged on cycles without an accepted write to 0x0000_000C.
  a_V_APB_6_P86: assert property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write |=> TIMEOUT_CONFIG == $past(PWDATA[13:0]));

  // V-APB-6 / P86 / no MM tag
  // Source §3.1, §4.1, §5.2, AMBA APB Protocol Specification
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, TIMEOUT_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT
  // Intent When PRESETn=1 and an APB write to 0x0000_000C completes (PSELx=1, PENABLE=1, PWRITE=1, PREADY=1, PADDR=0x0000_000C), TIMEOUT_CONFIG (DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT) updates to PWDATA[13:0] on posedge PCLK and remains unchanged on cycles without an accepted write to 0x0000_000C.
  a_V_APB_6_P86_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !timeout_write |=> $stable(TIMEOUT_CONFIG));

  // V-APB-10 / P87 / no MM tag
  // Source §3.1, §4.1
  // Corner case IDs none
  // Signals PCLK, PRESETn, PADDR, PWRITE, PSELx, PENABLE, PREADY, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_WRITE_ENA, RX_RD_EN
  // Intent When PRESETn=1, an accepted APB write to 0x0000_0008 never modifies TIMEOUT_CONFIG or asserts TX_WRITE_ENA/RX_RD_EN, and an accepted APB write to 0x0000_000C never modifies REGISTER_CONFIG or asserts TX_WRITE_ENA/RX_RD_EN.
  a_V_APB_10_P87: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write || timeout_write) |-> !TX_WRITE_ENA && !RX_RD_EN);

  // V-APB-10 / P87 / no MM tag
  // Source §3.1, §4.1
  // Corner case IDs none
  // Signals PCLK, PRESETn, PADDR, PWRITE, PSELx, PENABLE, PREADY, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_WRITE_ENA, RX_RD_EN
  // Intent When PRESETn=1, an accepted APB write to 0x0000_0008 never modifies TIMEOUT_CONFIG or asserts TX_WRITE_ENA/RX_RD_EN, and an accepted APB write to 0x0000_000C never modifies REGISTER_CONFIG or asserts TX_WRITE_ENA/RX_RD_EN.
  a_V_APB_10_P87_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write |=> $stable(TIMEOUT_CONFIG));

  // V-APB-10 / P87 / no MM tag
  // Source §3.1, §4.1
  // Corner case IDs none
  // Signals PCLK, PRESETn, PADDR, PWRITE, PSELx, PENABLE, PREADY, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_WRITE_ENA, RX_RD_EN
  // Intent When PRESETn=1, an accepted APB write to 0x0000_0008 never modifies TIMEOUT_CONFIG or asserts TX_WRITE_ENA/RX_RD_EN, and an accepted APB write to 0x0000_000C never modifies REGISTER_CONFIG or asserts TX_WRITE_ENA/RX_RD_EN.
  a_V_APB_10_P87_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write |=> $stable(REGISTER_CONFIG));

  // V-TX-1 / P132 / no MM tag
  // Source §4.1, §4.3, §4.5
  // Corner case IDs none
  // Signals PCLK, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_F_EMPTY, IDLE, START
  // Intent When DATA_CONFIG_REG[1:0] is 2'b00 (idle), 2'b01 (receive), or 2'b11 (error) and state_tx is IDLE, state_tx never transitions to START on posedge PCLK even when TX FIFO is non-empty.
  a_V_TX_1_P132: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 2 && !tx_active |=> !tx_start);

  // V-TX-2 / P133 / no MM tag
  // Source §4.1, §4.3, §4.5
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, TX_F_EMPTY, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE, START
  // Intent When PRESETn=1, state_tx is IDLE, DATA_CONFIG_REG[1:0] == 2'b10 (transmit mode), TX_F_EMPTY == 0, and timeout gating allows progress (count_timeout < TIMEOUT_TX), state_tx transitions to START on posedge PCLK.
  a_V_TX_2_P133: assert property (@(posedge PCLK) disable iff (!PRESETn)
    ready_to_transmit |=> tx_start);

  // V-TX-3 / P134 / no MM tag
  // Source §4.3, §5.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_tx, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, IDLE, START, CONTROLIN_1, CONTROLIN_8, RESPONSE_CIN, ADDRESS_1, ADDRESS_8, RESPONSE_ADDRESS, DATA0_1, DATA0_8, RESPONSE_DATA0_1, DATA1_1, DATA1_8, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP
  // Intent Once TX starts from IDLE, state_tx sequences in order through START, CONTROLIN_1..CONTROLIN_8, RESPONSE_CIN, ADDRESS_1..ADDRESS_8, RESPONSE_ADDRESS, DATA0_1..DATA0_8, RESPONSE_DATA0_1, DATA1_1..DATA1_8, RESPONSE_DATA1_1, STOP, and IDLE (via DELAY_BYTES on ACK or NACK on NACK), pacing each phase by comparing count_send_data against DATA_CONFIG_REG[13:2].
  a_V_TX_3_P134: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(tx_start) |-> strong(tx_phases ##[1:$] !tx_active));

  // V-TX-3 / P134 / no MM tag
  // Source §4.3, §5.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_tx, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, IDLE, START, CONTROLIN_1, CONTROLIN_8, RESPONSE_CIN, ADDRESS_1, ADDRESS_8, RESPONSE_ADDRESS, DATA0_1, DATA0_8, RESPONSE_DATA0_1, DATA1_1, DATA1_8, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP
  // Intent Once TX starts from IDLE, state_tx sequences in order through START, CONTROLIN_1..CONTROLIN_8, RESPONSE_CIN, ADDRESS_1..ADDRESS_8, RESPONSE_ADDRESS, DATA0_1..DATA0_8, RESPONSE_DATA0_1, DATA1_1..DATA1_8, RESPONSE_DATA1_1, STOP, and IDLE (via DELAY_BYTES on ACK or NACK on NACK), pacing each phase by comparing count_send_data against DATA_CONFIG_REG[13:2].
  a_V_TX_3_P134_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && core_count_send_data != divisor |=> $stable(core_state_tx));

  // V-TX-4 / P1 / no MM tag
  // Source §4.3, I2C-bus Specification (UM10204) (I2C2) (§4.3, I2C-bus Specification (UM10204))
  // Corner case IDs none
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, START, STOP
  // Intent During TX mode, leaving IDLE through START produces a valid I2C START condition on the bus (SDA transitions HIGH-to-LOW while SCL is HIGH), and executing STOP produces a valid I2C STOP condition (SDA transitions LOW-to-HIGH while SCL is HIGH).
  a_V_TX_4_P1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_start) |-> strong(tx_start[*0:$] ##1 bus_start));

  // V-TX-4 / P1 / no MM tag
  // Source §4.3, I2C-bus Specification (UM10204) (I2C2) (§4.3, I2C-bus Specification (UM10204))
  // Corner case IDs none
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, START, STOP
  // Intent During TX mode, leaving IDLE through START produces a valid I2C START condition on the bus (SDA transitions HIGH-to-LOW while SCL is HIGH), and executing STOP produces a valid I2C STOP condition (SDA transitions LOW-to-HIGH while SCL is HIGH).
  a_V_TX_4_P1_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_stop) |-> strong(tx_stop[*0:$] ##1 bus_stop));

  // V-TX-5 / P2 / no MM tag
  // Source §4.3, I2C-bus Specification (UM10204) (I2C3) (§4.3, I2C-bus Specification (UM10204))
  // Corner case IDs none
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, CONTROLIN_1, ADDRESS_1, DATA0_1, DATA1_1
  // Intent During TX data bit phases (CONTROLIN_1..8, ADDRESS_1..8, DATA0_1..8, DATA1_1..8), SDA remains stable whenever SCL is HIGH and only changes while SCL is LOW.
  a_V_TX_5_P2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL && $past(SCL) |-> $stable(SDA));

  // V-TX-6 / P3 / no MM tag
  // Source §4.3, §5.4, I2C-bus Specification (UM10204) (I2C1, I2C5) (§4.3, §5.4, I2C-bus Specification (UM10204))
  // Corner case IDs none
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.RESPONSE, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1
  // Intent During each TX response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), the controller releases SDA for slave acknowledge drive and samples SDA into DUT_I2C_INTERNAL_RX_TX.RESPONSE while SCL is HIGH (0=ACK, 1=NACK).
  a_V_TX_6_P3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL |=> core_RESPONSE == $past(SDA));

  // V-TX-7 / P191 / no MM tag
  // Source §4.3, §5.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_tx, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP
  // Intent At the completion of any TX response phase, if RESPONSE==0 (ACK) then state_tx advances via DELAY_BYTES and count_tx to the next byte phase (or STOP after DATA1); if RESPONSE==1 (NACK) then state_tx enters NACK and retries the byte phase indicated by count_tx.
  a_V_TX_7_P191: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && core_RESPONSE |=> core_state_tx == NACK);

  // V-TX-7 / P191 / no MM tag
  // Source §4.3, §5.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_tx, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP
  // Intent At the completion of any TX response phase, if RESPONSE==0 (ACK) then state_tx advances via DELAY_BYTES and count_tx to the next byte phase (or STOP after DATA1); if RESPONSE==1 (NACK) then state_tx enters NACK and retries the byte phase indicated by count_tx.
  a_V_TX_7_P191_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && !core_RESPONSE && core_state_tx != ACK_D1 |=> core_state_tx == DELAY_BYTES);

  // V-TX-7 / P191 / no MM tag
  // Source §4.3, §5.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_tx, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP
  // Intent At the completion of any TX response phase, if RESPONSE==0 (ACK) then state_tx advances via DELAY_BYTES and count_tx to the next byte phase (or STOP after DATA1); if RESPONSE==1 (NACK) then state_tx enters NACK and retries the byte phase indicated by count_tx.
  a_V_TX_7_P191_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && !core_RESPONSE && core_state_tx == ACK_D1 |=> tx_stop);

  // V-TX-8 / P192 / no MM tag
  // Source §4.3, §6.3
  // Corner case IDs none
  // Signals TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_FIFO_TX.rd_ptr, RESPONSE_DATA1_1, IDLE
  // Intent TX FIFO read-enable TX_RD_EN (DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en) is asserted once per acknowledged 32-bit frame after RESPONSE_DATA1_1 completes with ACK, advancing DUT_FIFO_TX.rd_ptr, and is never asserted during IDLE, earlier byte phases, or upon NACK.
  a_V_TX_8_P192: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RD_EN |-> tx_frame_open && tx_final_ack && !$past(TX_RD_EN));

  // V-TX-8 / P192 / no MM tag
  // Source §4.3, §6.3
  // Corner case IDs none
  // Signals TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_FIFO_TX.rd_ptr, RESPONSE_DATA1_1, IDLE
  // Intent TX FIFO read-enable TX_RD_EN (DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en) is asserted once per acknowledged 32-bit frame after RESPONSE_DATA1_1 completes with ACK, advancing DUT_FIFO_TX.rd_ptr, and is never asserted during IDLE, earlier byte phases, or upon NACK.
  a_V_TX_8_P192_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_state_tx == ACK_D1 && tx_response_complete && !core_RESPONSE && tx_pending |=> TX_RD_EN);

  // V-TX-9 / P135 / no MM tag
  // Source §4.3
  // Corner case IDs none
  // Signals PCLK, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_F_EMPTY, TX_RD_EN, REGISTER_CONFIG, IDLE
  // Intent When state_tx is IDLE and TX_F_EMPTY==1, state_tx remains IDLE on posedge PCLK and TX_RD_EN remains 0 even if TX mode is selected.
  a_V_TX_9_P135: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && tx_f_empty |=> !tx_active && !TX_RD_EN);

  // V-TX-10 / P450 / no MM tag
  // Source §4.3, §4.5, §5.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE, START
  // Intent In TX IDLE, DUT_I2C_INTERNAL_RX_TX.count_timeout is maintained and compared against TIMEOUT_CONFIG (TIMEOUT_TX); when count_timeout >= TIMEOUT_TX, state_tx does not leave IDLE to start a new transfer.
  a_V_TX_10_P450: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && timeout_count >= TIMEOUT_CONFIG |=> !tx_active);

  // V-RX-1 / P136 / no MM tag
  // Source §4.1, §4.4, §4.5
  // Corner case IDs none
  // Signals PCLK, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, IDLE, START
  // Intent When DATA_CONFIG_REG[1:0] is 2'b00 (idle), 2'b10 (transmit), or 2'b11 (error) and state_rx is IDLE, state_rx never transitions to START on posedge PCLK.
  a_V_RX_1_P136: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> !rx_start);

  // V-RX-2 / P137 / no MM tag
  // Source §4.4, §5.4
  // Corner case IDs none
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL, IDLE, START, CONTROLIN_1, ADDRESS_1, DATA0_1, DATA1_1, STOP
  // Intent When RX mode is selected (DATA_CONFIG_REG[1:0] == 2'b01) and a valid I2C frame is received on SDA and SCL, state_rx sequences across START, CONTROLIN_1..8 + RESPONSE_CIN, ADDRESS_1..8 + RESPONSE_ADDRESS, DATA0_1..8 + RESPONSE_DATA0_1, DATA1_1..8 + RESPONSE_DATA1_1, and STOP/IDLE using count_rx and count_receive_data compared against DATA_CONFIG_REG[13:2].
  // A decoded bus START triggers the obligation. A resolved peer model and compatible framing assumptions are needed to constrain the rest of the external frame.
  a_V_RX_2_P137: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && bus_start && !rx_active && !rx_f_full |-> strong((core_state_rx == START)[->1] ##[1:$] rx_phases ##[1:$] !rx_active));

  // V-RX-3 / P138 / no MM tag
  // Source §4.4, §5.4, I2C-bus Specification (UM10204) (I2C3) (§4.4, §5.4, I2C-bus Specification (UM10204))
  // Corner case IDs none
  // Signals SDA, SCL, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, REGISTER_CONFIG
  // Intent During RX data bit phases (CONTROLIN_1..8, ADDRESS_1..8, DATA0_1..8, DATA1_1..8), RX samples SDA into RX_DATA_IN (DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in[31:0]) only when SCL is HIGH and within the timing window determined by DATA_CONFIG_REG[13:2].
  // SCL-low data hold plus the open divisor-match and bit-map candidate. Exact sample windows are unspecified.
  a_V_RX_3_P138: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && !SCL |=> $stable(RX_DATA_IN));

  // V-RX-3 / P138 / no MM tag
  // Source §4.4, §5.4, I2C-bus Specification (UM10204) (I2C3) (§4.4, §5.4, I2C-bus Specification (UM10204))
  // Corner case IDs none
  // Signals SDA, SCL, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, REGISTER_CONFIG
  // Intent During RX data bit phases (CONTROLIN_1..8, ADDRESS_1..8, DATA0_1..8, DATA1_1..8), RX samples SDA into RX_DATA_IN (DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in[31:0]) only when SCL is HIGH and within the timing window determined by DATA_CONFIG_REG[13:2].
  // SCL-low data hold plus the open divisor-match and bit-map candidate. Exact sample windows are unspecified.
  a_V_RX_3_P138_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && SCL && core_count_receive_data == divisor |=> RX_DATA_IN[$past(rx_msb_index)] == $past(SDA));

  // V-RX-4 / P193 / no MM tag
  // Source §4.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_rx, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP, IDLE
  // Intent In RX response phases (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), the RX state machine evaluates acknowledge state and advances through DELAY_BYTES (on ACK) or NACK handling (on NACK) before cleanly transitioning to STOP or IDLE.
  a_V_RX_4_P193: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && core_RESPONSE |=> core_state_rx == NACK);

  // V-RX-4 / P193 / no MM tag
  // Source §4.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_rx, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP, IDLE
  // Intent In RX response phases (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), the RX state machine evaluates acknowledge state and advances through DELAY_BYTES (on ACK) or NACK handling (on NACK) before cleanly transitioning to STOP or IDLE.
  a_V_RX_4_P193_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && !core_RESPONSE && core_state_rx != ACK_D1 |=> core_state_rx == DELAY_BYTES);

  // V-RX-4 / P193 / no MM tag
  // Source §4.4
  // Corner case IDs none
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_rx, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, DELAY_BYTES, NACK, STOP, IDLE
  // Intent In RX response phases (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), the RX state machine evaluates acknowledge state and advances through DELAY_BYTES (on ACK) or NACK handling (on NACK) before cleanly transitioning to STOP or IDLE.
  a_V_RX_4_P193_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && !core_RESPONSE && core_state_rx == ACK_D1 |=> core_state_rx inside {DELAY_BYTES,STOP});

  // V-RX-5 / P66 / no MM tag
  // Source §4.2, §6.3, §8
  // Corner case IDs none
  // Signals RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_F_FULL, DUT_FIFO_RX.counter, PRDATA
  // Intent Upon completing a valid 32-bit reception in RX mode while DUT_FIFO_RX is not full, RX_WRITE_ENA (DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en) asserts to push RX_DATA_IN (fifo_rx_data_in[31:0]) into DUT_FIFO_RX so software can read it via APB address 0x0000_0004.
  a_V_RX_5_P66: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) && !rx_f_full |-> s_eventually (RX_WRITE_ENA && rx_wr_en));

  // V-RX-6 / P340 / no MM tag
  // Source §3, §5.4, §6.3
  // Corner case IDs none
  // Signals SDA_ENABLE, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA, DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent SDA_ENABLE (DUT_I2C_INTERNAL_RX_TX.ENABLE_SDA) and SCL_ENABLE (DUT_I2C_INTERNAL_RX_TX.ENABLE_SCL) indicate SDA and SCL drive-control phases according to TX and RX FSM phase.
  // DEPENDS ON Q6
  a_V_RX_6_P340: assert property (@(posedge PCLK) disable iff (!PRESETn)
    SDA_ENABLE == core_ENABLE_SDA && SCL_ENABLE == core_ENABLE_SCL);

  // P4 / P4 / new
  // Source spec 4.1, 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, SCL, BR_CLK_O, BR_CLK_O_RX
  // Intent [property] in module_i2c, that in transmit mode (DATA_CONFIG_REG[1:0] == 2'b10) with PRESETn remaining high, SCL is driven by the TX serial clock BR_CLK_O on the same cycle throughout active TX phases rather than by BR_CLK_O_RX, and in receive mode (DATA_CONFIG_REG[1:0] == 2'b01) BR_CLK_O does not drive SCL. Signals: PRESETn, DATA_CONFIG_REG, state_tx, SCL, BR_CLK_O, BR_CLK_O_RX. Source: spec 4.1, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none. Mismatch: new.
  a_P4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_active |-> SCL == tx_scl);

  // P14 / P14 / no MM tag
  // Source spec 4.1, 5.4
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, count_send_data, BR_CLK_O
  // Intent [property] in module_i2c, that in transmit mode (DATA_CONFIG_REG[1:0] == 2'b10) with PRESETn remaining high, programming a larger timing divisor in DATA_CONFIG_REG[13:2] produces a longer BR_CLK_O high-and-low bit period during TX data bit phases (CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, DATA1_1 through DATA1_8) as count_send_data advances through each phase. Signals: PRESETn, DATA_CONFIG_REG, state_tx, count_send_data, BR_CLK_O. Source: spec 4.1, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  // Compares two completed instances of the same TX state using a bounded representation of measured elapsed time. It excludes counter saturation and live mode/divisor changes. Stable-mode full TX activation remains a separate cover.
  a_P14: assert property (@(posedge PCLK) disable iff (!PRESETn)
    phase_measure_match && phase_was_data && phase_prev_divisor < phase_divisor |-> phase_ticks > phase_prev_ticks);

  // P28 / P28 / new
  // Source spec 4.1, 4.3, 4.4
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_rx, next_state_rx, BR_CLK_O_RX, SDA_OUT_RX, count_receive_data, SDA, SCL
  // Intent [property] in module_i2c, that while PRESETn remains high and TX mode is selected (DATA_CONFIG_REG[1:0] == 2'b10) with state_rx in IDLE, state_rx remains in IDLE and BR_CLK_O_RX, SDA_OUT_RX, and count_receive_data remain unchanged from the next clock edge rather than entering START or sampling the TX bus lines. Signals: PRESETn, DATA_CONFIG_REG, state_rx, next_state_rx, BR_CLK_O_RX, SDA_OUT_RX, count_receive_data, SDA, SCL. Source: spec 4.1, 4.3, 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none. Mismatch: new.
  a_P28: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active |=> !rx_active && $stable({rx_scl,rx_sda,core_count_receive_data}));

  // P29 / P29 / new
  // Source spec 4.1, 4.4, I2C-bus Specification (UM10204)
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, RX_F_FULL, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX
  // Intent [property] in i2c, that while PRESETn remains high and RX mode is selected (REGISTER_CONFIG[1:0] == 2'b01) with DUT_I2C_INTERNAL_RX_TX.state_rx in IDLE and RX_F_FULL low, when an external I2C master generates a valid START condition (HIGH-to-LOW transition on SDA while SCL is HIGH), DUT_I2C_INTERNAL_RX_TX.state_rx transitions from IDLE to START on the next clock edge rather than staying frozen in IDLE with DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX unchanged. Signals: PRESETn, REGISTER_CONFIG, RX_F_FULL, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX. Source: spec 4.1, 4.4, I2C-bus Specification (UM10204). Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-11. Check: none. Mismatch: new.
  // Uses an observed bus START and an available RX slot. The independent external drive stimulus requires a peer model.
  a_P29: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !rx_active && !rx_f_full && bus_start |=> rx_start);

  // P30 / P30 / no MM tag
  // Source spec 4.1
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_rx, BR_CLK_O_RX, SDA_OUT_RX, count_receive_data, SDA, SCL
  // Intent [property] in module_i2c, that while PRESETn remains high and idle mode is selected (DATA_CONFIG_REG[1:0] == 2'b00) with state_rx in IDLE, state_rx remains in IDLE and BR_CLK_O_RX, SDA_OUT_RX, and count_receive_data remain unchanged on the next clock edge regardless of activity on SDA and SCL. Signals: PRESETn, DATA_CONFIG_REG, state_rx, BR_CLK_O_RX, SDA_OUT_RX, count_receive_data, SDA, SCL. Source: spec 4.1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P30: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active |=> !rx_active && $stable({rx_scl,rx_sda,core_count_receive_data}));

  // P35 / P35 / no MM tag
  // Source spec 3.1, 4.5, 5.2, 6.1, 8
  // Corner case IDs none
  // Signals PRESETn, INT_RX, RX_EMPTY, PSELx, PENABLE, PWRITE, PADDR, PREADY
  // Intent [property] in apb, that while PRESETn remains 1 after initial reset, INT_RX combinationally equals RX_EMPTY in the same cycle regardless of PSELx, PENABLE, PWRITE, PADDR, or PREADY. Signals: PRESETn, INT_RX, RX_EMPTY, PSELx, PENABLE, PWRITE, PADDR, PREADY. Source: spec 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P35: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_RX == apb_RX_EMPTY);

  // P40 / P40 / no MM tag
  // Source spec 3, 4.5, 5.3, 8
  // Corner case IDs none
  // Signals PRESETn, INT_RX, DUT_FIFO_RX.counter, RX_WRITE_ENA, RX_RD_EN
  // Intent [property] in i2c, that while PRESETn remains 1 after initial reset, INT_RX behaves as a level status output rather than an edge pulse: whenever DUT_FIFO_RX.counter is 0, INT_RX stays 1 on every cycle while RX_WRITE_ENA is 0, and whenever DUT_FIFO_RX.counter is non-zero, INT_RX stays 0 on every cycle until RX_RD_EN drains DUT_FIFO_RX.counter to 0. Signals: PRESETn, INT_RX, DUT_FIFO_RX.counter, RX_WRITE_ENA, RX_RD_EN. Source: spec 3, 4.5, 5.3, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P40: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_RX == (rx_counter == 0));

  // P41 / P41 / no MM tag
  // Source spec 3.1, 4.5, 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.counter, INT_RX
  // Intent [property] in i2c, that while PRESETn remains 1 after initial reset, when an accepted APB read from 0x0000_0004 (PSELx is 1, PENABLE is 1, PWRITE is 0, PADDR is 32'h0000_0004, PREADY is 1, RX_RD_EN is 1) occurs with RX_WRITE_ENA equal to 0, if DUT_FIFO_RX.counter is greater than 1 then INT_RX remains 0 from the next clock edge, whereas if DUT_FIFO_RX.counter is 1 then INT_RX asserts to 1 from the next clock edge. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.counter, INT_RX. Source: spec 3.1, 4.5, 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // Separates the last pop from an earlier pop in a nonempty FIFO.
  a_P41: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_counter > 1 && !rx_wr_en |=> !INT_RX);

  // P41 / P41 / no MM tag
  // Source spec 3.1, 4.5, 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.counter, INT_RX
  // Intent [property] in i2c, that while PRESETn remains 1 after initial reset, when an accepted APB read from 0x0000_0004 (PSELx is 1, PENABLE is 1, PWRITE is 0, PADDR is 32'h0000_0004, PREADY is 1, RX_RD_EN is 1) occurs with RX_WRITE_ENA equal to 0, if DUT_FIFO_RX.counter is greater than 1 then INT_RX remains 0 from the next clock edge, whereas if DUT_FIFO_RX.counter is 1 then INT_RX asserts to 1 from the next clock edge. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.counter, INT_RX. Source: spec 3.1, 4.5, 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // Separates the last pop from an earlier pop in a nonempty FIFO.
  a_P41_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_counter == 1 && !rx_wr_en |=> INT_RX);

  // P42 / P42 / no MM tag
  // Source spec 4.5, 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter, INT_RX
  // Intent [property][open] in i2c, that while PRESETn remains 1 after initial reset, when RX_WRITE_ENA and RX_RD_EN are both 1 in the same cycle while DUT_FIFO_RX.counter is 0 (INT_RX is 1), from the next clock edge DUT_FIFO_RX.counter becomes 1 and INT_RX deasserts to 0, and when both are 1 while DUT_FIFO_RX.counter is 1 (INT_RX is 0), from the next clock edge DUT_FIFO_RX.counter stays 1 and INT_RX remains 0. Open: the specification does not define the occupancy counter update or INT_RX behavior when RX_WRITE_ENA and RX_RD_EN assert simultaneously on DUT_FIFO_RX. Signals: PRESETn, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter, INT_RX. Source: spec 4.5, 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P42: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && RX_WRITE_ENA && RX_RD_EN |=> rx_counter == 1 && !INT_RX);

  // P43 / P43 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.3
  // Corner case IDs none
  // Signals PRESETn, DUT_FIFO_RX.counter, INT_RX, RX_WRITE_ENA, REGISTER_CONFIG, PSLVERR, PSELx, PENABLE, PWRITE, PADDR, PREADY
  // Intent [property] in i2c, that while PRESETn remains 1 after initial reset, when DUT_FIFO_RX.counter is 0 (INT_RX is 1) and RX_WRITE_ENA is 0, switching REGISTER_CONFIG[1:0] to idle (2'b00), transmit (2'b10), or error (2'b11, asserting PSLVERR) or accepting APB writes to 0x0000_0000, 0x0000_0008, or 0x0000_000C (PSELx is 1, PENABLE is 1, PWRITE is 1, PREADY is 1) leaves INT_RX equal to 1 in the same cycle and from the next clock edge. Signals: PRESETn, DUT_FIFO_RX.counter, INT_RX, RX_WRITE_ENA, REGISTER_CONFIG, PSLVERR, PSELx, PENABLE, PWRITE, PADDR, PREADY. Source: spec 3.1, 4.1, 4.5, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P43: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && !RX_WRITE_ENA && cfg_write |=> INT_RX);

  // P56 / P56 / no MM tag
  // Source spec 3, 3.1, 4.5, 5.2, 6.1, 8
  // Corner case IDs none
  // Signals PRESETn, INT_TX, TX_EMPTY, PSELx, PENABLE, PWRITE, PADDR, INTERNAL_I2C_REGISTER_CONFIG
  // Intent [property] in apb, that while PRESETn remains 1 after reset deassertion, INT_TX continuously equals TX_EMPTY in the same cycle regardless of PSELx, PENABLE, PWRITE, PADDR, or the mode encoded in INTERNAL_I2C_REGISTER_CONFIG[1:0]. Signals: PRESETn, INT_TX, TX_EMPTY, PSELx, PENABLE, PWRITE, PADDR, INTERNAL_I2C_REGISTER_CONFIG. Source: spec 3, 3.1, 4.5, 5.2, 6.1, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P56: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_TX == apb_TX_EMPTY);

  // P57 / P57 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.3
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX
  // Intent [property] in i2c, that while PRESETn remains 1 after reset deassertion and DUT_FIFO_TX is empty (DUT_FIFO_TX.counter is 0, TX_F_EMPTY is 1, INT_TX is 1), when an APB write to 0x0000_0000 completes (PSELx=1, PENABLE=1, PWRITE=1, PADDR=32'h0000_0000, PREADY=1, TX_WRITE_ENA=1) while TX_RD_EN is 0, DUT_FIFO_TX.counter becomes 1, TX_F_EMPTY becomes 0, and INT_TX deasserts to 0 on the next rising edge of PCLK. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX. Source: spec 3.1, 4.1, 4.5, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P57: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && accepted && tx_addr && !tx_rd_en |=> tx_counter == 1 && !INT_TX);

  // P58 / P58 / no MM tag
  // Source spec 4.3, 4.5, 5.3
  // Corner case IDs none
  // Signals PRESETn, TX_RD_EN, TX_WRITE_ENA, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX
  // Intent [property] in i2c, that while PRESETn remains 1 after reset deassertion and DUT_FIFO_TX holds its last entry (DUT_FIFO_TX.counter is 1, TX_F_EMPTY is 0, INT_TX is 0), when TX_RD_EN is 1 and TX_WRITE_ENA is 0 at a rising edge of PCLK, DUT_FIFO_TX.counter decrements to 0, TX_F_EMPTY asserts to 1, and INT_TX asserts to 1 on the next rising edge of PCLK. Signals: PRESETn, TX_RD_EN, TX_WRITE_ENA, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX. Source: spec 4.3, 4.5, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P58: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && TX_RD_EN && !TX_WRITE_ENA |=> tx_f_empty && INT_TX);

  // P59 / P59 / no MM tag
  // Source spec 4.5, 5.3, FIFO2
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX
  // Intent [property][open] in i2c, that while PRESETn remains 1 after reset deassertion and DUT_FIFO_TX holds exactly 1 entry (DUT_FIFO_TX.counter is 1, TX_F_EMPTY is 0, INT_TX is 0), if an APB write to 0x0000_0000 (TX_WRITE_ENA=1) and a TX FIFO pop (TX_RD_EN=1) occur in the same clock cycle, DUT_FIFO_TX.counter remains 1, TX_F_EMPTY remains 0, and INT_TX remains 0 on the next rising edge of PCLK. Open: FIFO2 is open because the specification section 5.3 only describes occupancy counter updates for write-only and read-only operations and does not explicitly define simultaneous wr_en and rd_en behavior; ENV-8 and ENV-10 are also open for TX progression. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX. Source: spec 4.5, 5.3, FIFO2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8, ENV-9, ENV-10. Check: none.
  // DEPENDS ON open Vplan wording
  a_P59: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && TX_WRITE_ENA && TX_RD_EN |=> tx_counter == 1 && !INT_TX);

  // P60 / P60 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 8
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG
  // Intent [property] in i2c, that while PRESETn remains 1 after reset deassertion and DUT_FIFO_TX is empty (DUT_FIFO_TX.counter is 0, TX_F_EMPTY is 1, INT_TX is 1), accepted APB accesses to 0x0000_0004 (read), 0x0000_0008 (config write to any mode 2'b00, 2'b01, 2'b10, or 2'b11), or 0x0000_000C (timeout write) with no write to 0x0000_0000 leave DUT_FIFO_TX.counter at 0 and INT_TX asserted at 1 on the next rising edge of PCLK, confirming INT_TX is a level status output rather than an edge-qualified pulse. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG. Source: spec 3.1, 4.1, 4.5, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P60: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && accepted && !tx_addr && !tx_rd_en |=> tx_f_empty && INT_TX);

  // P82 / P82 / no MM tag
  // Source spec 3.1, 4.2, 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, RX_F_EMPTY, PRDATA, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.mem
  // Intent [property] in i2c, that while PRESETn remains high and APB transfers use only implemented operations, when DUT_FIFO_RX holds multiple entries and DUT_FIFO_RX.rd_ptr wraps from its maximum index (15) to 0 across consecutive accepted APB reads at 0x0000_0004 while RX_F_EMPTY is low, PRDATA returns DUT_FIFO_RX.mem at index 15 during the Access phase of the read before wrap and returns DUT_FIFO_RX.mem at index 0 from the next clock edge and on the following accepted read, preserving strict FIFO order across pointer wrap. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, RX_RD_EN, RX_F_EMPTY, PRDATA, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.mem. Source: spec 3.1, 4.2, 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6. Check: none.
  a_P82: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_counter > 1 && rx_rd_ptr == 15 |-> rx_ordered ##1 (rx_rd_ptr == 0) ##1 (!accepted || !rx_addr || rx_ordered));

  // P98 / P98 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, PSLVERR, error, REGISTER_CONFIG
  // Intent [property] in i2c, that when PRESETn is high and the controller is in error mode (REGISTER_CONFIG[1:0] == 2'b11 with error and PSLVERR asserted high), an APB write to 0x0000_0008 (PSELx == 1, PENABLE == 1, PWRITE == 1, PADDR == 32'h0000_0008) still asserts PREADY == 1 in the same cycle and updates REGISTER_CONFIG to PWDATA[13:0] on the next rising edge of PCLK so software can recover from error mode. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, PSLVERR, error, REGISTER_CONFIG. Source: spec 3.1, 4.1, 4.5, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P98: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && PSLVERR && access_phase && cfg_addr && PWDATA[1:0] != 3 |-> PREADY ##1 !PSLVERR);

  // P108 / P108 / no MM tag
  // Source spec 3.1, 5.2
  // Corner case IDs none
  // Signals PRESETn, PSLVERR, ERROR, PSELx, PENABLE
  // Intent [property] in apb, that while PRESETn is high, PSLVERR equals ERROR combinationally in the same cycle regardless of PSELx and PENABLE. Signals: PRESETn, PSLVERR, ERROR, PSELx, PENABLE. Source: spec 3.1, 5.2. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P108: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_PSLVERR == apb_ERROR);

  // P109 / P109 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.2
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, PSLVERR
  // Intent [property] in i2c, that while PRESETn remains high, when an APB write to address 0x8 completes (PSELx high, PENABLE high, PWRITE high, PREADY high, PADDR equal to 0x8), PSLVERR is high from the next clock edge if PWDATA[1:0] equals 2'b11 and low from the next clock edge if PWDATA[1:0] is 2'b00, 2'b01, or 2'b10. Signals: PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, PSLVERR. Source: spec 3.1, 4.1, 4.5, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P109: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write |=> PSLVERR == ($past(PWDATA[1:0]) == 3));

  // P158 / P158 / no MM tag
  // Source spec 3.1, 4.1, 5.1, 5.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG
  // Intent [property] in i2c, that REGISTER_CONFIG continuously equals DUT_APB.INTERNAL_I2C_REGISTER_CONFIG and DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG in the same cycle, and when PRESETn is high and an APB read targets 0x0000_0008 (PSELx is high, PENABLE is high, PWRITE is low, PADDR equals 32'h0000_0008), REGISTER_CONFIG remains unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG. Source: spec 3.1, 4.1, 5.1, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P158: assert property (@(posedge PCLK) disable iff (!PRESETn)
    REGISTER_CONFIG == apb_INTERNAL_I2C_REGISTER_CONFIG && REGISTER_CONFIG == core_DATA_CONFIG_REG);

  // P158 / P158 / no MM tag
  // Source spec 3.1, 4.1, 5.1, 5.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG
  // Intent [property] in i2c, that REGISTER_CONFIG continuously equals DUT_APB.INTERNAL_I2C_REGISTER_CONFIG and DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG in the same cycle, and when PRESETn is high and an APB read targets 0x0000_0008 (PSELx is high, PENABLE is high, PWRITE is low, PADDR equals 32'h0000_0008), REGISTER_CONFIG remains unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PREADY, PADDR, PWDATA, REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG. Source: spec 3.1, 4.1, 5.1, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P158_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !PWRITE && PADDR == 8 |=> $stable(REGISTER_CONFIG));

  // P177 / P177 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_F_EMPTY, INT_TX, TX_RD_EN
  // Intent [property] in i2c, that when DUT_I2C_INTERNAL_RX_TX.state_tx is in an active TX transfer phase (START, CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, DATA1_1 through DATA1_8, RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1, NACK, or STOP) with DUT_FIFO_TX.counter non-zero and PRESETn is asserted low (driving RESET_N high) at a rising edge of PCLK, then from the next clock edge REGISTER_CONFIG and TIMEOUT_CONFIG are reset, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, and DUT_FIFO_TX.counter reset to 0, TX_F_EMPTY and INT_TX assert, DUT_I2C_INTERNAL_RX_TX.state_tx returns to IDLE, and TX_RD_EN deasserts. Signals: PCLK, PRESETn, RESET_N, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_F_EMPTY, INT_TX, TX_RD_EN. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P177: assert property (@(posedge PCLK)
    (PRESETn && tx_active) ##1 !PRESETn |=> reset_ok && !TX_RD_EN && core_count_send_data == 0);

  // P180 / P180 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX
  // Intent [property] in i2c, that when PRESETn is low (RESET_N high) at a rising edge of PCLK simultaneously with TX_WRITE_ENA high (an APB write to 0x0000_0000) or TX_RD_EN high, RESET_N takes priority over FIFO writes and reads so DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, and DUT_FIFO_TX.counter are 0 and TX_F_EMPTY and INT_TX are asserted from the next clock edge. Signals: PCLK, PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, TX_F_EMPTY, INT_TX. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P180: assert property (@(posedge PCLK)
    !PRESETn && (TX_WRITE_ENA || TX_RD_EN) |=> fifo_tx_reset_ok);

  // P181 / P181 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, RX_F_EMPTY, INT_RX
  // Intent [property] in i2c, that when PRESETn is low (RESET_N high) at a rising edge of PCLK simultaneously with RX_RD_EN high (an APB read from 0x0000_0004) or RX_WRITE_ENA high, RESET_N takes priority over FIFO reads and writes so DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, and DUT_FIFO_RX.counter are 0 and RX_F_EMPTY and INT_RX are asserted from the next clock edge. Signals: PCLK, PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, RX_F_EMPTY, INT_RX. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P181: assert property (@(posedge PCLK)
    !PRESETn && (RX_WRITE_ENA || RX_RD_EN) |=> fifo_rx_reset_ok);

  // P182 / P182 / no MM tag
  // Source spec 4.6, 5.3, 7, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, PWDATA, TX_WRITE_ENA, TX_F_FULL, w_full, TX_F_EMPTY, INT_TX, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that when DUT_FIFO_TX is full (TX_F_FULL and w_full high) and PRESETn is asserted low (driving RESET_N high) at a rising edge of PCLK, from the next clock edge DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, and DUT_FIFO_TX.counter reset to 0, TX_F_FULL and w_full deassert, and TX_F_EMPTY and INT_TX assert, so that after PRESETn returns high (RESET_N low) a subsequent APB write to 0x0000_0000 is accepted and increments DUT_FIFO_TX.counter from 0 to 1. Signals: PCLK, PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, PWDATA, TX_WRITE_ENA, TX_F_FULL, w_full, TX_F_EMPTY, INT_TX, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 4.6, 5.3, 7, FIFO1. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P182: assert property (@(posedge PCLK)
    !PRESETn && tx_f_full |=> fifo_tx_reset_ok);

  // P183 / P183 / no MM tag
  // Source spec 4.1, 4.5, 4.6, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, REGISTER_CONFIG, error, PSLVERR, TX_F_EMPTY, RX_F_EMPTY
  // Intent [property] in i2c, that when the controller is in error mode (REGISTER_CONFIG[1:0] equal to 2'b11 with error and PSLVERR asserted high) and PRESETn is asserted low (driving RESET_N high) at a rising edge of PCLK, from the next clock edge REGISTER_CONFIG is reset, both FIFOs reset to empty (TX_F_EMPTY and RX_F_EMPTY high), and error and PSLVERR deassert low. Signals: PCLK, PRESETn, RESET_N, REGISTER_CONFIG, error, PSLVERR, TX_F_EMPTY, RX_F_EMPTY. Source: spec 4.1, 4.5, 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P183: assert property (@(posedge PCLK)
    !PRESETn && mode == 3 |=> mode == 0 && !error && !PSLVERR);

  // P184 / P184 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, DUT_FIFO_RX.mem, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, RX_F_EMPTY, RX_DATA_OUT, PRDATA
  // Intent [property][open] in i2c, that when PRESETn is asserted low (driving RESET_N high) at a rising edge of PCLK after entries have been stored in DUT_FIFO_RX.mem, from the next clock edge DUT_FIFO_RX.rd_ptr and DUT_FIFO_RX.counter reset to 0 and RX_F_EMPTY asserts. Open: the specification does not state whether RESET_N clears DUT_FIFO_RX.mem contents or forces RX_DATA_OUT and PRDATA to zero while the RX FIFO is empty after reset. Signals: PCLK, PRESETn, RESET_N, DUT_FIFO_RX.mem, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, RX_F_EMPTY, RX_DATA_OUT, PRDATA. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P184: assert property (@(posedge PCLK)
    !PRESETn && !rx_f_empty |=> fifo_rx_reset_ok);

  // P203 / P203 / new
  // Source spec 4.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.RESPONSE
  // Intent [property] in i2c, that while PRESETn remains 1 and REGISTER_CONFIG[1:0] is 2'b01 (receive mode), when DUT_I2C_INTERNAL_RX_TX.state_rx is in RESPONSE_DATA1_1 and DUT_I2C_INTERNAL_RX_TX.count_receive_data has not yet reached DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG[13:2], on the next rising edge of PCLK DUT_I2C_INTERNAL_RX_TX.state_rx remains in RESPONSE_DATA1_1 (rather than jumping back to RESPONSE_DATA0_1) until the timing count completes and branches according to DUT_I2C_INTERNAL_RX_TX.RESPONSE. Signals: PCLK, PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.RESPONSE. Source: spec 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-11. Check: none. Mismatch: new.
  a_P203: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_state_rx == ACK_D1 && core_count_receive_data != divisor |=> core_state_rx == ACK_D1);

  // P221 / P221 / no MM tag
  // Source spec 4.1, 4.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, RX_WRITE_ENA, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property] in i2c, that when PRESETn remains HIGH and REGISTER_CONFIG[1:0] is not 2'b01 (idle mode 2'b00, transmit mode 2'b10, or error mode 2'b11) while DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE, RX_WRITE_ENA remains LOW on the same cycle and RX_DATA_IN remains unchanged on the next rising edge of PCLK so no spurious receive data is assembled or pushed into DUT_FIFO_RX. Signals: PCLK, PRESETn, REGISTER_CONFIG, RX_WRITE_ENA, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P221: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> $stable(RX_DATA_IN));

  // P231 / P231 / no MM tag
  // Source spec 3.1, 4.2, 5.3, APB1, FIFO1
  // Corner case IDs none
  // Signals PRESETn, DUT_FIFO_RX.counter, PADDR, PSELx, PENABLE, PWRITE, PREADY, RX_RD_EN, DUT_FIFO_RX.rd_ptr, RX_DATA_OUT, PRDATA
  // Intent [property] in i2c, that while PRESETn remains high, when DUT_FIFO_RX holds at least two unread entries (DUT_FIFO_RX.counter at least 2) and two back-to-back APB read transfers to PADDR equal to 0x0000_0004 complete (PSELx high, PENABLE high, PWRITE low, PREADY high), the first Access cycle presents the oldest queued entry on RX_DATA_OUT and PRDATA, DUT_FIFO_RX.rd_ptr advances on the next clock edge, and the second Access cycle presents the next queued entry on RX_DATA_OUT and PRDATA without loss or duplication. Signals: PRESETn, DUT_FIFO_RX.counter, PADDR, PSELx, PENABLE, PWRITE, PREADY, RX_RD_EN, DUT_FIFO_RX.rd_ptr, RX_DATA_OUT, PRDATA. Source: spec 3.1, 4.2, 5.3, APB1, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P231: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (accepted && rx_addr && rx_counter >= 2) ##1 setup_phase ##1 (accepted && rx_addr) |-> rx_ordered && PRDATA == rx_data_out && rx_rd_ptr == ($past(rx_rd_ptr,2) + 4'd1));

  // P232 / P232 / no MM tag
  // Source spec 5.3, 6.2, FIFO1
  // Corner case IDs none
  // Signals PRESETn, RX_F_EMPTY, DUT_FIFO_RX.f_empty, PADDR, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, RX_DATA_OUT
  // Intent [property] in i2c, that while PRESETn remains high, when RX_F_EMPTY (DUT_FIFO_RX.f_empty) is high and an APB read to PADDR equal to 0x0000_0004 asserts RX_RD_EN while RX_WRITE_ENA is low, DUT_FIFO_RX.rd_ptr and DUT_FIFO_RX.counter remain unchanged and RX_DATA_OUT stays unchanged on the next clock edge. Signals: PRESETn, RX_F_EMPTY, DUT_FIFO_RX.f_empty, PADDR, RX_RD_EN, RX_WRITE_ENA, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, RX_DATA_OUT. Source: spec 5.3, 6.2, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P232: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && RX_RD_EN && !RX_WRITE_ENA |=> $stable({rx_rd_ptr,rx_counter,rx_data_out}));

  // P233 / P233 / no MM tag
  // Source spec 5.3, 6.2, FIFO1
  // Corner case IDs none
  // Signals PRESETn, RX_F_FULL, DUT_FIFO_RX.f_full, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.counter, RX_DATA_OUT
  // Intent [property] in i2c, that while PRESETn remains high, when RX_F_FULL (DUT_FIFO_RX.f_full) is high and RX_WRITE_ENA is high while RX_RD_EN is low, the write is ignored so DUT_FIFO_RX.wr_ptr and DUT_FIFO_RX.counter remain unchanged and the oldest unread entry presented on RX_DATA_OUT remains unchanged on the next clock edge. Signals: PRESETn, RX_F_FULL, DUT_FIFO_RX.f_full, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.counter, RX_DATA_OUT. Source: spec 5.3, 6.2, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P233: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && RX_WRITE_ENA && !RX_RD_EN |=> $stable({rx_wr_ptr,rx_counter,rx_mem}));

  // P234 / P234 / no MM tag
  // Source spec 5.3, FIFO2
  // Corner case IDs none
  // Signals PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter, RX_DATA_IN, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr
  // Intent [property][open] in i2c, that while PRESETn remains high, when RX_WRITE_ENA and RX_RD_EN are both high in the same cycle on DUT_FIFO_RX, if RX_F_EMPTY is high then DUT_FIFO_RX.counter increments by one and RX_DATA_OUT equals the written RX_DATA_IN on the next clock edge, if RX_F_FULL is high then DUT_FIFO_RX.counter decrements by one and RX_DATA_OUT advances to the next entry on the next clock edge, and if neither RX_F_EMPTY nor RX_F_FULL is high then DUT_FIFO_RX.counter is unchanged and RX_DATA_OUT advances to the next queued entry on the next clock edge. Open: the specification does not define occupancy counter update behavior when wr_en and rd_en are asserted simultaneously at empty or full boundaries. Signals: PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter, RX_DATA_IN, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr. Source: spec 5.3, FIFO2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P234: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty |=> rx_counter == 1);

  // P234 / P234 / no MM tag
  // Source spec 5.3, FIFO2
  // Corner case IDs none
  // Signals PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter, RX_DATA_IN, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr
  // Intent [property][open] in i2c, that while PRESETn remains high, when RX_WRITE_ENA and RX_RD_EN are both high in the same cycle on DUT_FIFO_RX, if RX_F_EMPTY is high then DUT_FIFO_RX.counter increments by one and RX_DATA_OUT equals the written RX_DATA_IN on the next clock edge, if RX_F_FULL is high then DUT_FIFO_RX.counter decrements by one and RX_DATA_OUT advances to the next entry on the next clock edge, and if neither RX_F_EMPTY nor RX_F_FULL is high then DUT_FIFO_RX.counter is unchanged and RX_DATA_OUT advances to the next queued entry on the next clock edge. Open: the specification does not define occupancy counter update behavior when wr_en and rd_en are asserted simultaneously at empty or full boundaries. Signals: PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter, RX_DATA_IN, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr. Source: spec 5.3, FIFO2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P234_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full |=> rx_counter == 14);

  // P234 / P234 / no MM tag
  // Source spec 5.3, FIFO2
  // Corner case IDs none
  // Signals PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter, RX_DATA_IN, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr
  // Intent [property][open] in i2c, that while PRESETn remains high, when RX_WRITE_ENA and RX_RD_EN are both high in the same cycle on DUT_FIFO_RX, if RX_F_EMPTY is high then DUT_FIFO_RX.counter increments by one and RX_DATA_OUT equals the written RX_DATA_IN on the next clock edge, if RX_F_FULL is high then DUT_FIFO_RX.counter decrements by one and RX_DATA_OUT advances to the next entry on the next clock edge, and if neither RX_F_EMPTY nor RX_F_FULL is high then DUT_FIFO_RX.counter is unchanged and RX_DATA_OUT advances to the next queued entry on the next clock edge. Open: the specification does not define occupancy counter update behavior when wr_en and rd_en are asserted simultaneously at empty or full boundaries. Signals: PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter, RX_DATA_IN, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr. Source: spec 5.3, FIFO2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P234_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && !rx_f_full && !rx_f_empty |=> $stable(rx_counter));

  // P235 / P235 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals DUT_FIFO_RX.counter, PRESETn, RESET_N, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr, RX_F_EMPTY, RX_WRITE_ENA, RX_F_FULL, RX_DATA_IN, RX_DATA_OUT
  // Intent [property] in i2c, that when DUT_FIFO_RX holds unread entries (DUT_FIFO_RX.counter greater than zero) and PRESETn is asserted low (driving RESET_N high), on the next clock edge DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr, and DUT_FIFO_RX.counter reset to zero and RX_F_EMPTY asserts high, and after PRESETn returns high the first accepted write (RX_WRITE_ENA high while RX_F_FULL is low) presents the newly written RX_DATA_IN word on RX_DATA_OUT on the next clock edge rather than pre-reset queued data. Signals: DUT_FIFO_RX.counter, PRESETn, RESET_N, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr, RX_F_EMPTY, RX_WRITE_ENA, RX_F_FULL, RX_DATA_IN, RX_DATA_OUT. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P235: assert property (@(posedge PCLK)
    !PRESETn && rx_counter > 0 |=> fifo_rx_reset_ok);

  // P236 / P236 / no MM tag
  // Source spec 4.1, 4.2, 4.4, 8, I2C4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, SDA, SCL, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_F_EMPTY, RX_DATA_OUT, PRDATA, PADDR
  // Intent [property][open] in i2c, that while PRESETn remains high and receive mode is selected (REGISTER_CONFIG[1:0] equal to 2'b01), after a complete 4-byte I2C serial frame is received on SDA and SCL and assembled into RX_DATA_IN (DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in), the assembled 32-bit word is pushed into DUT_FIFO_RX via RX_WRITE_ENA (DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en) so that RX_F_EMPTY deasserts low and RX_DATA_OUT (and PRDATA during an APB read at 0x0000_0004) eventually presents that received 32-bit word. Open: the specification notes that whether fifo_rx_wr_en is asserted in normal receive sequencing and the per-byte bit ordering need confirmation. Signals: PRESETn, REGISTER_CONFIG, SDA, SCL, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, RX_F_EMPTY, RX_DATA_OUT, PRDATA, PADDR. Source: spec 4.1, 4.2, 4.4, 8, I2C4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-11, ENV-12, ENV-16. Check: none.
  // DEPENDS ON open Vplan wording
  a_P236: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && $rose(core_state_rx == STOP) && !rx_f_full |-> strong(rx_push_valid[->1] ##[1:$] (accepted && rx_addr && rx_ordered && PRDATA == rx_data_out)));

  // P249 / P249 / no MM tag
  // Source spec 5.3, 6.2
  // Corner case IDs none
  // Signals PRESETn, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter
  // Intent [property] in i2c, that when PRESETn is high, RX_F_EMPTY and RX_F_FULL are never both high in the same cycle. Signals: PRESETn, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.counter. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P249: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(rx_f_empty && rx_f_full));

  // P250 / P250 / no MM tag
  // Source spec 4.5, 5.2, 5.3, 6.2, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, RX_F_EMPTY, INT_RX, RX_WRITE_ENA, RX_RD_EN, RX_DATA_IN, RX_DATA_OUT, PRDATA, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr
  // Intent [property] in i2c, that when PRESETn is high, RX_F_EMPTY is high (DUT_FIFO_RX.counter is 0), and a write-only push occurs on DUT_FIFO_RX (RX_WRITE_ENA is high and RX_RD_EN is low) at a rising edge of PCLK, on the next clock edge DUT_FIFO_RX.counter becomes 1, DUT_FIFO_RX.wr_ptr increments by 1 modulo 16, RX_F_EMPTY and INT_RX deassert low, and RX_DATA_OUT and PRDATA reflect the written RX_DATA_IN. Signals: PCLK, PRESETn, RX_F_EMPTY, INT_RX, RX_WRITE_ENA, RX_RD_EN, RX_DATA_IN, RX_DATA_OUT, PRDATA, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr. Source: spec 4.5, 5.2, 5.3, 6.2, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P250: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && RX_WRITE_ENA && !RX_RD_EN |=> !rx_f_empty && !INT_RX);

  // P251 / P251 / no MM tag
  // Source spec 3.1, 4.5, 5.3, 6.2, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, PADDR, RX_RD_EN, RX_WRITE_ENA, RX_F_EMPTY, INT_RX, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent [property] in i2c, that when PRESETn is high, DUT_FIFO_RX.rd_ptr is 15 and DUT_FIFO_RX.counter is 1 (RX_F_EMPTY is low), and a read-only APB transfer at PADDR 0x4 asserts RX_RD_EN while RX_WRITE_ENA is low at a rising edge of PCLK, on the next clock edge DUT_FIFO_RX.rd_ptr wraps to 0, DUT_FIFO_RX.counter decrements to 0, and RX_F_EMPTY and INT_RX assert high. Signals: PCLK, PRESETn, PADDR, RX_RD_EN, RX_WRITE_ENA, RX_F_EMPTY, INT_RX, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter. Source: spec 3.1, 4.5, 5.3, 6.2, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P251: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_rd_ptr == 15 && rx_counter == 1 && RX_RD_EN && !RX_WRITE_ENA |=> rx_rd_ptr == 0 && rx_f_empty && INT_RX);

  // P252 / P252 / no MM tag
  // Source spec 4.2, 4.4, 5.3, 8
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, RX_F_EMPTY, INT_RX, RX_RD_EN, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_FIFO_RX.counter, SDA, SCL
  // Intent [property][open] in i2c, that when PRESETn is high, REGISTER_CONFIG[1:0] is 2'b01 (receive mode), RX_F_EMPTY is high (DUT_FIFO_RX.counter is 0), no APB read occurs (RX_RD_EN remains low), and an external I2C master completes a valid 4-byte receive frame from START to STOP on SDA and SCL, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en (RX_WRITE_ENA) eventually asserts to push DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in into DUT_FIFO_RX and deasserts RX_F_EMPTY and INT_RX on the following clock edge. Open: the specification in section 8 marks as needing confirmation whether fifo_rx_wr_en is asserted during normal receive sequencing. Signals: PCLK, PRESETn, REGISTER_CONFIG, RX_F_EMPTY, INT_RX, RX_RD_EN, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_FIFO_RX.counter, SDA, SCL. Source: spec 4.2, 4.4, 5.3, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-11, ENV-12, ENV-16. Check: none.
  // DEPENDS ON open Vplan wording
  a_P252: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_f_empty && $rose(core_state_rx == STOP) && !RX_RD_EN |-> strong(rx_push_valid[->1] ##1 (!rx_f_empty && !INT_RX)));

  // P267 / P267 / no MM tag
  // Source spec 5.3, 6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, RX_RD_EN, RX_WRITE_ENA, RX_F_FULL, DUT_FIFO_RX.counter, DUT_FIFO_RX.rd_ptr
  // Intent [property] in i2c, that when PRESETn remains 1 and DUT_FIFO_RX is full (DUT_FIFO_RX.counter is 15 and RX_F_FULL is 1) and a read-only APB access at 0x0000_0004 occurs (RX_RD_EN is 1 and RX_WRITE_ENA is 0), on the next rising edge of PCLK, DUT_FIFO_RX.counter decrements to 14, DUT_FIFO_RX.rd_ptr increments by 1 modulo 16, and RX_F_FULL deasserts to 0. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, RX_RD_EN, RX_WRITE_ENA, RX_F_FULL, DUT_FIFO_RX.counter, DUT_FIFO_RX.rd_ptr. Source: spec 5.3, 6.2, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P267: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && RX_RD_EN && !RX_WRITE_ENA |=> !rx_f_full && rx_counter == 14);

  // P268 / P268 / no MM tag
  // Source spec 5.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, RX_F_FULL, RX_F_EMPTY, DUT_FIFO_RX.counter
  // Intent [property] in i2c, that whenever PRESETn remains 1, RX_F_FULL and RX_F_EMPTY are never both 1 in the same cycle. Signals: PCLK, PRESETn, RX_F_FULL, RX_F_EMPTY, DUT_FIFO_RX.counter. Source: spec 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P268: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(rx_f_full && rx_f_empty));

  // P281 / P281 / no MM tag
  // Source spec 3.1, 4.2, 5.3, 6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, RX_WRITE_ENA, RX_F_FULL, RX_DATA_IN, PADDR, PSELx, PENABLE, PWRITE, RX_RD_EN, RX_F_EMPTY, PRDATA, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr, PCLK
  // Intent [property] in i2c, that while PRESETn is high, entries written into DUT_FIFO_RX via RX_WRITE_ENA when RX_F_FULL is low are subsequently returned on PRDATA in strict FIFO order without loss or duplication when popped by APB reads at 0x0000_0004 asserting RX_RD_EN while RX_F_EMPTY is low, including across DUT_FIFO_RX.rd_ptr wraparound from 15 to 0. Signals: PRESETn, RX_WRITE_ENA, RX_F_FULL, RX_DATA_IN, PADDR, PSELx, PENABLE, PWRITE, RX_RD_EN, RX_F_EMPTY, PRDATA, RX_DATA_OUT, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr, PCLK. Source: spec 3.1, 4.2, 5.3, 6.2, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P281: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_pop_valid |-> rx_ordered && PRDATA == rx_data_out);

  // P303 / P303 / no MM tag
  // Source spec 4.1, 4.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property] in i2c, that when PRESETn remains high, REGISTER_CONFIG[1:0] is 2'b10 (transmit mode), and DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE, RX_WRITE_ENA remains low on every rising edge of PCLK throughout transmit operations. Signals: PCLK, PRESETn, REGISTER_CONFIG, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P303: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active |=> !RX_WRITE_ENA);

  // P304 / P304 / no MM tag
  // Source spec 4.2, 4.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE
  // Intent [property] in i2c, that when PRESETn remains high in receive mode (REGISTER_CONFIG[1:0] is 2'b01) and DUT_I2C_INTERNAL_RX_TX.state_rx branches to NACK upon sampling DUT_I2C_INTERNAL_RX_TX.RESPONSE high during a response phase before completing all four bytes, RX_WRITE_ENA remains low until a complete valid 4-byte frame is received. Signals: PCLK, PRESETn, REGISTER_CONFIG, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE. Source: spec 4.2, 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-11. Check: none.
  a_P304: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_response_complete && core_RESPONSE |=> !RX_WRITE_ENA);

  // P328 / P328 / no MM tag
  // Source spec 4.6, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, SCL
  // Intent [property] in i2c, that when PRESETn asserts low while DUT_I2C_INTERNAL_RX_TX.state_tx is actively clocking SCL in a TX transfer (not in IDLE), on the next rising edge of PCLK while PRESETn is low DUT_I2C_INTERNAL_RX_TX.state_tx resets to IDLE and DUT_I2C_INTERNAL_RX_TX.BR_CLK_O returns high, and after PRESETn deasserts high and software re-programs REGISTER_CONFIG and TIMEOUT_CONFIG a subsequent TX transfer cleanly drives SCL. Signals: PCLK, PRESETn, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, SCL. Source: spec 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-15. Check: none.
  // Checks the reset effect. Restart is covered by COV-31.
  a_P328: assert property (@(posedge PCLK)
    (PRESETn && tx_active) ##1 !PRESETn |=> !tx_active && tx_scl);

  // P348 / P348 / no MM tag
  // Source spec 4.1, 5.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property] in i2c, that while PRESETn remains high, when both DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx are in IDLE and idle mode is selected (REGISTER_CONFIG[1:0] equals 2'b00), neither state machine starts a transfer and SCL_ENABLE remains unchanged on the next clock edge. Signals: PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P348: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active |=> !tx_active && !rx_active && $stable(SCL_ENABLE));

  // P349 / P349 / no MM tag
  // Source spec 4.6, 5.4, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property] in i2c, that when DUT_I2C_INTERNAL_RX_TX.state_tx or DUT_I2C_INTERNAL_RX_TX.state_rx is in a response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) and PRESETn is asserted low on a rising edge of PCLK, from the next clock edge both DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx return to IDLE and SCL_ENABLE returns to its post-reset idle value. Signals: PCLK, PRESETn, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.6, 5.4, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P349: assert property (@(posedge PCLK)
    !PRESETn && (tx_ack || rx_ack) |=> !tx_active && !rx_active && !SCL_ENABLE);

  // P350 / P350 / no MM tag
  // Source spec 4.1, 4.5, 5.4, 8
  // Corner case IDs none
  // Signals PRESETn, PADDR, PSELx, PENABLE, PWRITE, PWDATA, REGISTER_CONFIG, PSLVERR, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ERROR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property][open] in i2c, that while PRESETn remains high, if software writes error mode (REGISTER_CONFIG[1:0] becomes 2'b11) via APB address 0x0000_0008 while DUT_I2C_INTERNAL_RX_TX.state_tx or DUT_I2C_INTERNAL_RX_TX.state_rx is in a response phase, PSLVERR and DUT_I2C_INTERNAL_RX_TX.ERROR assert in the same cycle as REGISTER_CONFIG[1:0] equals 2'b11 and SCL_ENABLE indicates a non-driving phase. Open: the specification does not state whether switching REGISTER_CONFIG[1:0] to error mode 2'b11 mid-transfer aborts an in-progress TX or RX FSM phase or immediately deasserts SCL_ENABLE. Signals: PRESETn, PADDR, PSELx, PENABLE, PWRITE, PWDATA, REGISTER_CONFIG, PSLVERR, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.ERROR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 4.5, 5.4, 8. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P350: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_ack || rx_ack) && PWDATA[1:0] == 3 |=> core_ERROR && PSLVERR && !SCL_ENABLE);

  // P351 / P351 / no MM tag
  // Source spec 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.RESPONSE
  // Intent [property][open] in i2c, that while PRESETn remains high in TX mode (REGISTER_CONFIG[1:0] equals 2'b10) with DUT_I2C_INTERNAL_RX_TX.state_rx in IDLE, when DUT_I2C_INTERNAL_RX_TX.state_tx is in a response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1), DUT_I2C_INTERNAL_RX_TX.count_send_data reaches REGISTER_CONFIG[13:2], and DUT_I2C_INTERNAL_RX_TX.RESPONSE is sampled high (NACK), on the next clock edge DUT_I2C_INTERNAL_RX_TX.state_tx enters NACK and SCL_ENABLE maintains valid TX drive-control signaling for the retry path. Open: the specification does not specify whether SCL_ENABLE should change value or stay asserted when transitioning from a TX response phase into NACK retry. Signals: PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.RESPONSE. Source: spec 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-9. Check: none.
  // DEPENDS ON open Vplan wording
  a_P351: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active && tx_response_complete && core_RESPONSE |=> core_state_tx == NACK && SCL_ENABLE);

  // P352 / P352 / no MM tag
  // Source spec 4.1, 4.3, 5.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data
  // Intent [property][open] in i2c, that while PRESETn remains high in TX mode (REGISTER_CONFIG[1:0] equals 2'b10) with DUT_I2C_INTERNAL_RX_TX.state_rx in IDLE, when DUT_I2C_INTERNAL_RX_TX.state_tx enters a response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1), the number of PCLK cycles spent in that phase while SCL_ENABLE holds its response-phase value and DUT_I2C_INTERNAL_RX_TX.count_send_data advances to REGISTER_CONFIG[13:2] is larger when REGISTER_CONFIG[13:2] is programmed to a larger value than when programmed to a smaller value. Open: the specification does not specify whether SCL_ENABLE takes a distinct value during response phases compared to adjacent TX phases. Signals: PCLK, PRESETn, REGISTER_CONFIG, SCL_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_send_data. Source: spec 4.1, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-9. Check: none.
  // DEPENDS ON open Vplan wording
  // Compares two completed instances of the same TX state using a bounded representation of measured elapsed time. It excludes counter saturation and live mode/divisor changes. Stable-mode full TX activation remains a separate cover.
  a_P352: assert property (@(posedge PCLK) disable iff (!PRESETn)
    phase_measure_match && phase_was_response && phase_prev_divisor < phase_divisor |-> phase_ticks > phase_prev_ticks);

  // P382 / P382 / no MM tag
  // Source spec 4.1
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL
  // Intent [property] in i2c, that while PRESETn remains high and idle mode is selected (REGISTER_CONFIG[1:0] == 2'b00) while DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx are in IDLE, neither state machine initiates a START condition on SDA and SCL on the next clock edge even when TX_F_EMPTY is low. Signals: PRESETn, REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL. Source: spec 4.1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P382: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !rx_active |=> !bus_start && !tx_active && !rx_active);

  // P406 / P406 / no MM tag
  // Source spec 3, 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, SDA_ENABLE, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data
  // Intent [property] in i2c, that while PRESETn remains HIGH in TX mode (REGISTER_CONFIG[1:0] == 2'b10) with a non-zero TIMEOUT_CONFIG, when DUT_I2C_INTERNAL_RX_TX.state_tx is in an acknowledge-sampling phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) and samples a NACK (DUT_I2C_INTERNAL_RX_TX.RESPONSE == 1) so DUT_I2C_INTERNAL_RX_TX.state_tx transitions to NACK on the next clock edge after DUT_I2C_INTERNAL_RX_TX.count_send_data reaches REGISTER_CONFIG[13:2], SDA_ENABLE transitions out of its acknowledge-release state on that same cycle and returns to its acknowledge-release state when the retried byte reaches its subsequent response phase. Signals: PRESETn, SDA_ENABLE, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data. Source: spec 3, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  a_P406: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && TIMEOUT_CONFIG != 0 |-> !SDA_ENABLE);

  // P407 / P407 / no MM tag
  // Source spec 4.1, 4.5, 5.4
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, SDA_ENABLE, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property][open] in i2c, that while PRESETn remains HIGH, when REGISTER_CONFIG[1:0] is programmed to IDLE mode (2'b00) or ERROR mode (2'b11) via an APB write to 0x0000_0008, SDA_ENABLE does not remain in an active TX or RX drive-control phase even if DUT_I2C_INTERNAL_RX_TX.state_tx or DUT_I2C_INTERNAL_RX_TX.state_rx was previously in a RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1 phase, updating from the next clock edge after the configuration write completes. Open: the specification states that ENABLE_SDA generation is mode-dependent (§5.4) but does not specify whether a mid-transfer mode change immediately aborts an in-progress TX or RX FSM phase or defines the exact idle/error logic level of SDA_ENABLE. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, SDA_ENABLE, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 4.5, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P407: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] inside {2'd0,2'd3} |=> !SDA_ENABLE);

  // P408 / P408 / no MM tag
  // Source spec 4.6, 5.4, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property] in i2c, that when DUT_I2C_INTERNAL_RX_TX.state_tx is in an acknowledge-sampling phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) or DUT_I2C_INTERNAL_RX_TX.state_rx is in an RX response phase and PRESETn is asserted LOW (0), on the next rising edge of PCLK both DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx return to IDLE and SDA_ENABLE returns to its post-reset idle value. Signals: PCLK, PRESETn, SDA_ENABLE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.6, 5.4, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  // Checks connectivity. Qualifier polarity remains open.
  a_P408: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack || rx_ack) |-> SDA_ENABLE == core_ENABLE_SDA);

  // P411 / P411 / no MM tag
  // Source spec 4.1, 4.5, 5.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, SDA_ENABLE, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property] in i2c, that while PRESETn remains HIGH and the core remains in IDLE mode (REGISTER_CONFIG[1:0] == 2'b00) or ERROR mode (REGISTER_CONFIG[1:0] == 2'b11) with both DUT_I2C_INTERNAL_RX_TX.state_tx and DUT_I2C_INTERNAL_RX_TX.state_rx in IDLE, SDA_ENABLE remains constant without toggling on every subsequent rising edge of PCLK while the mode is unchanged. Signals: PCLK, PRESETn, SDA_ENABLE, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 4.5, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P411: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode inside {2'd0,2'd3} && !tx_active && !rx_active |=> mode != $past(mode) || $stable(SDA_ENABLE));

  // P424 / P424 / new
  // Source spec 4.1, 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, SDA, SDA_OUT, SDA_OUT_RX
  // Intent [property] in module_i2c, that when PRESETn remains high, transmit mode is selected (DATA_CONFIG_REG[1:0] = 2'b10), and state_tx is in a driven TX phase (START, CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, DATA1_1 through DATA1_8, NACK, or STOP), SDA reflects SDA_OUT rather than SDA_OUT_RX in the same cycle, and when idle mode is selected (DATA_CONFIG_REG[1:0] = 2'b00) while state_tx is in IDLE, SDA_OUT remains bus-idle high on the next clock edge. Signals: PRESETn, DATA_CONFIG_REG, state_tx, SDA, SDA_OUT, SDA_OUT_RX. Source: spec 4.1, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none. Mismatch: new.
  a_P424: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && (tx_bits || tx_start || tx_stop) |-> SDA == tx_sda);

  // P425 / P425 / no MM tag
  // Source spec 4.3, 8, I2C4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, TX_DATA_OUT, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O
  // Intent [property][open] in i2c, that when PRESETn remains high and a 32-bit TX FIFO word on TX_DATA_OUT is serialized in transmit mode (REGISTER_CONFIG[1:0] = 2'b10), DUT_I2C_INTERNAL_RX_TX.SDA_OUT drives all 32 bits of TX_DATA_OUT across CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, and DATA1_1 through DATA1_8 as DUT_I2C_INTERNAL_RX_TX.BR_CLK_O clocks each bit. Open: must each 8-bit byte on DUT_I2C_INTERNAL_RX_TX.SDA_OUT be transmitted MSB-first (bit 7 first, bit 0 last, per I2C4) or LSB-first? Signals: PRESETn, REGISTER_CONFIG, TX_DATA_OUT, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O. Source: spec 4.3, 8, I2C4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8, ENV-9, ENV-10. Check: none.
  // DEPENDS ON open Vplan wording
  a_P425: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && tx_scl |-> tx_sda == TX_DATA_OUT[tx_msb_index]);

  // P440 / P440 / new
  // Source spec 4.1, 4.3, 4.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, RX_F_FULL, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.count_receive_data
  // Intent [property] in i2c, that while PRESETn remains high, when REGISTER_CONFIG[1:0] is in transmit mode (2'b10) and DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE while RX_F_FULL is low, on the next clock edge DUT_I2C_INTERNAL_RX_TX.state_rx remains in IDLE, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX and DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX do not sample SDA or SCL, and DUT_I2C_INTERNAL_RX_TX.count_receive_data does not increment. Signals: PRESETn, REGISTER_CONFIG, RX_F_FULL, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.next_state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.count_receive_data. Source: spec 4.1, 4.3, 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-9, ENV-10. Check: none. Mismatch: new.
  a_P440: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !rx_active && !rx_f_full |=> !rx_active && $stable({rx_sda,rx_scl,core_count_receive_data}));

  // P441 / P441 / new
  // Source spec 4.1, 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, DATA_CONFIG_REG, state_tx, SDA, SDA_OUT, SDA_OUT_RX
  // Intent [property] in module_i2c, that while PRESETn remains high and DATA_CONFIG_REG[1:0] is in transmit mode (2'b10), whenever state_tx is in START, any CONTROLIN, ADDRESS, DATA0, or DATA1 bit phase, or STOP (outside the RESPONSE states), SDA is driven from SDA_OUT rather than SDA_OUT_RX in the same cycle. Signals: PRESETn, DATA_CONFIG_REG, state_tx, SDA, SDA_OUT, SDA_OUT_RX. Source: spec 4.1, 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-9, ENV-10. Check: none. Mismatch: new.
  a_P441: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && (tx_start || tx_bits || tx_stop) |-> SDA == tx_sda);

  // P443 / P443 / no MM tag
  // Source spec 4.1, 4.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.count_receive_data
  // Intent [property] in i2c, that while PRESETn remains high, when REGISTER_CONFIG[1:0] is in idle mode (2'b00) and DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE, on the next clock edge DUT_I2C_INTERNAL_RX_TX.state_rx remains in IDLE, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX and DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX hold their values unchanged, and DUT_I2C_INTERNAL_RX_TX.count_receive_data does not increment. Signals: PRESETn, REGISTER_CONFIG, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX, DUT_I2C_INTERNAL_RX_TX.count_receive_data. Source: spec 4.1, 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P443: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active |=> !rx_active && $stable({rx_sda,rx_scl,core_count_receive_data}));

  // P444 / P444 / no MM tag
  // Source spec 4.6, 7
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX
  // Intent [property] in i2c, that when PRESETn is asserted low in the middle of an active transfer while DUT_I2C_INTERNAL_RX_TX.state_rx is not in IDLE or DUT_I2C_INTERNAL_RX_TX.count_receive_data is non-zero and then deasserts high, on the first clock edge after PRESETn returns high DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE, DUT_I2C_INTERNAL_RX_TX.count_receive_data is cleared, and DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX does not trigger an immediate transition out of IDLE without a new START condition. Signals: PRESETn, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT_RX, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O_RX. Source: spec 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P444: assert property (@(posedge PCLK)
    (PRESETn && (rx_active || core_count_receive_data != 0)) ##1 !PRESETn ##1 PRESETn |-> !rx_active && core_count_receive_data == 0 ##1 ($past(bus_start) || !rx_active));

  // P463 / P463 / no MM tag
  // Source spec 5.1, 6.1, 6.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, TIMEOUT_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX
  // Intent [property] in i2c, that while PRESETn is high, TIMEOUT_CONFIG equals DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT and drives DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX with the same 14-bit value in the same cycle. Signals: PCLK, PRESETn, TIMEOUT_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX. Source: spec 5.1, 6.1, 6.3. Env: ENV-1, ENV-2, ENV-3. Check: none.
  a_P463: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TIMEOUT_CONFIG == apb_INTERNAL_I2C_REGISTER_TIMEOUT && TIMEOUT_CONFIG == core_TIMEOUT_TX);

  // P464 / P464 / no MM tag
  // Source spec 3.1, 4.1
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, TIMEOUT_CONFIG, TX_WRITE_ENA, RX_RD_EN
  // Intent [property] in i2c, that while PRESETn is high, when an APB read transfer targets address 0x0000_000C (PSELx high, PENABLE high, PWRITE low, and PADDR equal to 0x0000_000C), TX_WRITE_ENA and RX_RD_EN remain low in the same cycle and TIMEOUT_CONFIG holds its value unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, TIMEOUT_CONFIG, TX_WRITE_ENA, RX_RD_EN. Source: spec 3.1, 4.1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P464: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !PWRITE && PADDR == 12 |-> !TX_WRITE_ENA && !RX_RD_EN ##1 $stable(TIMEOUT_CONFIG));

  // P480 / P480 / no MM tag
  // Source spec 3.1, 5.2, AMBA APB
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that when PRESETn is high and an APB write to 0x0000_0000 is in its Setup phase (PSELx is 1, PENABLE is 0, PWRITE is 1, PADDR is 0x0000_0000) while TX_RD_EN is 0, TX_WRITE_ENA is 0 in the same cycle and TX_DATA_IN is not yet captured into DUT_FIFO_TX (DUT_FIFO_TX.wr_ptr and DUT_FIFO_TX.counter do not increment on that rising edge of PCLK), and TX_DATA_IN is only captured on the following Access phase rising edge of PCLK when PENABLE and PREADY are 1 and DUT_FIFO_TX.f_full is 0. Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, PREADY, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter. Source: spec 3.1, 5.2, AMBA APB. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P480: assert property (@(posedge PCLK) disable iff (!PRESETn)
    setup_phase && tx_addr && !TX_RD_EN |-> !TX_WRITE_ENA ##1 $stable({tx_wr_ptr,tx_counter}));

  // P481 / P481 / no MM tag
  // Source spec 3.1, 4.1, 5.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that when PRESETn is high and an APB transfer targets any operation other than a write to 0x0000_0000 (PADDR is 0x0000_0004, 0x0000_0008, or 0x0000_000C, or PWRITE is 0) while TX_RD_EN is 0, TX_WRITE_ENA remains 0 in the same cycle and TX_DATA_IN is not written into DUT_FIFO_TX (DUT_FIFO_TX.wr_ptr and DUT_FIFO_TX.counter remain unchanged on the next rising edge of PCLK). Signals: PCLK, PRESETn, PSELx, PENABLE, PWRITE, PADDR, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter. Source: spec 3.1, 4.1, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P481: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !tx_addr && !TX_RD_EN |-> !TX_WRITE_ENA ##1 $stable(tx_wr_ptr));

  // P482 / P482 / no MM tag
  // Source spec 5.3, 6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that when PRESETn is high, DUT_FIFO_TX.wr_ptr is 15, DUT_FIFO_TX.f_full is 0, and a write-only APB transfer to 0x0000_0000 occurs (TX_WRITE_ENA is 1 and TX_RD_EN is 0), TX_DATA_IN is stored at DUT_FIFO_TX.mem index 15, DUT_FIFO_TX.wr_ptr wraps to 0, and DUT_FIFO_TX.counter increments by 1 on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter. Source: spec 5.3, 6.2, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P482: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_ptr == 15 && tx_push_valid && !tx_rd_en |=> tx_wr_ptr == 0 && tx_mem[511:480] == $past(TX_DATA_IN));

  // P483 / P483 / no MM tag
  // Source spec 4.2, 5.3, 6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, DUT_FIFO_TX.f_empty
  // Intent [property] in i2c, that when PRESETn is high and DUT_FIFO_TX.f_empty is 1, if two back-to-back write-only APB transfers to 0x0000_0000 push a first word and then a second word on TX_DATA_IN (TX_WRITE_ENA is 1 and TX_RD_EN is 0), TX_DATA_OUT equals the first word after the first write completes and, on the next rising edge of PCLK after TX_RD_EN is 1 to pop the first word, TX_DATA_OUT equals the second word. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, DUT_FIFO_TX.f_empty. Source: spec 4.2, 5.3, 6.2, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P483: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pair_order);

  // P484 / P484 / no MM tag
  // Source spec 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [property][open] in i2c, that when PRESETn is high, DUT_FIFO_TX.f_full is 0, DUT_FIFO_TX.f_empty is 0, and both TX_WRITE_ENA and TX_RD_EN are 1 in the same cycle, TX_DATA_IN is stored at DUT_FIFO_TX.mem index DUT_FIFO_TX.wr_ptr, both DUT_FIFO_TX.wr_ptr and DUT_FIFO_TX.rd_ptr increment by 1 modulo 16, and DUT_FIFO_TX.counter remains unchanged on the next rising edge of PCLK. Open: the specification describes occupancy counter updates for write-only and read-only operations and does not explicitly confirm simultaneous write and read behavior on the same cycle. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P484: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && !tx_f_full && !tx_f_empty |=> $stable(tx_counter) && tx_mem[{$past(tx_wr_ptr),5'b0} +: 32] == $past(TX_DATA_IN));

  // P485 / P485 / no MM tag
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, TX_DATA_IN, TX_WRITE_ENA, TX_F_EMPTY, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that on the first rising edge of PCLK after PRESETn transitions from low (RESET_N high) to high following a cycle in which PRESETn was low while an APB write to 0x0000_0000 drove TX_DATA_IN and TX_WRITE_ENA, TX_DATA_IN was not accepted into DUT_FIFO_TX and DUT_FIFO_TX.f_empty (TX_F_EMPTY) is 1 with DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, and DUT_FIFO_TX.counter equal to 0 in the same cycle. Signals: PCLK, PRESETn, RESET_N, TX_DATA_IN, TX_WRITE_ENA, TX_F_EMPTY, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P485: assert property (@(posedge PCLK)
    (!PRESETn && TX_WRITE_ENA) ##1 PRESETn |-> fifo_tx_reset_ok);

  // P497 / P497 / no MM tag
  // Source spec 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_FULL, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property][open] in i2c, that while PRESETn remains high, when TX_WRITE_ENA and TX_RD_EN are both asserted in the same clock cycle while DUT_FIFO_TX is full (TX_F_FULL high, DUT_FIFO_TX.counter equal to 15) or empty (TX_F_EMPTY high, DUT_FIFO_TX.counter equal to 0), from the next clock edge DUT_FIFO_TX.counter, TX_F_FULL, TX_F_EMPTY, DUT_FIFO_TX.rd_ptr, and TX_DATA_OUT reflect the net accepted operation (when full, only the read is accepted so DUT_FIFO_TX.rd_ptr increments, TX_DATA_OUT advances to the next entry, and DUT_FIFO_TX.counter decrements by 1; when empty, only the write is accepted so TX_DATA_IN is stored and presented on TX_DATA_OUT and DUT_FIFO_TX.counter increments to 1). Open: spec 5.3 states that occupancy counter is updated for write-only and read-only operations and does not explicitly define simultaneous wr_en and rd_en at full or empty boundaries. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_FULL, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P497: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && tx_rd_en |=> tx_counter == 14 && tx_rd_ptr == ($past(tx_rd_ptr)+4'd1));

  // P497 / P497 / no MM tag
  // Source spec 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_FULL, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property][open] in i2c, that while PRESETn remains high, when TX_WRITE_ENA and TX_RD_EN are both asserted in the same clock cycle while DUT_FIFO_TX is full (TX_F_FULL high, DUT_FIFO_TX.counter equal to 15) or empty (TX_F_EMPTY high, DUT_FIFO_TX.counter equal to 0), from the next clock edge DUT_FIFO_TX.counter, TX_F_FULL, TX_F_EMPTY, DUT_FIFO_TX.rd_ptr, and TX_DATA_OUT reflect the net accepted operation (when full, only the read is accepted so DUT_FIFO_TX.rd_ptr increments, TX_DATA_OUT advances to the next entry, and DUT_FIFO_TX.counter decrements by 1; when empty, only the write is accepted so TX_DATA_IN is stored and presented on TX_DATA_OUT and DUT_FIFO_TX.counter increments to 1). Open: spec 5.3 states that occupancy counter is updated for write-only and read-only operations and does not explicitly define simultaneous wr_en and rd_en at full or empty boundaries. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_FULL, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P497_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_wr_en && tx_rd_en |=> tx_counter == 1 && TX_DATA_OUT == $past(TX_DATA_IN));

  // P498 / P498 / no MM tag
  // Source spec 4.3, 5.4
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, TX_RD_EN, TX_DATA_OUT, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, SDA, SCL
  // Intent [property][open] in i2c, that while PRESETn remains high and TX mode is active (REGISTER_CONFIG[1:0] equal to 2'b10), when DUT_I2C_INTERNAL_RX_TX samples a NACK on SDA (captured in DUT_I2C_INTERNAL_RX_TX.RESPONSE) during any response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1) and enters the NACK retry path, TX_RD_EN remains low and DUT_FIFO_TX.rd_ptr and TX_DATA_OUT remain unchanged across the retry so the same 32-bit word is re-attempted without being prematurely popped. Open: confirm whether external I2C clock stretching or multi-master arbitration must be supported during TX NACK retries. Signals: PRESETn, REGISTER_CONFIG, TX_RD_EN, TX_DATA_OUT, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, SDA, SCL. Source: spec 4.3, 5.4. Env: ENV-1, ENV-2, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  // DEPENDS ON open Vplan wording
  a_P498: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_response_complete && core_RESPONSE |=> $stable(tx_rd_ptr) && !TX_RD_EN);

  // P499 / P499 / no MM tag
  // Source spec 4.2, 5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, TX_F_FULL, TX_DATA_OUT, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.mem
  // Intent [property] in i2c, that while PRESETn remains high, whenever DUT_FIFO_TX is non-empty (TX_F_EMPTY low) and TX_RD_EN is low, an APB write to 0x0000_0000 asserting TX_WRITE_ENA (whether TX_F_FULL is low or high) leaves DUT_FIFO_TX.rd_ptr and TX_DATA_OUT unchanged on the next clock edge so new writes do not disturb the head word being serialized by DUT_I2C_INTERNAL_RX_TX. Signals: PRESETn, PSELx, PENABLE, PWRITE, PADDR, PWDATA, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, TX_F_FULL, TX_DATA_OUT, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.mem. Source: spec 4.2, 5.3, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P499: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_f_empty && !TX_RD_EN && TX_WRITE_ENA |=> $stable(TX_DATA_OUT));

  // P500 / P500 / no MM tag
  // Source spec 3.1, 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that when PRESETn is asserted low (RESET_N high), DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, and DUT_FIFO_TX.counter reset to 0 with TX_F_EMPTY high, and on the first accepted APB write to 0x0000_0000 after PRESETn deasserts high (TX_WRITE_ENA high with TX_RD_EN low), from the next clock edge TX_DATA_OUT equals the written PWDATA (TX_DATA_IN) and TX_F_EMPTY deasserts low. Signals: PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 3.1, 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P500: assert property (@(posedge PCLK)
    !PRESETn |=> fifo_tx_reset_ok);

  // P500 / P500 / no MM tag
  // Source spec 3.1, 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter
  // Intent [property] in i2c, that when PRESETn is asserted low (RESET_N high), DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, and DUT_FIFO_TX.counter reset to 0 with TX_F_EMPTY high, and on the first accepted APB write to 0x0000_0000 after PRESETn deasserts high (TX_WRITE_ENA high with TX_RD_EN low), from the next clock edge TX_DATA_OUT equals the written PWDATA (TX_DATA_IN) and TX_F_EMPTY deasserts low. Signals: PRESETn, RESET_N, PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_DATA_OUT, TX_F_EMPTY, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter. Source: spec 3.1, 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P500_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_push_valid && !tx_rd_en |=> !tx_f_empty && TX_DATA_OUT == $past(PWDATA));

  // P514 / P514 / no MM tag
  // Source spec 5.3, FIFO2
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property][open] in i2c, that while PRESETn remains high, when TX_WRITE_ENA and TX_RD_EN are both asserted in the same cycle while TX_F_EMPTY is high (DUT_FIFO_TX.counter is 0), DUT_FIFO_TX.counter updates to 1 and TX_F_EMPTY deasserts low on the next rising edge of PCLK, and when both are asserted while TX_F_EMPTY is low and TX_F_FULL is low (such as DUT_FIFO_TX.counter is 1), DUT_FIFO_TX.counter remains unchanged and TX_F_EMPTY remains low on the next rising edge of PCLK. Open: the specification only describes occupancy counter updates for write-only and read-only operations and does not define simultaneous wr_en and rd_en behavior. Signals: PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3, FIFO2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P514: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && TX_WRITE_ENA && TX_RD_EN |=> tx_counter == 1 && !tx_f_empty);

  // P515 / P515 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.3
  // Corner case IDs none
  // Signals PRESETn, TX_F_EMPTY, DUT_FIFO_TX.counter, PSELx, PENABLE, PWRITE, PADDR, TX_WRITE_ENA, TX_RD_EN, INT_TX
  // Intent [property] in i2c, that while PRESETn remains high, when TX_F_EMPTY is high (DUT_FIFO_TX.counter is 0) and an accepted APB write to PADDR 0x0000_0000 (PSELx, PENABLE, and PWRITE high) asserts TX_WRITE_ENA while TX_RD_EN is low, on the next rising edge of PCLK DUT_FIFO_TX.counter becomes 1 and both TX_F_EMPTY and INT_TX deassert low. Signals: PRESETn, TX_F_EMPTY, DUT_FIFO_TX.counter, PSELx, PENABLE, PWRITE, PADDR, TX_WRITE_ENA, TX_RD_EN, INT_TX. Source: spec 3.1, 4.1, 4.5, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P515: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && accepted && tx_addr && !TX_RD_EN |=> !tx_f_empty && tx_counter == 1);

  // P534 / P534 / no MM tag
  // Source spec 5.1, 5.3
  // Corner case IDs none
  // Signals PRESETn, TX_F_FULL, w_full, DUT_FIFO_TX.f_full, TX_F_EMPTY
  // Intent [property] in i2c, that when PRESETn is 1, TX_F_FULL equals w_full and DUT_FIFO_TX.f_full in the same cycle, and TX_F_FULL and TX_F_EMPTY are never both 1 in the same cycle. Signals: PRESETn, TX_F_FULL, w_full, DUT_FIFO_TX.f_full, TX_F_EMPTY. Source: spec 5.1, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P534: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_tx_full == w_full && w_full == tx_f_full && !(tx_f_full && tx_f_empty));

  // P535 / P535 / no MM tag
  // Source spec 5.3, 6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_RD_EN, TX_WRITE_ENA, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.rd_ptr
  // Intent [property] in i2c, that when PRESETn remains 1 and a read-only operation occurs on DUT_FIFO_TX (TX_RD_EN is 1 and TX_WRITE_ENA is 0) while TX_F_FULL is 1 (DUT_FIFO_TX.counter is 15), DUT_FIFO_TX.counter decrements to 14, DUT_FIFO_TX.rd_ptr increments by 1 modulo 16, and TX_F_FULL deasserts to 0 on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_RD_EN, TX_WRITE_ENA, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.rd_ptr. Source: spec 5.3, 6.2, FIFO Queue Semantics. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P535: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && TX_RD_EN && !TX_WRITE_ENA |=> !tx_f_full && tx_counter == 14);

  // P536 / P536 / no MM tag
  // Source spec 4.1, 4.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, TX_F_FULL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.next_state_tx
  // Intent [property] in i2c, that when PRESETn remains 1, REGISTER_CONFIG[1:0] is 2'b00 (idle mode), DUT_I2C_INTERNAL_RX_TX.state_tx is in IDLE, and TX_F_FULL is 1, DUT_I2C_INTERNAL_RX_TX.next_state_tx stays in IDLE in the same cycle and DUT_I2C_INTERNAL_RX_TX.state_tx remains in IDLE on the next rising edge of PCLK without initiating a START condition. Signals: PCLK, PRESETn, REGISTER_CONFIG, TX_F_FULL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.next_state_tx. Source: spec 4.1, 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P536: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && tx_f_full |-> next_tx == IDLE);

  // P557 / P557 / new
  // Source spec 4.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_FIFO_TX.rd_ptr
  // Intent [property] in i2c, that while PRESETn remains 1 in transmit mode (REGISTER_CONFIG[1:0] is 2'b10) with non-zero TIMEOUT_CONFIG, when TX_RD_EN asserts to 1 upon completing RESPONSE_DATA1_1 with ACK (DUT_I2C_INTERNAL_RX_TX.RESPONSE is 0) and DUT_I2C_INTERNAL_RX_TX.state_tx enters STOP, TX_RD_EN deasserts to 0 on the next rising edge of PCLK and remains 0 throughout STOP so DUT_FIFO_TX.rd_ptr advances by exactly 1 for that completed 32-bit frame rather than popping on every cycle of STOP. Signals: PCLK, PRESETn, REGISTER_CONFIG, TIMEOUT_CONFIG, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_FIFO_TX.rd_ptr. Source: spec 4.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8, ENV-9, ENV-10. Check: none. Mismatch: new.
  a_P557: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_stop && TX_RD_EN && !core_RESPONSE |=> !TX_RD_EN until !tx_stop);

  // P558 / P558 / no MM tag
  // Source spec 4.1, 4.3, 4.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_RD_EN, DUT_FIFO_TX.rd_ptr
  // Intent [property] in i2c, that while PRESETn remains 1 and receive mode (REGISTER_CONFIG[1:0] is 2'b01) is selected with DUT_I2C_INTERNAL_RX_TX.state_tx in IDLE, even when DUT_FIFO_TX is non-empty (TX_F_EMPTY is 0), DUT_I2C_INTERNAL_RX_TX.state_tx remains in IDLE, TX_RD_EN remains 0, and DUT_FIFO_TX.rd_ptr does not advance on the next rising edge of PCLK. Signals: PCLK, PRESETn, REGISTER_CONFIG, TX_F_EMPTY, DUT_I2C_INTERNAL_RX_TX.state_tx, TX_RD_EN, DUT_FIFO_TX.rd_ptr. Source: spec 4.1, 4.3, 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P558: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !tx_active && tx_pending |=> !tx_active && !TX_RD_EN);

  // P580 / P580 / no MM tag
  // Source spec 3.1, 5.2
  // Corner case IDs none
  // Signals PRESETn, TX_WRITE_ENA, PREADY, RX_RD_EN
  // Intent [property] in i2c, that whenever PRESETn is 1 and TX_WRITE_ENA is 1, PREADY is 1 and RX_RD_EN is 0 in the same cycle. Signals: PRESETn, TX_WRITE_ENA, PREADY, RX_RD_EN. Source: spec 3.1, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P580: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_WRITE_ENA |-> PREADY && !RX_RD_EN);

  // P606 / P606 / new
  // Source spec 4.1, 4.4, 5.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, DATA_CONFIG_REG, state_rx, next_state_rx, count_receive_data
  // Intent [property] in module_i2c, that while PRESETn remains high, when idle mode (DATA_CONFIG_REG[1:0] is 2'b00) or transmit mode (DATA_CONFIG_REG[1:0] is 2'b10) is selected and state_rx is in IDLE, state_rx remains in IDLE and count_receive_data does not increment on the next rising edge of PCLK. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, next_state_rx, count_receive_data. Source: spec 4.1, 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none. Mismatch: new.
  a_P606: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode inside {2'd0,2'd2} && !rx_active |=> !rx_active && $stable(core_count_receive_data));

  // P626 / P626 / no MM tag
  // Source spec 4.4, 5.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, DATA_CONFIG_REG, state_rx, count_rx, count_receive_data
  // Intent [property] in module_i2c, that while PRESETn remains high and receive mode is selected (DATA_CONFIG_REG[1:0] equals 2'b01), when state_rx is in DELAY_BYTES with count_receive_data strictly less than DATA_CONFIG_REG[13:2], or when state_rx is in any active bit-sampling phase (CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, or DATA1_1 through DATA1_8), count_rx remains unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, count_rx, count_receive_data. Source: spec 4.4, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-11. Check: none.
  a_P626: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_state_rx == DELAY_BYTES && core_count_receive_data < divisor |=> $stable(core_count_rx));

  // P649 / P649 / no MM tag
  // Source spec 4.3, I2C3
  // Corner case IDs none
  // Signals PRESETn, state_tx, count_send_data, DATA_CONFIG_REG, BR_CLK_O, SDA_OUT
  // Intent [property] in module_i2c, that when PRESETn remains high and state_tx is in any TX data-bit phase (CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, or DATA1_1 through DATA1_8) paced by count_send_data, SDA_OUT remains stable on every clock cycle where BR_CLK_O is high and changes only while BR_CLK_O is low. Signals: PRESETn, state_tx, count_send_data, DATA_CONFIG_REG, BR_CLK_O, SDA_OUT. Source: spec 4.3, I2C3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  a_P649: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_scl && $past(tx_scl) |-> $stable(tx_sda));

  // P667 / P667 / no MM tag
  // Source spec 4.3, 4.5
  // Corner case IDs none
  // Signals PRESETn, state_tx, DATA_CONFIG_REG, TX_EMPTY, count_timeout, TIMEOUT_TX, SDA, SCL
  // Intent [property][open] in module_i2c, that when PRESETn stays 1, state_tx is in IDLE with DATA_CONFIG_REG[1:0] equal to 2'b10 and TX_EMPTY at 0, count_timeout reaches TIMEOUT_TX while SDA and SCL are 0, and SDA and SCL subsequently return to bus-idle high (1), state_tx eventually transitions to START rather than remaining permanently blocked. Open: must count_timeout reset when SDA and SCL return high in IDLE so that releasing the bus after count_timeout reaches TIMEOUT_TX unblocks TX transfer start instead of deadlocking at count_timeout equal to TIMEOUT_TX? Signals: PRESETn, state_tx, DATA_CONFIG_REG, TX_EMPTY, count_timeout, TIMEOUT_TX, SDA, SCL. Source: spec 4.3, 4.5. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P667: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !tx_active && tx_pending && timeout_count == TIMEOUT_CONFIG && !SDA && !SCL) ##[1:$] (SDA && SCL && mode == 2) |-> s_eventually tx_start);

  // P683 / P683 / no MM tag
  // Source spec 4.3, 5.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, DATA_CONFIG_REG, state_tx, count_tx
  // Intent [property] in module_i2c, that while PRESETn remains high and DATA_CONFIG_REG[1:0] is 2'b10 (transmit mode), whenever state_tx is in any byte data-bit phase (CONTROLIN_1 through CONTROLIN_8, ADDRESS_1 through ADDRESS_8, DATA0_1 through DATA0_8, or DATA1_1 through DATA1_8) or its corresponding response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1), count_tx remains unchanged on the next rising edge of PCLK so that any NACK retries the current byte group. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_tx, count_tx. Source: spec 4.3, 5.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9. Check: none.
  a_P683: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && (tx_bits || (tx_ack && !tx_response_complete)) |=> $stable(core_count_tx));

  // P730 / P730 / no MM tag
  // Source spec 4.1, 4.4, 4.5
  // Corner case IDs none
  // Signals PRESETn, REGISTER_CONFIG, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL, RX_WRITE_ENA
  // Intent [property] in i2c, that while PRESETn is high, REGISTER_CONFIG[1:0] is 2'b11 so error and PSLVERR are high, and DUT_I2C_INTERNAL_RX_TX.state_rx is in IDLE, even when SDA and SCL transition low or toggle on the I2C bus, on the next clock edge DUT_I2C_INTERNAL_RX_TX.state_rx remains in IDLE, DUT_I2C_INTERNAL_RX_TX.count_receive_data does not increment, and RX_WRITE_ENA remains low. Signals: PRESETn, REGISTER_CONFIG, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL, RX_WRITE_ENA. Source: spec 4.1, 4.4, 4.5. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P730: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !rx_active |=> !rx_active && $stable({rx_sda,rx_scl,core_count_receive_data}));

  // P733 / P733 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.2, AMBA APB
  // Corner case IDs none
  // Signals PRESETn, error, PSLVERR, REGISTER_CONFIG, PADDR, PWDATA, PSELx, PENABLE, PWRITE, PREADY
  // Intent [property] in i2c, that while PRESETn is high and error is low (REGISTER_CONFIG[1:0] is not 2'b11), during the APB Setup phase of a write to PADDR 0x0000_0008 with PWDATA[1:0] equal to 2'b11 (PSELx high, PENABLE low, PWRITE high), error and PSLVERR remain low on the next clock edge; and once the Access phase completes (PSELx high, PENABLE high, PWRITE high, PREADY high), REGISTER_CONFIG[1:0] becomes 2'b11 and both error and PSLVERR assert high from the next clock edge. Signals: PRESETn, error, PSLVERR, REGISTER_CONFIG, PADDR, PWDATA, PSELx, PENABLE, PWRITE, PREADY. Source: spec 3.1, 4.1, 4.5, 5.2, AMBA APB. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P733: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 3 && setup_phase && cfg_addr && PWDATA[1:0] == 3 |=> !error && !PSLVERR);

  // P734 / P734 / no MM tag
  // Source spec 3.1, 4.1, 4.5, 5.2
  // Corner case IDs none
  // Signals PRESETn, PADDR, PSELx, PENABLE, PWRITE, PREADY, PWDATA, REGISTER_CONFIG, error, PSLVERR
  // Intent [property] in i2c, that while PRESETn is high, whenever no APB write to PADDR 0x0000_0008 completes (including an accepted write to 0x0000_0000 or 0x0000_000C with PWDATA[1:0] equal to 2'b11, an accepted read from 0x0000_0004, or a read with PWRITE low at 0x0000_0008), REGISTER_CONFIG is unchanged on the next clock edge and error and PSLVERR retain their previous value. Signals: PRESETn, PADDR, PSELx, PENABLE, PWRITE, PREADY, PWDATA, REGISTER_CONFIG, error, PSLVERR. Source: spec 3.1, 4.1, 4.5, 5.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P734: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !cfg_write |=> $stable({error,PSLVERR}));

  // P735 / P735 / no MM tag
  // Source spec 4.1, 4.5, 4.6, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, error, PSLVERR
  // Intent [property] in i2c, that on the first rising edge of PCLK where PRESETn is high after PRESETn was low on the previous rising edge—including when error and PSLVERR were high in error mode before reset—REGISTER_CONFIG[1:0] is 2'b00 and both error and PSLVERR are low in the same cycle. Signals: PCLK, PRESETn, REGISTER_CONFIG, error, PSLVERR. Source: spec 4.1, 4.5, 4.6, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none.
  a_P735: assert property (@(posedge PCLK)
    $rose(PRESETn) |-> mode == 0 && !error && !PSLVERR);

  // P736 / P736 / no MM tag
  // Source spec 4.1, 4.5, 4.6
  // Corner case IDs none
  // Signals PRESETn, PADDR, PSELx, PENABLE, PWRITE, PREADY, PWDATA, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx
  // Intent [property][open] in i2c, that while PRESETn is high, when an accepted APB write to PADDR 0x0000_0008 programs PWDATA[1:0] to 2'b11 while a serial transfer is already active (DUT_I2C_INTERNAL_RX_TX.state_tx or DUT_I2C_INTERNAL_RX_TX.state_rx is not in IDLE), error and PSLVERR assert high from the next clock edge. Open: the specification does not state whether programming error mode 2'b11 mid-transfer must immediately abort the active TX or RX state machine back to IDLE or allow the in-progress frame to finish. Signals: PRESETn, PADDR, PSELx, PENABLE, PWRITE, PREADY, PWDATA, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx. Source: spec 4.1, 4.5, 4.6. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  // DEPENDS ON open Vplan wording
  a_P736: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3 && (tx_active || rx_active) |=> error && PSLVERR && !TX_RD_EN);

  // P757 / P757 / no MM tag
  // Source spec 5.3, 6.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_RD_EN, DUT_FIFO_TX.rd_ptr, RX_RD_EN, DUT_FIFO_RX.rd_ptr
  // Intent [property] in i2c, that while PRESETn remains high, whenever TX_RD_EN is 0 at a rising edge of PCLK then DUT_FIFO_TX.rd_ptr holds its value unchanged on the next rising edge of PCLK, and whenever RX_RD_EN is 0 at a rising edge of PCLK then DUT_FIFO_RX.rd_ptr holds its value unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_RD_EN, DUT_FIFO_TX.rd_ptr, RX_RD_EN, DUT_FIFO_RX.rd_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P757: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !TX_RD_EN |=> $stable(tx_rd_ptr));

  // P757 / P757 / no MM tag
  // Source spec 5.3, 6.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_RD_EN, DUT_FIFO_TX.rd_ptr, RX_RD_EN, DUT_FIFO_RX.rd_ptr
  // Intent [property] in i2c, that while PRESETn remains high, whenever TX_RD_EN is 0 at a rising edge of PCLK then DUT_FIFO_TX.rd_ptr holds its value unchanged on the next rising edge of PCLK, and whenever RX_RD_EN is 0 at a rising edge of PCLK then DUT_FIFO_RX.rd_ptr holds its value unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_RD_EN, DUT_FIFO_TX.rd_ptr, RX_RD_EN, DUT_FIFO_RX.rd_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P757_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !RX_RD_EN |=> $stable(rx_rd_ptr));

  // P794 / P794 / new
  // Source spec 4.4
  // Corner case IDs none
  // Signals PCLK, PRESETn, DATA_CONFIG_REG, state_rx, next_state_rx, count_receive_data, fifo_rx_data_in, SDA, SCL
  // Intent [property] in module_i2c, that while PRESETn remains high (1), when DATA_CONFIG_REG[1:0] is 2'b01 (receive mode) and state_rx is in START during a valid incoming I2C frame on SDA and SCL after a prior frame left fifo_rx_data_in[1:0] non-zero, once count_receive_data reaches DATA_CONFIG_REG[13:2], state_rx advances to CONTROLIN_1 on the next rising edge of PCLK rather than aborting back to IDLE based on stale fifo_rx_data_in bits. Signals: PCLK, PRESETn, DATA_CONFIG_REG, state_rx, next_state_rx, count_receive_data, fifo_rx_data_in, SDA, SCL. Source: spec 4.4. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-11, ENV-12. Check: none. Mismatch: new.
  // This sample is a candidate valid-START context. Independent frame qualification is missing.
  a_P794: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_start && core_count_receive_data == divisor && RX_DATA_IN[1:0] != 0 |=> core_state_rx == 6'd2);

  // P864 / P864 / no MM tag
  // Source spec 4.1, 4.3, 5.4, I2C2, I2C3
  // Corner case IDs none
  // Signals PCLK, PRESETn, REGISTER_CONFIG, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data
  // Intent [property][open] in i2c, that while PRESETn remains high, when REGISTER_CONFIG[13:2] is programmed to 0 and TX mode (REGISTER_CONFIG[1:0] is 2'b10) starts a transfer from IDLE, DUT_I2C_INTERNAL_RX_TX.state_tx produces valid I2C START, data, acknowledge, and STOP phases on SDA and SCL. Open: the specification does not state the minimum legal timing divisor in DATA_CONFIG_REG[13:2] required for valid I2C waveform generation. Signals: PCLK, PRESETn, REGISTER_CONFIG, SDA, SCL, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data. Source: spec 4.1, 4.3, 5.4, I2C2, I2C3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-9, ENV-10. Check: none.
  // DEPENDS ON open Vplan wording
  a_P864: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && divisor == 0 && $rose(tx_start) |-> strong((tx_start && bus_start)[->1] ##[1:$] (core_state_tx == ACK_CTL) ##[1:$] (core_state_tx == ACK_ADDR) ##[1:$] (core_state_tx == ACK_D0) ##[1:$] (core_state_tx == ACK_D1) ##[1:$] (tx_stop && bus_stop)));

  // P893 / P893 / no MM tag
  // Source spec 5.3, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property] in i2c, that while PRESETn remains high, when a write-only transfer occurs on DUT_FIFO_TX while it is not full (TX_WRITE_ENA high, TX_RD_EN low, TX_F_FULL low), DUT_FIFO_TX.w_counter equals DUT_FIFO_TX.counter + 1 in the same cycle and DUT_FIFO_TX.counter updates to that DUT_FIFO_TX.w_counter value on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P893: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && !tx_rd_en |-> tx_next_count == tx_counter + 4'd1);

  // P894 / P894 / no MM tag
  // Source spec 5.3, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property] in i2c, that while PRESETn remains high, when a read-only transfer occurs on DUT_FIFO_TX while it is not empty (TX_RD_EN high, TX_WRITE_ENA low, TX_F_EMPTY low), DUT_FIFO_TX.w_counter equals DUT_FIFO_TX.counter - 1 in the same cycle and DUT_FIFO_TX.counter updates to that DUT_FIFO_TX.w_counter value on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P894: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && !tx_wr_en |-> tx_next_count == tx_counter - 4'd1);

  // P895 / P895 / MM-12
  // Source spec 5.3, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property] in i2c, that while PRESETn remains high, after DUT_FIFO_TX fills to occupancy 15 (DUT_FIFO_TX.counter == 15, TX_F_FULL high), if an APB write-only occurs while full (TX_WRITE_ENA high, TX_RD_EN low), DUT_FIFO_TX.w_counter equals 15 in the same cycle without wrapping to 0 or latching a prior value, and DUT_FIFO_TX.counter remains 15 with TX_F_FULL high on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 5.3, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none. Mismatch: MM-12.
  a_P895: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && !tx_rd_en |-> tx_next_count == 15 ##1 (tx_counter == 15 && tx_f_full));

  // P896 / P896 / MM-12
  // Source spec 5.3, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.counter, DUT_FIFO_RX.w_counter
  // Intent [property] in i2c, that while PRESETn remains high, when DUT_FIFO_RX is empty (DUT_FIFO_RX.counter == 0, RX_F_EMPTY high) and an APB read-only occurs (RX_RD_EN high, RX_WRITE_ENA low), DUT_FIFO_RX.w_counter equals 0 in the same cycle without underflowing to 15 or latching a prior value, and DUT_FIFO_RX.counter remains 0 with RX_F_EMPTY high on the next rising edge of PCLK. Signals: PCLK, PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.counter, DUT_FIFO_RX.w_counter. Source: spec 5.3, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none. Mismatch: MM-12.
  a_P896: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_rd_en && !rx_wr_en |-> rx_next_count == 0 ##1 (rx_counter == 0 && rx_f_empty));

  // P897 / P897 / no MM tag
  // Source spec 5.3, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_FULL, RX_F_EMPTY, DUT_FIFO_RX.counter, DUT_FIFO_RX.w_counter
  // Intent [property] in i2c, that while PRESETn remains high, on DUT_FIFO_RX a write-only when not full (RX_WRITE_ENA high, RX_RD_EN low, RX_F_FULL low) drives DUT_FIFO_RX.w_counter to DUT_FIFO_RX.counter + 1 in the same cycle and updates DUT_FIFO_RX.counter on the next rising edge of PCLK, and a read-only when not empty (RX_RD_EN high, RX_WRITE_ENA low, RX_F_EMPTY low) drives DUT_FIFO_RX.w_counter to DUT_FIFO_RX.counter - 1 in the same cycle and updates DUT_FIFO_RX.counter on the next rising edge of PCLK. Signals: PCLK, PRESETn, RX_WRITE_ENA, RX_RD_EN, RX_F_FULL, RX_F_EMPTY, DUT_FIFO_RX.counter, DUT_FIFO_RX.w_counter. Source: spec 5.3, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-11. Check: none.
  a_P897: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && !rx_rd_en |-> rx_next_count == rx_counter + 4'd1);

  // P898 / P898 / MM-12
  // Source spec 4.6, 5.3, 7
  // Corner case IDs none
  // Signals PCLK, PRESETn, RESET_N, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property] in i2c, that when PRESETn is asserted low (RESET_N high) while DUT_FIFO_TX holds one or more entries (DUT_FIFO_TX.counter > 0), DUT_FIFO_TX.counter clears to 0 on the next rising edge of PCLK, and on the first cycle after PRESETn deasserts high with TX_WRITE_ENA low and TX_RD_EN low, DUT_FIFO_TX.w_counter equals 0 rather than retaining any pre-reset value. Signals: PCLK, PRESETn, RESET_N, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 4.6, 5.3, 7. Env: ENV-1, ENV-2, ENV-4, ENV-5. Check: none. Mismatch: MM-12.
  a_P898: assert property (@(posedge PCLK)
    !PRESETn && tx_counter > 0 |=> fifo_tx_reset_ok);

  // P899 / P899 / no MM tag
  // Source spec 5.3, FIFO1
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr
  // Intent [property] in i2c, that while PRESETn remains high and no simultaneous TX_WRITE_ENA and TX_RD_EN occur, across sequences of write-only and read-only transfers that advance DUT_FIFO_TX.wr_ptr and DUT_FIFO_TX.rd_ptr past their 4-bit wrap boundary from 15 to 0, DUT_FIFO_TX.counter (updated from DUT_FIFO_TX.w_counter) always equals (DUT_FIFO_TX.wr_ptr - DUT_FIFO_TX.rd_ptr) modulo 16 on every rising edge of PCLK. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr. Source: spec 5.3, FIFO1. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P899: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_accounting_contaminated && !(tx_wr_en && tx_rd_en) |=> tx_counter == tx_distance);

  // P900 / P900 / no MM tag
  // Source spec 4.5, 5.3
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, INT_TX, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter
  // Intent [property] in i2c, that while PRESETn remains high, when DUT_FIFO_TX is empty (DUT_FIFO_TX.counter == 0, TX_F_EMPTY high, INT_TX high) and a write-only occurs (TX_WRITE_ENA high, TX_RD_EN low), DUT_FIFO_TX.w_counter equals 1 in the same cycle and on the next rising edge of PCLK DUT_FIFO_TX.counter becomes 1 while TX_F_EMPTY and INT_TX deassert low; conversely, when DUT_FIFO_TX.counter == 1 and a read-only occurs (TX_RD_EN high, TX_WRITE_ENA low), DUT_FIFO_TX.w_counter equals 0 in the same cycle and on the next rising edge of PCLK DUT_FIFO_TX.counter becomes 0 while TX_F_EMPTY and INT_TX assert high. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, INT_TX, DUT_FIFO_TX.counter, DUT_FIFO_TX.w_counter. Source: spec 4.5, 5.3. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P900: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_push_valid && !tx_rd_en |-> tx_next_count == 1 ##1 (tx_counter == 1 && !INT_TX));

  // P921 / P921 / no MM tag
  // Source spec 5.3, 6.2
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr
  // Intent [property] in i2c, that while PRESETn is 1, whenever TX_WRITE_ENA is 0 (including during read-only pops with TX_RD_EN equal to 1 or APB accesses to addresses other than 0x0000_0000) DUT_FIFO_TX.wr_ptr holds its value unchanged on the next rising edge of PCLK, and whenever RX_WRITE_ENA is 0 (including during APB reads at 0x0000_0004 with RX_RD_EN equal to 1) DUT_FIFO_RX.wr_ptr holds its value unchanged on the next rising edge of PCLK. Signals: PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.wr_ptr, RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.wr_ptr. Source: spec 5.3, 6.2. Env: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5. Check: none.
  a_P921: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !TX_WRITE_ENA |=> $stable(tx_wr_ptr));
