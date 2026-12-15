  // V-CC-1 / P90 / MM-24
  // Source §3.1, §5.3, §8; CC-1
  // Corner case IDs CC-1
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PSLVERR, TX_WRITE_ENA, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.wr_ptr
  // Intent 'Open: after 15 accepted APB writes to 0x0000_0000 fill DUT_FIFO_TX to counter==4''d15 (TX_F_FULL==1) while TX is idle, decide required behavior when one additional APB write to 0x0000_0000 arrives (stall via PREADY=0, signal PSLVERR=1, or drop write without corrupting stored entries).'
  // DEPENDS ON open Vplan wording
  a_V_CC_1_P90: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && access_phase && tx_addr && !tx_rd_en |-> !PREADY || PSLVERR);

  // V-CC-1 / P90 / MM-24
  // Source §3.1, §5.3, §8; CC-1
  // Corner case IDs CC-1
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PSLVERR, TX_WRITE_ENA, TX_F_FULL, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.wr_ptr
  // Intent 'Open: after 15 accepted APB writes to 0x0000_0000 fill DUT_FIFO_TX to counter==4''d15 (TX_F_FULL==1) while TX is idle, decide required behavior when one additional APB write to 0x0000_0000 arrives (stall via PREADY=0, signal PSLVERR=1, or drop write without corrupting stored entries).'
  // DEPENDS ON open Vplan wording
  a_V_CC_1_P90_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_wr_en && !tx_rd_en |=> $stable({tx_counter,tx_wr_ptr,tx_mem}));

  // V-CC-2 / P50 / no MM tag
  // Source §4.3, §4.5, §5.3; CC-2
  // Corner case IDs CC-2
  // Signals DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, TX_F_EMPTY, INT_TX, TX_RD_EN, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, REGISTER_CONFIG, IDLE
  // Intent Starting with DUT_FIFO_TX empty (counter==4'd0, TX_F_EMPTY==1, INT_TX==1), when TX mode (DATA_CONFIG_REG[1:0]==2'b10) is programmed via APB 0x8, state_tx must remain in IDLE, TX_RD_EN must remain 0, and INT_TX must stay 1 until an APB write to 0x0 pushes data.
  a_V_CC_2_P50: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 2 && tx_f_empty |=> (!tx_active && !TX_RD_EN && INT_TX) until tx_push_valid);

  // V-CC-3 / P51 / no MM tag
  // Source §4.3, §5.3; CC-3
  // Corner case IDs CC-3
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, TX_F_FULL, TX_F_EMPTY, INT_TX
  // Intent Starting from empty (counter==4'd0, TX_F_EMPTY==1, INT_TX==1), after pushing 14 words via APB 0x0 TX_F_FULL must still be 0, and on the 15th push (counter==4'd15) TX_F_FULL must assert; draining all 15 words via TX mode must deassert TX_F_FULL at counter==4'd14, keep TX_F_EMPTY==0 at counter==4'd1, and assert TX_F_EMPTY and INT_TX at counter==4'd0 with all 15 words transferred in order.
  // DEPENDS ON open Vplan wording
  a_V_CC_3_P51: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 14 && tx_push_valid && !tx_rd_en |=> tx_f_full && tx_counter == 15);

  // V-CC-3 / P51 / no MM tag
  // Source §4.3, §5.3; CC-3
  // Corner case IDs CC-3
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, TX_F_FULL, TX_F_EMPTY, INT_TX
  // Intent Starting from empty (counter==4'd0, TX_F_EMPTY==1, INT_TX==1), after pushing 14 words via APB 0x0 TX_F_FULL must still be 0, and on the 15th push (counter==4'd15) TX_F_FULL must assert; draining all 15 words via TX mode must deassert TX_F_FULL at counter==4'd14, keep TX_F_EMPTY==0 at counter==4'd1, and assert TX_F_EMPTY and INT_TX at counter==4'd0 with all 15 words transferred in order.
  // DEPENDS ON open Vplan wording
  a_V_CC_3_P51_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full && tx_pop_valid && !tx_wr_en |=> !tx_f_full && tx_counter == 14);

  // V-CC-3 / P51 / no MM tag
  // Source §4.3, §5.3; CC-3
  // Corner case IDs CC-3
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty, TX_F_FULL, TX_F_EMPTY, INT_TX
  // Intent Starting from empty (counter==4'd0, TX_F_EMPTY==1, INT_TX==1), after pushing 14 words via APB 0x0 TX_F_FULL must still be 0, and on the 15th push (counter==4'd15) TX_F_FULL must assert; draining all 15 words via TX mode must deassert TX_F_FULL at counter==4'd14, keep TX_F_EMPTY==0 at counter==4'd1, and assert TX_F_EMPTY and INT_TX at counter==4'd0 with all 15 words transferred in order.
  // DEPENDS ON open Vplan wording
  a_V_CC_3_P51_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && tx_pop_valid && !tx_wr_en |=> tx_f_empty && INT_TX);

  // V-CC-4 / P38 / no MM tag
  // Source §3.1, §5.3; CC-4
  // Corner case IDs CC-4
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PRDATA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.rd_ptr, INT_RX
  // Intent 'Open: when DUT_FIFO_RX is empty (counter==4''d0, RX_F_EMPTY==1, INT_RX==1) and an APB read is issued at 0x0000_0004, decide whether PREADY must wait, PSLVERR must assert, or defined data must be returned without underflowing rd_ptr or counter.'
  // DEPENDS ON open Vplan wording
  a_V_CC_4_P38: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && access_phase && rx_addr |-> !PREADY || PSLVERR);

  // V-CC-4 / P38 / no MM tag
  // Source §3.1, §5.3; CC-4
  // Corner case IDs CC-4
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PRDATA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.rd_ptr, INT_RX
  // Intent 'Open: when DUT_FIFO_RX is empty (counter==4''d0, RX_F_EMPTY==1, INT_RX==1) and an APB read is issued at 0x0000_0004, decide whether PREADY must wait, PSLVERR must assert, or defined data must be returned without underflowing rd_ptr or counter.'
  // DEPENDS ON open Vplan wording
  a_V_CC_4_P38_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && rx_rd_en && !rx_wr_en |=> $stable({rx_rd_ptr,rx_counter}));

  // V-CC-5 / P259 / no MM tag
  // Source §4.4, §5.3, §8; CC-5
  // Corner case IDs CC-5
  // Signals DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, RX_F_FULL, RX_WRITE_ENA, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.fifo_rx_wr_en
  // Intent 'Open: after DUT_FIFO_RX reaches full (counter==4''d15, RX_F_FULL==1) and an I2C frame arrives on SDA/SCL in RX mode, decide whether RX must hold off/NACK or drop the incoming word without corrupting existing RX FIFO entries.'
  // DEPENDS ON open Vplan wording
  a_V_CC_5_P259: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_full && mode == 1 && bus_start && !rx_rd_en |=> !RX_WRITE_ENA && $stable({rx_mem,rx_wr_ptr,rx_counter}));

  // V-CC-6 / P230 / no MM tag
  // Source §5.3, FIFO Queue Semantics; CC-6
  // Corner case IDs CC-6
  // Signals DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, TX_DATA_OUT, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, RX_DATA_OUT
  // Intent After more than 16 accepted writes and reads on DUT_FIFO_TX or DUT_FIFO_RX so 4-bit wr_ptr and rd_ptr wrap from 4'd15 to 4'd0, occupancy counter and full/empty flags must remain exact across the wrap boundary and every entry must read out unchanged in strict FIFO order.
  a_V_CC_6_P230: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && tx_wr_ptr == 15 |=> tx_wr_ptr == 0 && tx_counter == tx_distance);

  // V-CC-6 / P230 / no MM tag
  // Source §5.3, FIFO Queue Semantics; CC-6
  // Corner case IDs CC-6
  // Signals DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, TX_DATA_OUT, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, RX_DATA_OUT
  // Intent After more than 16 accepted writes and reads on DUT_FIFO_TX or DUT_FIFO_RX so 4-bit wr_ptr and rd_ptr wrap from 4'd15 to 4'd0, occupancy counter and full/empty flags must remain exact across the wrap boundary and every entry must read out unchanged in strict FIFO order.
  a_V_CC_6_P230_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_rd_ptr == 15 |-> tx_ordered ##1 (tx_rd_ptr == 0 && tx_counter == tx_distance));

  // V-CC-6 / P230 / no MM tag
  // Source §5.3, FIFO Queue Semantics; CC-6
  // Corner case IDs CC-6
  // Signals DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, TX_DATA_OUT, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, RX_DATA_OUT
  // Intent After more than 16 accepted writes and reads on DUT_FIFO_TX or DUT_FIFO_RX so 4-bit wr_ptr and rd_ptr wrap from 4'd15 to 4'd0, occupancy counter and full/empty flags must remain exact across the wrap boundary and every entry must read out unchanged in strict FIFO order.
  a_V_CC_6_P230_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && rx_wr_ptr == 15 |=> rx_wr_ptr == 0 && rx_counter == rx_distance);

  // V-CC-6 / P230 / no MM tag
  // Source §5.3, FIFO Queue Semantics; CC-6
  // Corner case IDs CC-6
  // Signals DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.mem, TX_DATA_OUT, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.mem, RX_DATA_OUT
  // Intent After more than 16 accepted writes and reads on DUT_FIFO_TX or DUT_FIFO_RX so 4-bit wr_ptr and rd_ptr wrap from 4'd15 to 4'd0, occupancy counter and full/empty flags must remain exact across the wrap boundary and every entry must read out unchanged in strict FIFO order.
  a_V_CC_6_P230_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && rx_rd_ptr == 15 |-> rx_ordered ##1 (rx_rd_ptr == 0 && rx_counter == rx_distance));

  // V-CC-7 / P312 / no MM tag
  // Source §4.1, §4.5, §6.3; CC-7
  // Corner case IDs CC-7
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL, IDLE
  // Intent 'Open: after programming TIMEOUT_TX >= 14''d4095 via APB 0x0000_000C while state_tx==IDLE with SDA==0 and SCL==0 and letting 12-bit count_timeout reach 12''d4095, decide how the timeout counter must represent and enforce full 14-bit TIMEOUT_TX thresholds without wrapping to 0.'
  // DEPENDS ON open Vplan wording
  a_V_CC_7_P312: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG >= 4096 && core_count_timeout == 4095 |=> timeout_count == 4096);

  // V-CC-8 / P5 / no MM tag
  // Source §4.1, §5.4; CC-8
  // Corner case IDs CC-8
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.SDA_OUT
  // Intent 'Open: after programming DATA_CONFIG_REG[13:2] to small values (0, 1, 2, 3) or large values (>=1366, >=2048, 4095) via APB 0x0000_0008 and starting a TX or RX transfer, decide the legal divisor range and required behavior to prevent subtraction underflow and multiplication overflow.'
  // DEPENDS ON open Vplan wording
  a_V_CC_8_P5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd1,12'd2,12'd3,12'd1366,12'd2048,12'd4095} && tx_bits && core_count_send_data == divisor |=> $changed(core_state_tx));

  // V-CC-9 / P619 / MM-3
  // Source §4.3, §4.4, §5.4; CC-9
  // Corner case IDs CC-9
  // Signals DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, STOP, IDLE
  // Intent During a complete 32-bit transfer in TX mode (and in RX mode) with ACK on every byte, count_tx (and count_rx respectively) must step strictly through 2'd0 (CONTROLIN), 2'd1 (ADDRESS), 2'd2 (DATA0), 2'd3 (DATA1), and wrap cleanly to 2'd0 before STOP and IDLE.
  // DEPENDS ON open Vplan wording
  a_V_CC_9_P619: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && !core_RESPONSE |=> core_count_tx == ($past(core_count_tx) + 2'd1));

  // V-CC-9 / P619 / MM-3
  // Source §4.3, §4.4, §5.4; CC-9
  // Corner case IDs CC-9
  // Signals DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, STOP, IDLE
  // Intent During a complete 32-bit transfer in TX mode (and in RX mode) with ACK on every byte, count_tx (and count_rx respectively) must step strictly through 2'd0 (CONTROLIN), 2'd1 (ADDRESS), 2'd2 (DATA0), 2'd3 (DATA1), and wrap cleanly to 2'd0 before STOP and IDLE.
  // DEPENDS ON open Vplan wording
  a_V_CC_9_P619_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && !core_RESPONSE |=> core_count_rx == ($past(core_count_rx) + 2'd1));

  // V-CC-10 / P452 / no MM tag
  // Source §4.1, §4.5; CC-10
  // Corner case IDs CC-10
  // Signals TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.TIMEOUT_TX, DUT_I2C_INTERNAL_RX_TX.count_timeout, DUT_I2C_INTERNAL_RX_TX.state_tx
  // Intent 'Open: after programming TIMEOUT_TX to 14''d0 (minimum/reset), 14''d1, 14''d4095, or 14''d16383 (maximum) via APB 0x0000_000C and enabling TX mode with non-empty TX FIFO, decide whether TIMEOUT_TX==0 must allow or block TX start and how extreme thresholds behave.'
  // DEPENDS ON open Vplan wording
  a_V_CC_10_P452: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && TIMEOUT_CONFIG inside {14'd0,14'd1,14'd4095,14'd16383} |=> tx_start == $past(timeout_count < TIMEOUT_CONFIG));

  // V-CC-11 / P144 / no MM tag
  // Source §4.1, §5.4; CC-11
  // Corner case IDs CC-11
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL
  // Intent 'Open: after programming timing divisor DATA_CONFIG_REG[13:2] to 12''d0 (minimum) or 12''d4095 (maximum) in TX or RX mode, decide whether both extremes are supported and must produce valid serial timing without stalling SCL/sampling or overflowing NACK timing.'
  // DEPENDS ON open Vplan wording
  a_V_CC_11_P144: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd4095} && tx_bits && core_count_send_data == divisor |=> $changed(core_state_tx));

  // V-CC-11 / P144 / no MM tag
  // Source §4.1, §5.4; CC-11
  // Corner case IDs CC-11
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.DATA_CONFIG_REG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, SDA, SCL
  // Intent 'Open: after programming timing divisor DATA_CONFIG_REG[13:2] to 12''d0 (minimum) or 12''d4095 (maximum) in TX or RX mode, decide whether both extremes are supported and must produce valid serial timing without stalling SCL/sampling or overflowing NACK timing.'
  // DEPENDS ON open Vplan wording
  a_V_CC_11_P144_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    divisor inside {12'd0,12'd4095} && rx_bits && core_count_receive_data == divisor |=> $changed(core_state_rx));

  // V-CC-12 / P72 / no MM tag
  // Source §3.1, §4.1, §5.2; CC-12
  // Corner case IDs CC-12
  // Signals PSELx, PENABLE, PWRITE, PADDR, PWDATA, PRDATA, PREADY, TX_WRITE_ENA, RX_RD_EN, REGISTER_CONFIG, TIMEOUT_CONFIG
  // Intent When back-to-back APB transfers execute with zero idle cycles between them (write 0x8, write 0xC, consecutive writes to 0x0, followed by read 0x4), each transfer asserts PREADY=1 in its Access phase and performs its exact register update or FIFO push/pop without losing or merging any access.
  a_V_CC_12_P72: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> PREADY && (TX_WRITE_ENA == tx_addr) && (RX_RD_EN == rx_addr));

  // V-CC-13 / P314 / no MM tag
  // Source §4.3; CC-13
  // Corner case IDs CC-13
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, TX_RD_EN, TX_F_EMPTY, TX_DATA_OUT, DUT_FIFO_TX.rd_ptr, SDA, SCL, STOP, IDLE, START
  // Intent After pushing two or more 32-bit words into DUT_FIFO_TX and enabling TX mode with non-blocking timeout, once word 1 completes RESPONSE_DATA1_1 (asserting TX_RD_EN) and transitions STOP->IDLE, the TX FSM must start word 2 from IDLE->START using the next TX_DATA_OUT entry with clean bus idle-to-START transition.
  a_V_CC_13_P314: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && tx_counter > 1 |-> strong(tx_stop[->1] ##[1:$] (!tx_active && !tx_f_empty) ##[1:$] (tx_start && tx_ordered) ##[0:$] bus_start));

  // V-CC-14 / P214 / no MM tag
  // Source §4.2, §4.4; CC-14
  // Corner case IDs CC-14
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, RX_DATA_IN, RX_WRITE_ENA, SDA, SCL, STOP, IDLE, START
  // Intent When two consecutive 32-bit I2C frames arrive on SDA and SCL in RX mode with minimal idle interval between STOP of frame 1 and START of frame 2, state_rx must cleanly re-enter START with reset count_rx and count_receive_data and deliver both assembled words to DUT_FIFO_RX in order.
  a_V_CC_14_P214: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && bus_stop && !rx_f_full) ##1 (mode == 1 && bus_start) |-> strong((core_state_rx == START && core_count_rx == 0 && core_count_receive_data == 0)[->1] ##[1:$] rx_push_valid));

  // V-CC-15 / P93 / no MM tag
  // Source §4.2, §5.3; CC-15
  // Corner case IDs CC-15
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, TX_WRITE_ENA, TIMEOUT_CONFIG, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE
  // Intent While state_tx is busy serializing an earlier TX FIFO word (state_tx != IDLE), accepted APB writes to 0x0000_0000 (while TX_F_FULL==0) and 0x0000_000C must assert PREADY=1, push new entries into DUT_FIFO_TX, and update TIMEOUT_CONFIG without corrupting the active TX frame.
  // DEPENDS ON open Vplan wording
  a_V_CC_15_P93: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && access_phase && tx_addr && !tx_f_full |-> PREADY && TX_WRITE_ENA);

  // V-CC-15 / P93 / no MM tag
  // Source §4.2, §5.3; CC-15
  // Corner case IDs CC-15
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, TX_WRITE_ENA, TIMEOUT_CONFIG, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE
  // Intent While state_tx is busy serializing an earlier TX FIFO word (state_tx != IDLE), accepted APB writes to 0x0000_0000 (while TX_F_FULL==0) and 0x0000_000C must assert PREADY=1, push new entries into DUT_FIFO_TX, and update TIMEOUT_CONFIG without corrupting the active TX frame.
  // DEPENDS ON open Vplan wording
  a_V_CC_15_P93_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_bits && tx_push_valid && !tx_rd_en |=> tx_counter == $past(tx_counter) + 4'd1 && $stable(tx_data_out));

  // V-CC-15 / P93 / no MM tag
  // Source §4.2, §5.3; CC-15
  // Corner case IDs CC-15
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, TX_WRITE_ENA, TIMEOUT_CONFIG, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, IDLE
  // Intent While state_tx is busy serializing an earlier TX FIFO word (state_tx != IDLE), accepted APB writes to 0x0000_0000 (while TX_F_FULL==0) and 0x0000_000C must assert PREADY=1, push new entries into DUT_FIFO_TX, and update TIMEOUT_CONFIG without corrupting the active TX frame.
  // DEPENDS ON open Vplan wording
  a_V_CC_15_P93_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && timeout_write |=> TIMEOUT_CONFIG == $past(PWDATA[13:0]));

  // V-CC-16 / P73 / no MM tag
  // Source §3.1, §4.1, §8; CC-16
  // Corner case IDs CC-16
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PSLVERR, PRDATA, TX_WRITE_ENA, RX_RD_EN
  // Intent 'Open: when an APB transfer accesses an unimplemented address (outside 0x0, 0x4, 0x8, 0xC) or an unsupported direction (read of 0x0, 0x8, or 0xC; write to 0x4), decide whether the APB slave must assert PREADY=1 with PSLVERR=1, complete silently, or stall with PREADY=0.'
  // DEPENDS ON open Vplan wording
  a_V_CC_16_P73: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal |-> !TX_WRITE_ENA && !RX_RD_EN);

  // V-CC-16 / P73 / no MM tag
  // Source §3.1, §4.1, §8; CC-16
  // Corner case IDs CC-16
  // Signals PADDR, PWRITE, PSELx, PENABLE, PREADY, PSLVERR, PRDATA, TX_WRITE_ENA, RX_RD_EN
  // Intent 'Open: when an APB transfer accesses an unimplemented address (outside 0x0, 0x4, 0x8, 0xC) or an unsupported direction (read of 0x0, 0x8, or 0xC; write to 0x4), decide whether the APB slave must assert PREADY=1 with PSLVERR=1, complete silently, or stall with PREADY=0.'
  // DEPENDS ON open Vplan wording
  a_V_CC_16_P73_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal |=> $stable({REGISTER_CONFIG,TIMEOUT_CONFIG}));

  // V-CC-17 / P366 / no MM tag
  // Source §4.3, §4.5; CC-17
  // Corner case IDs CC-17
  // Signals DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.SDA_OUT, SDA, IDLE
  // Intent 'Open: while TX mode is enabled with non-empty TX FIFO and TX start is blocked in IDLE because count_timeout >= TIMEOUT_TX, decide required bus-quiescence behavior (keeping SDA_OUT idle and count_send_data cleared while blocked) and recovery condition.'
  // DEPENDS ON open Vplan wording
  a_V_CC_17_P366: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && tx_pending && timeout_count >= TIMEOUT_CONFIG |=> !tx_active && tx_sda && core_count_send_data == 0);

  // V-CC-18 / P75 / no MM tag
  // Source §4.2, §5.1, §5.3; CC-18
  // Corner case IDs CC-18
  // Signals PADDR, PWRITE, PSELx, PENABLE, PRDATA, PWDATA, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_FIFO_TX.counter, DUT_FIFO_RX.counter
  // Intent When APB writes to 0x0000_0000 and APB reads from 0x0000_0004 are interleaved concurrently with an active TX or RX serial frame, both FIFOs maintain accurate occupancy counts and data integrity without disturbing the active serial transfer.
  a_V_CC_18_P75: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_active && tx_wr_en |=> tx_counter == tx_distance);

  // V-CC-18 / P75 / no MM tag
  // Source §4.2, §5.1, §5.3; CC-18
  // Corner case IDs CC-18
  // Signals PADDR, PWRITE, PSELx, PENABLE, PRDATA, PWDATA, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_FIFO_TX.counter, DUT_FIFO_RX.counter
  // Intent When APB writes to 0x0000_0000 and APB reads from 0x0000_0004 are interleaved concurrently with an active TX or RX serial frame, both FIFOs maintain accurate occupancy counts and data integrity without disturbing the active serial transfer.
  a_V_CC_18_P75_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_active && rx_rd_en |=> rx_counter == rx_distance);

  // V-CC-19 / P146 / no MM tag
  // Source §4.4, §5.4; CC-19
  // Corner case IDs CC-19
  // Signals DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, REGISTER_CONFIG
  // Intent After a TX operation leaves RESPONSE==1 (following a TX NACK) or count_tx!=2'd0, switching to RX mode and receiving a 4-byte I2C frame must evaluate RX acknowledge and advance count_rx from 0 through 3 independently of prior TX state.
  a_V_CC_19_P146: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && SCL && (core_count_tx != 0 || core_RESPONSE != SDA) |=> core_RESPONSE == $past(SDA));

  // V-CC-20 / P113 / no MM tag
  // Source §4.1, §4.3, §4.4, §4.5; CC-20
  // Corner case IDs CC-20
  // Signals PADDR, PWRITE, PWDATA, REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, SDA, SCL, PSLVERR, TX_RD_EN
  // Intent 'Open: when software writes APB 0x0000_0008 to change DATA_CONFIG_REG[1:0] (TX->IDLE, TX->RX, TX->ERROR, RX->IDLE, or RX->TX) while state_tx or state_rx is mid-transfer, decide whether the ongoing frame must finish cleanly, abort cleanly, or block mode switch without glitching SDA/SCL or spuriously asserting TX_RD_EN.'
  // DEPENDS ON open Vplan wording
  a_V_CC_20_P113: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && PWDATA[1:0] != mode |=> $stable(mode) until (!tx_active && !rx_active));

  // V-CC-21 / P148 / no MM tag
  // Source §4.1, §4.3, §5.4; CC-21
  // Corner case IDs CC-21
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RESPONSE_DATA1_1
  // Intent 'Open: when software writes APB 0x0000_0008 to lower DATA_CONFIG_REG[13:2] below the current count_send_data or count_receive_data while TX or RX is mid-state (especially in RESPONSE_DATA1_1), decide whether divisor changes must be deferred to frame boundaries or guarded so TX_RD_EN cannot fire twice for one frame.'
  // DEPENDS ON open Vplan wording
  // Deferring a smaller live divisor until a frame boundary is an open candidate; the separate pop check guards a frame pop marker.
  a_V_CC_21_P148: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && (tx_active || rx_active) && PWDATA[13:2] < divisor && (PWDATA[13:2] < core_count_send_data || PWDATA[13:2] < core_count_receive_data) |=> $stable(divisor) until (!tx_active && !rx_active));

  // V-CC-21 / P148 / no MM tag
  // Source §4.1, §4.3, §5.4; CC-21
  // Corner case IDs CC-21
  // Signals REGISTER_CONFIG, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, TX_RD_EN, RESPONSE_DATA1_1
  // Intent 'Open: when software writes APB 0x0000_0008 to lower DATA_CONFIG_REG[13:2] below the current count_send_data or count_receive_data while TX or RX is mid-state (especially in RESPONSE_DATA1_1), decide whether divisor changes must be deferred to frame boundaries or guarded so TX_RD_EN cannot fire twice for one frame.'
  // DEPENDS ON open Vplan wording
  // Deferring a smaller live divisor until a frame boundary is an open candidate; the separate pop check guards a frame pop marker.
  a_V_CC_21_P148_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RD_EN |-> tx_frame_open);

  // V-CC-22 / P52 / no MM tag
  // Source §4.6, §7; CC-22
  // Corner case IDs CC-22
  // Signals PCLK, PRESETn, RESET_N, REGISTER_CONFIG, TIMEOUT_CONFIG, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, TX_RD_EN, INT_TX, IDLE
  // Intent When PRESETn=0 is asserted in the middle of an active TX transfer (START, data bit, RESPONSE_*, NACK, or STOP) with non-empty DUT_FIFO_TX, on posedge PCLK config/timeout registers clear, DUT_FIFO_TX resets (counter==0, INT_TX==1), state_tx returns to IDLE, and TX_RD_EN deasserts; after PRESETn=1 and reprogramming, a fresh TX transfer completes normally.
  // DEPENDS ON open Vplan wording
  // Checks the reset effects. Reprogramming and restart are exercised by COV-31.
  a_V_CC_22_P52: assert property (@(posedge PCLK)
    (PRESETn && tx_active && tx_pending) ##1 !PRESETn |=> reset_ok && fifo_tx_reset_ok && !TX_RD_EN);

  // V-CC-23 / P39 / no MM tag
  // Source §4.6, §7; CC-23
  // Corner case IDs CC-23
  // Signals PCLK, PRESETn, RESET_N, PSELx, PENABLE, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_rx, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, INT_RX, IDLE
  // Intent When PRESETn=0 is asserted in the middle of an active RX transfer or active APB Access phase (PSELx=1, PENABLE=1), on posedge PCLK DUT_FIFO_RX resets (counter==0, INT_RX==1), state_rx returns to IDLE, and RX control state including fifo_rx_data_in resets cleanly so a subsequent RX transfer operates cleanly.
  // DEPENDS ON open Vplan wording
  // Checks reset effects. COV-32 exercises recovery.
  a_V_CC_23_P39: assert property (@(posedge PCLK)
    (PRESETn && (rx_active || access_phase)) ##1 !PRESETn |=> reset_ok && fifo_rx_reset_ok && !RX_WRITE_ENA);

  // V-CC-23 / P39 / no MM tag
  // Source §4.6, §7; CC-23
  // Corner case IDs CC-23
  // Signals PCLK, PRESETn, RESET_N, PSELx, PENABLE, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_I2C_INTERNAL_RX_TX.state_rx, RX_DATA_IN, DUT_I2C_INTERNAL_RX_TX.fifo_rx_data_in, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, INT_RX, IDLE
  // Intent When PRESETn=0 is asserted in the middle of an active RX transfer or active APB Access phase (PSELx=1, PENABLE=1), on posedge PCLK DUT_FIFO_RX resets (counter==0, INT_RX==1), state_rx returns to IDLE, and RX control state including fifo_rx_data_in resets cleanly so a subsequent RX transfer operates cleanly.
  // DEPENDS ON open Vplan wording
  // Checks reset effects. COV-32 exercises recovery.
  a_V_CC_23_P39_2: assert property (@(posedge PCLK)
    (PRESETn && rx_active) ##1 !PRESETn |=> RX_DATA_IN == 0);

  // V-CC-24 / P528 / no MM tag
  // Source §5.3; CC-24
  // Corner case IDs CC-24
  // Signals TX_WRITE_ENA, TX_RD_EN, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.f_full, TX_F_FULL, DUT_FIFO_TX.w_counter
  // Intent 'Open: when TX_WRITE_ENA==1 (APB write to 0x0) and TX_RD_EN==1 (TX core pop) occur on the same posedge PCLK while DUT_FIFO_TX is partially full (0 < counter < 15) or full (counter==15), decide exact acceptance and counter update behavior so counter stays synchronized with wr_ptr and rd_ptr.'
  // DEPENDS ON open Vplan wording
  a_V_CC_24_P528: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && tx_rd_en |=> tx_counter == tx_distance);

  // V-CC-25 / P244 / no MM tag
  // Source §5.3; CC-25
  // Corner case IDs CC-25
  // Signals RX_WRITE_ENA, RX_RD_EN, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full, RX_F_EMPTY, RX_F_FULL, DUT_FIFO_RX.w_counter
  // Intent 'Open: when RX_WRITE_ENA==1 (RX core push) and RX_RD_EN==1 (APB read at 0x4) occur on the same posedge PCLK while DUT_FIFO_RX is empty (counter==0), partially full, or full (counter==15), decide exact acceptance and counter update behavior without losing entries or desynchronizing pointers.'
  // DEPENDS ON open Vplan wording
  a_V_CC_25_P244: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && rx_rd_en |=> rx_counter == rx_distance);

  // V-CC-26 / P6 / MM-20
  // Source §4.3, §5.4, I2C-bus Specification (UM10204); CC-26
  // Corner case IDs CC-26
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.BR_CLK_O, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.state_tx, DELAY_BYTES, NACK
  // Intent During any TX RESPONSE_* phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, RESPONSE_DATA1_1), if an external slave drives ACK (0) while SCL (BR_CLK_O) is HIGH and then releases SDA to 1 after SCL falls LOW (e.g., at count_send_data == D-1), RESPONSE must hold the HIGH-SCL sample (0) and advance via DELAY_BYTES instead of falsely entering NACK.
  a_V_CC_26_P6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_ack && tx_scl && !SDA) ##1 (tx_ack && !tx_scl && SDA) |=> !core_RESPONSE);

  // V-CC-27 / P114 / no MM tag
  // Source §4.1, §4.5, §8; CC-27
  // Corner case IDs CC-27
  // Signals REGISTER_CONFIG, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, IDLE
  // Intent After programming REGISTER_CONFIG[1:0]=2'b11 (error mode) via APB 0x8, error and PSLVERR must assert immediately and neither TX nor RX may start or sample; after reprogramming to 2'b00 and then 2'b10 (TX) or 2'b01 (RX), error and PSLVERR must deassert and a normal transfer must eventually complete.
  a_V_CC_27_P114: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3 |=> core_ERROR && PSLVERR);

  // V-CC-27 / P114 / no MM tag
  // Source §4.1, §4.5, §8; CC-27
  // Corner case IDs CC-27
  // Signals REGISTER_CONFIG, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, IDLE
  // Intent After programming REGISTER_CONFIG[1:0]=2'b11 (error mode) via APB 0x8, error and PSLVERR must assert immediately and neither TX nor RX may start or sample; after reprogramming to 2'b00 and then 2'b10 (TX) or 2'b01 (RX), error and PSLVERR must deassert and a normal transfer must eventually complete.
  a_V_CC_27_P114_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && !rx_active && !tx_active |=> !rx_active && !tx_active && $stable(core_count_receive_data));

  // V-CC-27 / P114 / no MM tag
  // Source §4.1, §4.5, §8; CC-27
  // Corner case IDs CC-27
  // Signals REGISTER_CONFIG, error, PSLVERR, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, IDLE
  // Intent After programming REGISTER_CONFIG[1:0]=2'b11 (error mode) via APB 0x8, error and PSLVERR must assert immediately and neither TX nor RX may start or sample; after reprogramming to 2'b00 and then 2'b10 (TX) or 2'b01 (RX), error and PSLVERR must deassert and a normal transfer must eventually complete.
  a_V_CC_27_P114_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && mode == 3 && PWDATA[1:0] != 3 |=> !core_ERROR && !PSLVERR);

  // V-CC-28 / P196 / MM-9
  // Source §4.3; CC-28
  // Corner case IDs CC-28
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, TX_RD_EN, NACK, STOP
  // Intent When an external slave sends NACK (SDA=1 while SCL is HIGH) in any TX response state (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1), state_tx must enter NACK without asserting TX_RD_EN, perform a restart and retry the byte indicated by count_tx, and after receiving ACK on retry eventually complete STOP and assert TX_RD_EN exactly once.
  a_V_CC_28_P196: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_response_complete && core_RESPONSE |=> (core_state_tx == NACK && !TX_RD_EN));

  // V-CC-28 / P196 / MM-9
  // Source §4.3; CC-28
  // Corner case IDs CC-28
  // Signals SDA, SCL, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.state_tx, DUT_I2C_INTERNAL_RX_TX.count_tx, DUT_I2C_INTERNAL_RX_TX.count_send_data, DUT_I2C_INTERNAL_RX_TX.count_receive_data, TX_RD_EN, NACK, STOP
  // Intent When an external slave sends NACK (SDA=1 while SCL is HIGH) in any TX response state (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1), state_tx must enter NACK without asserting TX_RD_EN, perform a restart and retry the byte indicated by count_tx, and after receiving ACK on retry eventually complete STOP and assert TX_RD_EN exactly once.
  a_V_CC_28_P196_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_response_complete && core_RESPONSE) ##1 (core_state_tx == NACK) |-> strong(bus_start[->1] ##[1:$] (tx_ack && !core_RESPONSE) ##[1:$] tx_pop_valid));

  // V-CC-30 / P198 / no MM tag
  // Source §4.4; CC-30
  // Corner case IDs CC-30
  // Signals DUT_I2C_INTERNAL_RX_TX.state_rx, DUT_I2C_INTERNAL_RX_TX.RESPONSE, DUT_I2C_INTERNAL_RX_TX.count_rx, DUT_I2C_INTERNAL_RX_TX.count_receive_data, NACK, STOP, IDLE
  // Intent When a NACK condition is evaluated during any RX response phase (RESPONSE_CIN, RESPONSE_ADDRESS, RESPONSE_DATA0_1, or RESPONSE_DATA1_1), state_rx must execute defined NACK handling and cleanly transition to STOP or IDLE with count_receive_data and count_rx cleared so a subsequent RX frame succeeds.
  a_V_CC_30_P198: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_response_complete && core_RESPONSE |-> strong((core_state_rx == NACK)[->1] ##[1:$] ((core_state_rx inside {STOP,IDLE}) && core_count_receive_data == 0 && core_count_rx == 0)));

  // V-CC-32 / P319 / MM-27
  // Source §4.5, §5.4; CC-32
  // Corner case IDs CC-32
  // Signals DUT_I2C_INTERNAL_RX_TX.count_timeout, TIMEOUT_CONFIG, DUT_I2C_INTERNAL_RX_TX.state_tx, SDA, SCL, IDLE
  // Intent 'Open: while state_tx==IDLE with SDA==0, SCL==0, and TIMEOUT_TX in 1..4094, once count_timeout reaches TIMEOUT_TX, decide whether count_timeout must saturate or assert an error rather than resetting to 0 and immediately unblocking TX start.'
  // DEPENDS ON open Vplan wording
  a_V_CC_32_P319: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && !SDA && !SCL && TIMEOUT_CONFIG inside {[14'd1:14'd4094]} && timeout_count == TIMEOUT_CONFIG |=> $stable(core_count_timeout) || PSLVERR);
