  // Plan V-FIFO-1. Corner cases none.
  // Referenced plan signals: RESET_N, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.data_in, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty.
  // Intent: 'In DUT_FIFO_TX while RESET_N=0, a write-only operation (wr_en=1, rd_en=0) when f_full=0 stores data_in at mem[wr_ptr], increments wr_ptr by 1 (values 0..15, structure: DUT_FIFO_TX.wr_ptr, 4 bits), and increments counter by 1 on the next clock edge; a read-only operation (wr_en=0, rd_en=1) when f_empty=0 increments rd_ptr by 1 and decrements counter by 1 on the next clock edge.'
  a_V_FIFO_1_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && !tx_rd_en |=> tx_wr_ptr == $past(tx_wr_ptr) + 4'd1 && tx_counter == $past(tx_counter) + 4'd1 && tx_mem[{$past(tx_wr_ptr),5'b0} +: 32] == $past(tx_data_in));

  // Plan V-FIFO-1. Corner cases none.
  // Referenced plan signals: RESET_N, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.data_in, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_TX.f_empty.
  // Intent: 'In DUT_FIFO_TX while RESET_N=0, a write-only operation (wr_en=1, rd_en=0) when f_full=0 stores data_in at mem[wr_ptr], increments wr_ptr by 1 (values 0..15, structure: DUT_FIFO_TX.wr_ptr, 4 bits), and increments counter by 1 on the next clock edge; a read-only operation (wr_en=0, rd_en=1) when f_empty=0 increments rd_ptr by 1 and decrements counter by 1 on the next clock edge.'
  a_V_FIFO_1_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && !tx_wr_en |=> tx_rd_ptr == $past(tx_rd_ptr) + 4'd1 && tx_counter == $past(tx_counter) - 4'd1);

  // Plan V-FIFO-2. Corner cases none.
  // Referenced plan signals: RESET_N, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.data_in, DUT_FIFO_RX.mem, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.f_empty.
  // Intent: 'In DUT_FIFO_RX while RESET_N=0, a write-only operation (wr_en=1, rd_en=0) when f_full=0 stores data_in at mem[wr_ptr], increments wr_ptr by 1 (values 0..15, structure: DUT_FIFO_RX.wr_ptr, 4 bits), and increments counter by 1 on the next clock edge; a read-only operation (wr_en=0, rd_en=1) when f_empty=0 increments rd_ptr by 1 and decrements counter by 1 on the next clock edge.'
  a_V_FIFO_2_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && !rx_rd_en |=> rx_wr_ptr == $past(rx_wr_ptr) + 4'd1 && rx_counter == $past(rx_counter) + 4'd1 && rx_mem[{$past(rx_wr_ptr),5'b0} +: 32] == $past(rx_data_in));

  // Plan V-FIFO-2. Corner cases none.
  // Referenced plan signals: RESET_N, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.data_in, DUT_FIFO_RX.mem, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.f_empty.
  // Intent: 'In DUT_FIFO_RX while RESET_N=0, a write-only operation (wr_en=1, rd_en=0) when f_full=0 stores data_in at mem[wr_ptr], increments wr_ptr by 1 (values 0..15, structure: DUT_FIFO_RX.wr_ptr, 4 bits), and increments counter by 1 on the next clock edge; a read-only operation (wr_en=0, rd_en=1) when f_empty=0 increments rd_ptr by 1 and decrements counter by 1 on the next clock edge.'
  a_V_FIFO_2_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && !rx_wr_en |=> rx_rd_ptr == $past(rx_rd_ptr) + 4'd1 && rx_counter == $past(rx_counter) - 4'd1);

  // Plan V-FIFO-3. Corner cases none.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.data_out, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.mem, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.data_out, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.mem.
  // Intent: In both DUT_FIFO_TX and DUT_FIFO_RX, f_empty is high if and only if counter==0 (low at counter==1 and all higher occupancy values), and data_out reflects mem[rd_ptr] at the current read pointer.
  a_V_FIFO_3_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty == (tx_counter == 0) && rx_f_empty == (rx_counter == 0) && tx_data_out == tx_mem[{tx_rd_ptr,5'b0} +: 32] && rx_data_out == rx_mem[{rx_rd_ptr,5'b0} +: 32]);

  // Plan V-FIFO-4. Corner cases none.
  // Referenced plan signals: DUT_FIFO_TX.counter, DUT_FIFO_TX.f_full, DUT_FIFO_RX.counter, DUT_FIFO_RX.f_full.
  // Intent: 'In both DUT_FIFO_TX and DUT_FIFO_RX, f_full is asserted high at counter==15 and is low at counter==14 and all lower values (values 0..15, structure: counter, 4 bits; 16 entries, structure: mem); usable depth of 15 vs 16 entries is provisional.'
  a_V_FIFO_4_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full == (tx_counter == 15) && rx_f_full == (rx_counter == 15));

  // Plan V-FIFO-5. Corner cases none.
  // Referenced plan signals: RESET_N, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter.
  // Intent: In both DUT_FIFO_TX and DUT_FIFO_RX while RESET_N=0, when wr_en=0 and rd_en=0, wr_ptr, rd_ptr, and counter remain unchanged on the next clock edge.
  a_V_FIFO_5_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en |=> $stable({tx_wr_ptr,tx_rd_ptr,tx_counter}));

  // Plan V-FIFO-5. Corner cases none.
  // Referenced plan signals: RESET_N, DUT_FIFO_TX.wr_en, DUT_FIFO_TX.rd_en, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, DUT_FIFO_RX.wr_en, DUT_FIFO_RX.rd_en, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter.
  // Intent: In both DUT_FIFO_TX and DUT_FIFO_RX while RESET_N=0, when wr_en=0 and rd_en=0, wr_ptr, rd_ptr, and counter remain unchanged on the next clock edge.
  a_V_FIFO_5_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en |=> $stable({rx_wr_ptr,rx_rd_ptr,rx_counter}));

  // Plan V-FIFO-6. Corner cases none.
  // Referenced plan signals: DUT_FIFO_TX.f_empty, DUT_FIFO_TX.f_full, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.f_full.
  // Intent: In both DUT_FIFO_TX and DUT_FIFO_RX, f_empty and f_full are never simultaneously high in the same cycle.
  a_V_FIFO_6_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(tx_f_empty && tx_f_full) && !(rx_f_empty && rx_f_full));

  // Plan V-FIFO-7. Corner cases none.
  // Referenced plan signals: DUT_FIFO_TX.f_full, w_full, TX_F_FULL, DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_full, DUT_FIFO_RX.f_full, RX_F_FULL, DUT_I2C_INTERNAL_RX_TX.fifo_rx_f_full.
  // Intent: 'Open: whether DUT_FIFO_TX.f_full (w_full) must be connected to DUT_I2C_INTERNAL_RX_TX.fifo_tx_f_full (TX_F_FULL) in top-level i2c and how module_i2c must use fifo_tx_f_full and fifo_rx_f_full must be decided.'
  // Interpretation: Uses actual top-level connectivity, including the connected TX full net.
  a_V_FIFO_7_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_tx_full == tx_f_full && core_fifo_rx_f_full == rx_f_full);
