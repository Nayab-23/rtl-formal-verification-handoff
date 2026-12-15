  // Plan V-CC-1. Corner cases CC-1.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.data_out, INT_TX, PREADY.
  // Intent: Starting from empty DUT_FIFO_TX (counter==0, f_empty==1, INT_TX==1) with no TX pops, after 15 accepted APB writes to 0x0000_0000 push 15 distinct words, DUT_FIFO_TX.f_full remains 0 at counter==14 and asserts 1 at counter==15; subsequently popping all 15 entries via TX transfers delivers all 15 words in FIFO order with none lost or duplicated, clearing f_full at counter==14 and asserting f_empty and INT_TX at counter==0 (usable depth 15 vs 16 entries provisional).
  // Interpretation: Checks the occupancy boundaries and pop data. Distinct-word workload is a cover scenario obligation.
  a_V_CC_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid |-> tx_ordered);

  // Plan V-CC-1. Corner cases CC-1.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.data_out, INT_TX, PREADY.
  // Intent: Starting from empty DUT_FIFO_TX (counter==0, f_empty==1, INT_TX==1) with no TX pops, after 15 accepted APB writes to 0x0000_0000 push 15 distinct words, DUT_FIFO_TX.f_full remains 0 at counter==14 and asserts 1 at counter==15; subsequently popping all 15 entries via TX transfers delivers all 15 words in FIFO order with none lost or duplicated, clearing f_full at counter==14 and asserting f_empty and INT_TX at counter==0 (usable depth 15 vs 16 entries provisional).
  // Interpretation: Checks the occupancy boundaries and pop data. Distinct-word workload is a cover scenario obligation.
  a_V_CC_1_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 14 && tx_push_valid && !tx_rd_en |=> tx_counter == 15 && tx_f_full);

  // Plan V-CC-1. Corner cases CC-1.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.data_out, INT_TX, PREADY.
  // Intent: Starting from empty DUT_FIFO_TX (counter==0, f_empty==1, INT_TX==1) with no TX pops, after 15 accepted APB writes to 0x0000_0000 push 15 distinct words, DUT_FIFO_TX.f_full remains 0 at counter==14 and asserts 1 at counter==15; subsequently popping all 15 entries via TX transfers delivers all 15 words in FIFO order with none lost or duplicated, clearing f_full at counter==14 and asserting f_empty and INT_TX at counter==0 (usable depth 15 vs 16 entries provisional).
  // Interpretation: Checks the occupancy boundaries and pop data. Distinct-word workload is a cover scenario obligation.
  a_V_CC_1_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && tx_pop_valid && !tx_wr_en |=> tx_f_empty && INT_TX);

  // Plan V-CC-2. Corner cases CC-2.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.f_full, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.mem.
  // Intent: 'Open: after 15 accepted APB writes to 0x0000_0000 have filled DUT_FIFO_TX to f_full==1 (counter==15; 16 entries, structure: DUT_FIFO_TX.mem; values 0..15, structure: DUT_FIFO_TX.counter, 4 bits), when one more APB write to 0x0000_0000 is issued with no concurrent TX pop, it must be decided whether the write is ignored (leaving counter, wr_ptr, and mem unchanged), overwrites data, stalls PREADY, or asserts PSLVERR.'
  a_V_CC_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && !tx_rd_en |=> $stable({tx_wr_ptr,tx_counter,tx_mem}));

  // Plan V-CC-3. Corner cases CC-3.
  // Referenced plan signals: DUT_FIFO_TX.rd_en, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.counter, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en.
  // Intent: 'Open: while DUT_FIFO_TX is empty (counter==0, f_empty==1), when DUT_FIFO_TX.rd_en (DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en) is asserted, it must be decided whether DUT_FIFO_TX.counter and DUT_FIFO_TX.rd_ptr remain unchanged without underflow wrap and whether module_i2c must never assert fifo_tx_rd_en when empty.'
  a_V_CC_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && tx_rd_en && !tx_wr_en |=> $stable({tx_rd_ptr,tx_counter}));

  // Plan V-CC-4. Corner cases CC-4.
  // Referenced plan signals: DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, INT_RX, PRDATA.
  // Intent: 'Open: after pushing 15 entries into DUT_FIFO_RX without APB reads until counter==15 and f_full==1 (with f_full==0 at counter==14) and draining all 15 entries via APB reads at 0x0000_0004 until counter==0 and f_empty/INT_RX assert, whether normal RX sequencing drives fifo_rx_wr_en and whether usable depth is 15 or 16 entries (structure: DUT_FIFO_RX.mem 16 entries, counter 4 bits) must be decided.'
  a_V_CC_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 14 && rx_push_valid && !rx_rd_en |=> rx_f_full);

  // Plan V-CC-4. Corner cases CC-4.
  // Referenced plan signals: DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, INT_RX, PRDATA.
  // Intent: 'Open: after pushing 15 entries into DUT_FIFO_RX without APB reads until counter==15 and f_full==1 (with f_full==0 at counter==14) and draining all 15 entries via APB reads at 0x0000_0004 until counter==0 and f_empty/INT_RX assert, whether normal RX sequencing drives fifo_rx_wr_en and whether usable depth is 15 or 16 entries (structure: DUT_FIFO_RX.mem 16 entries, counter 4 bits) must be decided.'
  a_V_CC_4_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid |-> rx_ordered);

  // Plan V-CC-4. Corner cases CC-4.
  // Referenced plan signals: DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, INT_RX, PRDATA.
  // Intent: 'Open: after pushing 15 entries into DUT_FIFO_RX without APB reads until counter==15 and f_full==1 (with f_full==0 at counter==14) and draining all 15 entries via APB reads at 0x0000_0004 until counter==0 and f_empty/INT_RX assert, whether normal RX sequencing drives fifo_rx_wr_en and whether usable depth is 15 or 16 entries (structure: DUT_FIFO_RX.mem 16 entries, counter 4 bits) must be decided.'
  a_V_CC_4_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && rx_pop_valid && !rx_wr_en |=> rx_f_empty && INT_RX);

  // Plan V-CC-5. Corner cases CC-5.
  // Referenced plan signals: DUT_FIFO_RX.wr_en, DUT_FIFO_RX.f_full, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.mem, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_I2C_INTERNAL_RX_TX.fifo_rx_f_full.
  // Intent: 'Open: after DUT_FIFO_RX has been filled to f_full==1 (counter==15; 16 entries, structure: DUT_FIFO_RX.mem; values 0..15, structure: DUT_FIFO_RX.counter, 4 bits), when one more write is requested via DUT_FIFO_RX.wr_en with no APB read, it must be decided whether DUT_FIFO_RX blocks the write (preserving counter, wr_ptr, and mem) or overwrites data, and whether module_i2c gates fifo_rx_wr_en using fifo_rx_f_full.'
  a_V_CC_5_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && rx_wr_en && !rx_rd_en |=> $stable({rx_wr_ptr,rx_counter,rx_mem}));

  // Plan V-CC-6. Corner cases CC-6.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, PRDATA, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.counter, DUT_FIFO_RX.rd_ptr.
  // Intent: 'Open: while DUT_FIFO_RX is empty (counter==0, f_empty==1), when an APB read is issued at 0x0000_0004, it must be decided whether DUT_FIFO_RX.counter and DUT_FIFO_RX.rd_ptr stay unchanged without underflow, what PRDATA returns, and whether PREADY stalls or PSLVERR asserts.'
  // Interpretation: Checks FIFO underflow protection. Empty PRDATA/error policy is open. RTL continues to expose the memory read port.
  a_V_CC_6_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_rd_en && !rx_wr_en |=> $stable({rx_rd_ptr,rx_counter}));

  // Plan V-CC-7. Corner cases CC-7.
  // Referenced plan signals: DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, DUT_FIFO_TX.data_out, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, DUT_FIFO_RX.data_out.
  // Intent: 'Open: after performing 16 pushes and pops through DUT_FIFO_TX or DUT_FIFO_RX so wr_ptr and rd_ptr reach 15 (values 0..15, structure: wr_ptr and rd_ptr, 4 bits) and performing another push and pop, it must be decided whether wr_ptr and rd_ptr wrap cleanly from 15 to 0 with no lost, corrupted, or duplicated entries across the wrap boundary.'
  a_V_CC_7_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && tx_wr_ptr == 15 |=> tx_wr_ptr == 0);

  // Plan V-CC-7. Corner cases CC-7.
  // Referenced plan signals: DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, DUT_FIFO_TX.data_out, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, DUT_FIFO_RX.data_out.
  // Intent: 'Open: after performing 16 pushes and pops through DUT_FIFO_TX or DUT_FIFO_RX so wr_ptr and rd_ptr reach 15 (values 0..15, structure: wr_ptr and rd_ptr, 4 bits) and performing another push and pop, it must be decided whether wr_ptr and rd_ptr wrap cleanly from 15 to 0 with no lost, corrupted, or duplicated entries across the wrap boundary.'
  a_V_CC_7_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_rd_ptr == 15 |=> tx_rd_ptr == 0);

  // Plan V-CC-7. Corner cases CC-7.
  // Referenced plan signals: DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, DUT_FIFO_TX.data_out, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, DUT_FIFO_RX.data_out.
  // Intent: 'Open: after performing 16 pushes and pops through DUT_FIFO_TX or DUT_FIFO_RX so wr_ptr and rd_ptr reach 15 (values 0..15, structure: wr_ptr and rd_ptr, 4 bits) and performing another push and pop, it must be decided whether wr_ptr and rd_ptr wrap cleanly from 15 to 0 with no lost, corrupted, or duplicated entries across the wrap boundary.'
  a_V_CC_7_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && rx_wr_ptr == 15 |=> rx_wr_ptr == 0);

  // Plan V-CC-7. Corner cases CC-7.
  // Referenced plan signals: DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, DUT_FIFO_TX.data_out, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, DUT_FIFO_RX.data_out.
  // Intent: 'Open: after performing 16 pushes and pops through DUT_FIFO_TX or DUT_FIFO_RX so wr_ptr and rd_ptr reach 15 (values 0..15, structure: wr_ptr and rd_ptr, 4 bits) and performing another push and pop, it must be decided whether wr_ptr and rd_ptr wrap cleanly from 15 to 0 with no lost, corrupted, or duplicated entries across the wrap boundary.'
  a_V_CC_7_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && rx_rd_ptr == 15 |=> rx_rd_ptr == 0);

  // Plan V-CC-8. Corner cases CC-8.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: 'Open: after programming DATA_CONFIG_REG[13:2] to 4095 (values 0..4095, structure: count_send_data and count_receive_data, 12 bits) and running a TX or RX serial phase until count_send_data or count_receive_data reaches 4095, it must be decided whether the counter resets cleanly on match and advances the phase without unintended wrap or stall.'
  a_V_CC_8_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && tx_bits && core_count_send_data == 4095 |=> core_count_send_data == 0 && $changed(core_state_tx));

  // Plan V-CC-8. Corner cases CC-8.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: 'Open: after programming DATA_CONFIG_REG[13:2] to 4095 (values 0..4095, structure: count_send_data and count_receive_data, 12 bits) and running a TX or RX serial phase until count_send_data or count_receive_data reaches 4095, it must be decided whether the counter resets cleanly on match and advances the phase without unintended wrap or stall.'
  a_V_CC_8_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor == 4095 && rx_bits && core_count_receive_data == 4095 |=> core_count_receive_data == 0 && $changed(core_state_rx));

  // Plan V-CC-9. Corner cases CC-9.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE.
  // Intent: 'Open: after programming TIMEOUT_TX to 4095 or to a 14-bit value in 4096..16383 (structure: TIMEOUT_TX, 14 bits) and holding TX in IDLE while count_timeout increments to 4095 (values 0..4095, structure: count_timeout, 12 bits) and steps once more, it must be decided how the 12-bit count_timeout compares to 14-bit TIMEOUT_TX and whether count_timeout wraps, saturates, or triggers timeout progression.'
  a_V_CC_9_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && core_count_timeout == 4095 && core_TIMEOUT_TX >= 4095 |=> core_count_timeout == 0);

  // Plan V-CC-10. Corner cases CC-10.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, NACK.
  // Intent: 'Open: after advancing count_tx or count_rx through values 0, 1, 2, and 3 (values 0..3, structure: count_tx and count_rx, 2 bits) across CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* phases and stepping past value 3 or entering a NACK retry, it must be decided how count_tx and count_rx reset, hold, or wrap.'
  a_V_CC_10_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && core_count_tx == 3 |=> core_count_tx == 0);

  // Plan V-CC-10. Corner cases CC-10.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, NACK.
  // Intent: 'Open: after advancing count_tx or count_rx through values 0, 1, 2, and 3 (values 0..3, structure: count_tx and count_rx, 2 bits) across CONTROLIN_*, ADDRESS_*, DATA0_*, and DATA1_* phases and stepping past value 3 or entering a NACK retry, it must be decided how count_tx and count_rx reset, hold, or wrap.'
  a_V_CC_10_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && core_count_rx == 3 |=> core_count_rx == 0);

  // Plan V-CC-11. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SCL, SDA.
  // Intent: 'Open: after programming DATA_CONFIG_REG[13:2] to extreme values 0, 1, or 4095 (12''hFFF) and initiating TX and RX transfers, it must be decided whether divisor 0 is valid and what SCL timing and count_send_data/count_receive_data behavior each extreme must produce.'
  a_V_CC_11_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd1,12'd4095} && tx_bits && core_count_send_data == divisor |=> $changed(core_state_tx));

  // Plan V-CC-11. Corner cases CC-11.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SCL, SDA.
  // Intent: 'Open: after programming DATA_CONFIG_REG[13:2] to extreme values 0, 1, or 4095 (12''hFFF) and initiating TX and RX transfers, it must be decided whether divisor 0 is valid and what SCL timing and count_send_data/count_receive_data behavior each extreme must produce.'
  a_V_CC_11_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd1,12'd4095} && rx_bits && core_count_receive_data == divisor |=> $changed(core_state_rx));

  // Plan V-CC-12. Corner cases CC-12.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_FIFO_TX.f_empty.
  // Intent: 'Open: after programming TIMEOUT_TX to extreme values 0, 1, 4095, or 16383 (14''h3FFF) and entering TX mode with a non-empty DUT_FIFO_TX, it must be decided whether transfer start is immediate, delayed, or blocked for each extreme value.'
  a_V_CC_12_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_pending && !tx_active && core_TIMEOUT_TX inside {14'd0,14'd1,14'd4095,14'd16383} |=> tx_start == $past(timeout_count < core_TIMEOUT_TX));

  // Plan V-CC-13. Corner cases CC-13.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PWDATA, PRDATA, PREADY, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: When back-to-back APB transfers execute with no idle cycle between them (consecutive 0x0000_0000 writes, consecutive 0x0000_0004 reads, or mixed 0x0000_0008 -> 0x0000_000C -> 0x0000_0000 -> 0x0000_0004 sequences), PREADY asserts in each access phase, only the matching strobe (DUT_APB.WR_ENA or DUT_APB.RD_ENA) or register update occurs on PCLK, and every transfer completes with no loss or duplication.
  a_V_CC_13_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> PREADY && TX_WRITE_ENA == tx_addr && RX_RD_EN == rx_addr);

  // Plan V-CC-14. Corner cases CC-14.
  // Referenced plan signals: DUT_FIFO_TX.f_empty, DUT_FIFO_TX.counter, DUT_FIFO_TX.data_out, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_timeout, SDA, SCL.
  // Intent: After queuing two or more 32-bit entries into DUT_FIFO_TX in TX mode, when the first transfer finishes its final response phase and asserts DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_FIFO_TX remains non-empty and state_tx eventually initiates and completes transmission of the second entry in order with neither entry lost nor duplicated.
  a_V_CC_14_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_counter > 1 |=> (!tx_f_empty and strong(tx_phases ##[0:$] tx_pop_valid)));

  // Plan V-CC-15. Corner cases CC-15.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, SDA, SCL.
  // Intent: 'Open: in RX mode, after a first 32-bit I2C frame completes STOP/IDLE and a second 32-bit frame arrives immediately with no idle gap, it must be decided how state_rx delimits and captures back-to-back frames without losing or overwriting the first assembled fifo_rx_data_in word.'
  a_V_CC_15_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && core_state_rx == STOP) ##1 (mode == 1 && rx_active && core_state_rx != STOP) |-> s_eventually rx_push_valid);

  // Plan V-CC-16. Corner cases CC-16.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PWDATA, PREADY, DUT_APB.WR_ENA, DUT_FIFO_TX.counter, DUT_FIFO_TX.data_out, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL.
  // Intent: While DUT_I2C_INTERNAL_RX_TX.state_tx is actively serializing an earlier TX word on SDA and SCL, issuing an accepted APB write to 0x0000_0000 (while DUT_FIFO_TX is not full) asserts DUT_APB.WR_ENA, increments DUT_FIFO_TX.counter on the next clock edge without corrupting DUT_FIFO_TX.data_out for the active transfer, and the newly pushed word is eventually transmitted in order.
  // Interpretation: Checks enqueue and head stability. Progress is separately checked in V-E2E-1 and V-E2E-4.
  a_V_CC_16_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && accepted && tx_addr && !tx_f_full |=> tx_counter == $past(tx_counter) + 4'd1 && $stable(tx_data_out));

  // Plan V-CC-17. Corner cases CC-17.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.ERROR.
  // Intent: 'Open: while a TX or RX transfer is active, when the remote I2C device repeatedly NACKs on SDA during response states or holds SCL LOW (clock stretching), it must be decided whether TX supports slave clock stretching, whether a maximum NACK retry limit applies, and whether repeated NACK aborts or raises ERROR.'
  // Interpretation: No-error observation and clock-stretch policy candidate. Retry limit and external drive intent are open.
  a_V_CC_17_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && core_RESPONSE) ##[1:$] (mode == 2 && tx_ack && core_RESPONSE) |-> !core_ERROR);

  // Plan V-CC-17. Corner cases CC-17.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.ERROR.
  // Intent: 'Open: while a TX or RX transfer is active, when the remote I2C device repeatedly NACKs on SDA during response states or holds SCL LOW (clock stretching), it must be decided whether TX supports slave clock stretching, whether a maximum NACK retry limit applies, and whether repeated NACK aborts or raises ERROR.'
  // Interpretation: No-error observation and clock-stretch policy candidate. Retry limit and external drive intent are open.
  a_V_CC_17_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && !SCL |=> $stable(core_state_tx));

  // Plan V-CC-18. Corner cases CC-18.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: 'Open: when an APB transfer targets an unimplemented address outside {0x0000_0000, 0x0000_0004, 0x0000_0008, 0x0000_000C} or an unsupported PWRITE direction (read from 0x0/0x8/0xC or write to 0x4), it must be decided what PREADY and PSLVERR must drive and that no FIFO strobe or register modification occurs.'
  // Interpretation: Checks the non-destructive fragment. RTL returns PREADY for reads at 0x8 and 0xc. Expected PREADY/PSLVERR policy is open.
  a_V_CC_18_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal |-> !TX_WRITE_ENA && !RX_RD_EN);

  // Plan V-CC-18. Corner cases CC-18.
  // Referenced plan signals: PSELx, PENABLE, PWRITE, PADDR, PREADY, PSLVERR, DUT_APB.WR_ENA, DUT_APB.RD_ENA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: 'Open: when an APB transfer targets an unimplemented address outside {0x0000_0000, 0x0000_0004, 0x0000_0008, 0x0000_000C} or an unsupported PWRITE direction (read from 0x0/0x8/0xC or write to 0x4), it must be decided what PREADY and PSLVERR must drive and that no FIFO strobe or register modification occurs.'
  // Interpretation: Checks the non-destructive fragment. RTL returns PREADY for reads at 0x8 and 0xc. Expected PREADY/PSLVERR policy is open.
  a_V_CC_18_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal |=> $stable({REGISTER_CONFIG,TIMEOUT_CONFIG}));

  // Plan V-CC-19. Corner cases CC-19.
  // Referenced plan signals: PADDR, PWRITE, PSELx, PENABLE, PREADY, DUT_APB.RD_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_APB.WR_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: When APB writes at 0x0000_0000 are interleaved with active TX serialization, DUT_FIFO_TX maintains independent wr_ptr and rd_ptr progression without corrupting TX reads; when APB reads at 0x0000_0004 are interleaved with active RX reception on SDA/SCL, DUT_FIFO_RX maintains independent rd_ptr progression (normal RX fifo_rx_wr_en assertion needs confirmation).
  a_V_CC_19_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_push_valid |=> tx_wr_ptr == $past(tx_wr_ptr) + 4'd1);

  // Plan V-CC-19. Corner cases CC-19.
  // Referenced plan signals: PADDR, PWRITE, PSELx, PENABLE, PREADY, DUT_APB.RD_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, DUT_APB.WR_ENA, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.state_tx.
  // Intent: When APB writes at 0x0000_0000 are interleaved with active TX serialization, DUT_FIFO_TX maintains independent wr_ptr and rd_ptr progression without corrupting TX reads; when APB reads at 0x0000_0004 are interleaved with active RX reception on SDA/SCL, DUT_FIFO_RX maintains independent rd_ptr progression (normal RX fifo_rx_wr_en assertion needs confirmation).
  a_V_CC_19_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_bits && rx_pop_valid |=> rx_rd_ptr == $past(rx_rd_ptr) + 4'd1);

  // Plan V-CC-20. Corner cases CC-20.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL, SDA_ENABLE, SCL_ENABLE, PSLVERR.
  // Intent: 'Open: while a TX or RX serial transfer is actively in progress, when an APB write to 0x0000_0008 changes DATA_CONFIG_REG[1:0] (TX to idle, TX to RX, RX to TX, or active TX/RX to error mode 2''b11), it must be decided whether the active transfer aborts immediately or finishes at STOP and what SDA, SCL, SDA_ENABLE, SCL_ENABLE, and PSLVERR must do.'
  // Interpretation: Checks configuration and error propagation. Active frame abort/finish policy is open.
  a_V_CC_20_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && mode != PWDATA[1:0] |=> mode == $past(PWDATA[1:0]) && PSLVERR == (mode == 3));

  // Plan V-CC-21. Corner cases CC-21.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_timeout.
  // Intent: 'Open: while a TX/RX serial transfer or TX IDLE timeout count is in progress, when an APB write to 0x0000_0008 modifies DATA_CONFIG_REG[13:2] or to 0x0000_000C modifies TIMEOUT_TX, it must be decided whether the new divisor or timeout takes effect immediately (including if the counter already exceeds the new value) or on the next phase/transfer.'
  a_V_CC_21_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) |=> divisor == $past(PWDATA[13:2]));

  // Plan V-CC-21. Corner cases CC-21.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.count_timeout.
  // Intent: 'Open: while a TX/RX serial transfer or TX IDLE timeout count is in progress, when an APB write to 0x0000_0008 modifies DATA_CONFIG_REG[13:2] or to 0x0000_000C modifies TIMEOUT_TX, it must be decided whether the new divisor or timeout takes effect immediately (including if the counter already exceeds the new value) or on the next phase/transfer.'
  a_V_CC_21_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write && !tx_active |=> core_TIMEOUT_TX == $past(PWDATA[13:0]));

  // Plan V-CC-22. Corner cases CC-22.
  // Referenced plan signals: PRESETn, RESET_N, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, INT_TX, SDA_ENABLE, SCL_ENABLE, SDA, SCL, IDLE.
  // Intent: While a TX transfer is mid-way through START, CONTROLIN_*, ADDRESS_*, DATA0_*, DATA1_*, NACK, or STOP with non-empty DUT_FIFO_TX, asserting PRESETn=0 resets APB config/timeout registers, clears DUT_FIFO_TX wr_ptr, rd_ptr, and counter to 0 (asserting INT_TX), and returns state_tx to IDLE; after PRESETn deasserts, reprogramming 0x0000_0008 and 0x0000_000C and writing 0x0000_0000 runs a normal TX transfer (exact numeric reset values need confirmation).
  // Interpretation: Checks sampled reset state. Restart is separately exercised by COV-30.
  a_V_CC_22_1: assert property (@(posedge PCLK)
    (PRESETn && tx_active && tx_pending) ##1 !PRESETn |=> reset_ok && fifo_tx_reset_ok);

  // Plan V-CC-23. Corner cases CC-23.
  // Referenced plan signals: PRESETn, RESET_N, PSELx, PENABLE, PREADY, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_rx, INT_RX, PSLVERR, IDLE.
  // Intent: While an RX transfer is mid-way through an active phase or an APB access phase (PSELx=1, PENABLE=1) is active, asserting PRESETn=0 resets APB config/timeout registers, clears DUT_FIFO_RX wr_ptr, rd_ptr, and counter to 0 (asserting INT_RX), and returns state_rx to IDLE; after PRESETn deasserts, normal APB and RX/TX operation resumes cleanly (exact reset values and active-APB behavior need confirmation).
  // Interpretation: Checks sampled reset state. Restart is separately exercised by COV-31.
  a_V_CC_23_1: assert property (@(posedge PCLK)
    (PRESETn && (rx_active || access_phase)) ##1 !PRESETn |=> reset_ok && fifo_rx_reset_ok);

  // Plan V-CC-24. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: 'Open: when wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX (APB 0x0000_0000 write simultaneous with fifo_tx_rd_en) or in DUT_FIFO_RX (fifo_rx_wr_en simultaneous with APB 0x0000_0004 read) at counter==0, counter in 1..14, or counter==15, it must be decided whether both operations execute with counter unchanged and both pointers advancing, and what happens at the empty and full boundaries.'
  // Interpretation: Includes occupancy-consistency candidates at both boundaries. RTL holds the counter whenever both raw strobes are high.
  a_V_CC_24_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en |=> $stable(tx_counter));

  // Plan V-CC-24. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: 'Open: when wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX (APB 0x0000_0000 write simultaneous with fifo_tx_rd_en) or in DUT_FIFO_RX (fifo_rx_wr_en simultaneous with APB 0x0000_0004 read) at counter==0, counter in 1..14, or counter==15, it must be decided whether both operations execute with counter unchanged and both pointers advancing, and what happens at the empty and full boundaries.'
  // Interpretation: Includes occupancy-consistency candidates at both boundaries. RTL holds the counter whenever both raw strobes are high.
  a_V_CC_24_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en |=> $stable(rx_counter));

  // Plan V-CC-24. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: 'Open: when wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX (APB 0x0000_0000 write simultaneous with fifo_tx_rd_en) or in DUT_FIFO_RX (fifo_rx_wr_en simultaneous with APB 0x0000_0004 read) at counter==0, counter in 1..14, or counter==15, it must be decided whether both operations execute with counter unchanged and both pointers advancing, and what happens at the empty and full boundaries.'
  // Interpretation: Includes occupancy-consistency candidates at both boundaries. RTL holds the counter whenever both raw strobes are high.
  a_V_CC_24_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_empty |=> !tx_f_empty);

  // Plan V-CC-24. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: 'Open: when wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX (APB 0x0000_0000 write simultaneous with fifo_tx_rd_en) or in DUT_FIFO_RX (fifo_rx_wr_en simultaneous with APB 0x0000_0004 read) at counter==0, counter in 1..14, or counter==15, it must be decided whether both operations execute with counter unchanged and both pointers advancing, and what happens at the empty and full boundaries.'
  // Interpretation: Includes occupancy-consistency candidates at both boundaries. RTL holds the counter whenever both raw strobes are high.
  a_V_CC_24_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_empty |=> !rx_f_empty);

  // Plan V-CC-24. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: 'Open: when wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX (APB 0x0000_0000 write simultaneous with fifo_tx_rd_en) or in DUT_FIFO_RX (fifo_rx_wr_en simultaneous with APB 0x0000_0004 read) at counter==0, counter in 1..14, or counter==15, it must be decided whether both operations execute with counter unchanged and both pointers advancing, and what happens at the empty and full boundaries.'
  // Interpretation: Includes occupancy-consistency candidates at both boundaries. RTL holds the counter whenever both raw strobes are high.
  a_V_CC_24_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en && tx_f_full |=> !tx_f_full);

  // Plan V-CC-24. Corner cases CC-24.
  // Referenced plan signals: DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: 'Open: when wr_en=1 and rd_en=1 are asserted on the exact same PCLK edge in DUT_FIFO_TX (APB 0x0000_0000 write simultaneous with fifo_tx_rd_en) or in DUT_FIFO_RX (fifo_rx_wr_en simultaneous with APB 0x0000_0004 read) at counter==0, counter in 1..14, or counter==15, it must be decided whether both operations execute with counter unchanged and both pointers advancing, and what happens at the empty and full boundaries.'
  // Interpretation: Includes occupancy-consistency candidates at both boundaries. RTL holds the counter whenever both raw strobes are high.
  a_V_CC_24_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en && rx_f_full |=> !rx_f_full);

  // Plan V-CC-25. Corner cases CC-25.
  // Referenced plan signals: PCLK, PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx, PSLVERR.
  // Intent: 'Open: when an accepted APB write to 0x0000_0008 changing mode (including to 2''b11 error mode) completes on the exact same PCLK edge that TX asserts fifo_tx_rd_en or count_timeout reaches its TIMEOUT_TX threshold, it must be decided which event takes priority and how state_tx, fifo_tx_rd_en, and PSLVERR resolve.'
  a_V_CC_25_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] != mode && (tx_rd_en || rx_wr_en) |=> mode == $past(PWDATA[1:0]));

  // Plan V-CC-26. Corner cases CC-26.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.ERROR, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx.
  // Intent: After an APB write to 0x0000_0008 sets DATA_CONFIG_REG[1:0]=2'b11 so that DUT_I2C_INTERNAL_RX_TX.ERROR and PSLVERR assert high, a subsequent APB write to 0x0000_0008 setting DATA_CONFIG_REG[1:0] to 2'b00, 2'b10, or 2'b01 clears ERROR and PSLVERR and allows normal TX or RX operation to proceed without reset (recovery without reset needs confirmation).
  a_V_CC_26_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && mode == 3 && PWDATA[1:0] != 3 |=> !PSLVERR && !core_ERROR);

  // Plan V-CC-27. Corner cases CC-27.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.fifo_tx_rd_en, NACK, STOP.
  // Intent: During an active TX transfer, after a NACK is driven on SDA during a CONTROLIN_*, ADDRESS_*, DATA0_*, or DATA1_* response phase so that DUT_I2C_INTERNAL_RX_TX.RESPONSE captures NACK and state_tx enters the NACK retry path, providing ACK on the retry allows the transfer to complete through STOP, assert fifo_tx_rd_en once, and proceed to a subsequent normal TX transfer.
  a_V_CC_27_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_response_complete && core_RESPONSE) ##1 (core_state_tx == NACK) |-> strong((tx_ack && !core_RESPONSE)[->1] ##[1:$] tx_pop_valid));

  // Plan V-CC-28. Corner cases CC-28.
  // Referenced plan signals: SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en, delay, NACK, STOP, IDLE.
  // Intent: During an active RX transfer, after a NACK occurs in an RX response phase so that DUT_I2C_INTERNAL_RX_TX.state_rx branches through delay or NACK handling to STOP/IDLE, a subsequent normal RX transfer executes cleanly (whether partial RX data is discarded or pushed on NACK needs confirmation).
  a_V_CC_28_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_response_complete && core_RESPONSE) ##1 (core_state_rx inside {NACK,DELAY_BYTES}) |-> strong((core_state_rx inside {STOP,IDLE})[->1] ##[1:$] rx_phases));

  // Plan V-CC-29. Corner cases CC-29.
  // Referenced plan signals: DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_empty, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, IDLE.
  // Intent: 'Open: in TX mode IDLE while count_timeout approaches and reaches TIMEOUT_TX, when DUT_FIFO_TX transitions from empty to non-empty before, at, or after the timeout threshold, it must be decided whether count_timeout resets, delays transfer start, or blocks transfer start.'
  a_V_CC_29_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && $rose(tx_pending) |=> tx_start == $past(timeout_count < core_TIMEOUT_TX));

  // Plan V-CC-30. Corner cases CC-30.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, PREADY, PSLVERR, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: When an accepted APB write to 0x0000_0008 or 0x0000_000C has non-zero upper bits in PWDATA[31:14], PWDATA[13:0] is captured cleanly into DUT_APB.INTERNAL_I2C_REGISTER_CONFIG or DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT respectively (whether non-zero PWDATA[31:14] is ignored or flagged needs confirmation).
  a_V_CC_30_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && |PWDATA[31:14] |=> REGISTER_CONFIG == $past(PWDATA[13:0]));

  // Plan V-CC-30. Corner cases CC-30.
  // Referenced plan signals: PADDR, PWRITE, PWDATA, PREADY, PSLVERR, DUT_APB.INTERNAL_I2C_REGISTER_CONFIG, DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT.
  // Intent: When an accepted APB write to 0x0000_0008 or 0x0000_000C has non-zero upper bits in PWDATA[31:14], PWDATA[13:0] is captured cleanly into DUT_APB.INTERNAL_I2C_REGISTER_CONFIG or DUT_APB.INTERNAL_I2C_REGISTER_TIMEOUT respectively (whether non-zero PWDATA[31:14] is ignored or flagged needs confirmation).
  a_V_CC_30_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write && |PWDATA[31:14] |=> TIMEOUT_CONFIG == $past(PWDATA[13:0]));
