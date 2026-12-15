  // V-FIFO-1 / P241 / no MM tag
  // Source §5.3, §6.2
  // Corner case IDs none
  // Signals TX_F_EMPTY, RX_F_EMPTY, DUT_FIFO_TX.f_empty, DUT_FIFO_TX.counter, DUT_FIFO_RX.f_empty, DUT_FIFO_RX.counter
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, f_empty (TX_F_EMPTY / RX_F_EMPTY) is 1 in the same cycle if and only if counter == 4'd0.
  a_V_FIFO_1_P241: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty == (tx_counter == 0) && rx_f_empty == (rx_counter == 0));

  // V-FIFO-2 / P255 / no MM tag
  // Source §5.3, §8
  // Corner case IDs none
  // Signals TX_F_FULL, RX_F_FULL, DUT_FIFO_TX.f_full, DUT_FIFO_TX.counter, DUT_FIFO_RX.f_full, DUT_FIFO_RX.counter
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, f_full (TX_F_FULL / RX_F_FULL) is 1 in the same cycle if and only if counter == 4'd15.
  a_V_FIFO_2_P255: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_full == (tx_counter == 15) && rx_f_full == (rx_counter == 15));

  // V-FIFO-3 / P209 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_F_FULL, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.mem, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a write-only operation occurs (wr_en=1, rd_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_full=0, the entry data_in is stored at mem[wr_ptr], wr_ptr increments by 1 modulo 16, and counter increments by 1 on posedge PCLK; when f_full=1, wr_ptr and stored entries are not overwritten.
  a_V_FIFO_3_P209: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_push_valid && !tx_rd_en |=> tx_wr_ptr == $past(tx_wr_ptr) + 4'd1 && tx_counter == $past(tx_counter) + 4'd1 && tx_mem[{$past(tx_wr_ptr),5'b0} +: 32] == $past(tx_data_in));

  // V-FIFO-3 / P209 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_F_FULL, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.mem, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a write-only operation occurs (wr_en=1, rd_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_full=0, the entry data_in is stored at mem[wr_ptr], wr_ptr increments by 1 modulo 16, and counter increments by 1 on posedge PCLK; when f_full=1, wr_ptr and stored entries are not overwritten.
  a_V_FIFO_3_P209_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && !tx_rd_en && tx_f_full |=> $stable({tx_wr_ptr,tx_mem,tx_counter}));

  // V-FIFO-3 / P209 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_F_FULL, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.mem, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a write-only operation occurs (wr_en=1, rd_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_full=0, the entry data_in is stored at mem[wr_ptr], wr_ptr increments by 1 modulo 16, and counter increments by 1 on posedge PCLK; when f_full=1, wr_ptr and stored entries are not overwritten.
  a_V_FIFO_3_P209_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_push_valid && !rx_rd_en |=> rx_wr_ptr == $past(rx_wr_ptr) + 4'd1 && rx_counter == $past(rx_counter) + 4'd1 && rx_mem[{$past(rx_wr_ptr),5'b0} +: 32] == $past(rx_data_in));

  // V-FIFO-3 / P209 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_DATA_IN, TX_F_FULL, DUT_FIFO_TX.mem, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_DATA_IN, RX_F_FULL, DUT_FIFO_RX.mem, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a write-only operation occurs (wr_en=1, rd_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_full=0, the entry data_in is stored at mem[wr_ptr], wr_ptr increments by 1 modulo 16, and counter increments by 1 on posedge PCLK; when f_full=1, wr_ptr and stored entries are not overwritten.
  a_V_FIFO_3_P209_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && !rx_rd_en && rx_f_full |=> $stable({rx_wr_ptr,rx_mem,rx_counter}));

  // V-FIFO-4 / P242 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a read-only operation occurs (rd_en=1, wr_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_empty=0, rd_ptr increments by 1 modulo 16 and counter decrements by 1 on posedge PCLK; when f_empty=1, rd_ptr and counter do not underflow.
  a_V_FIFO_4_P242: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid && !tx_wr_en |=> tx_rd_ptr == $past(tx_rd_ptr) + 4'd1 && tx_counter == $past(tx_counter) - 4'd1);

  // V-FIFO-4 / P242 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a read-only operation occurs (rd_en=1, wr_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_empty=0, rd_ptr increments by 1 modulo 16 and counter decrements by 1 on posedge PCLK; when f_empty=1, rd_ptr and counter do not underflow.
  a_V_FIFO_4_P242_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_rd_en && !tx_wr_en && tx_f_empty |=> $stable({tx_rd_ptr,tx_counter}));

  // V-FIFO-4 / P242 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a read-only operation occurs (rd_en=1, wr_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_empty=0, rd_ptr increments by 1 modulo 16 and counter decrements by 1 on posedge PCLK; when f_empty=1, rd_ptr and counter do not underflow.
  a_V_FIFO_4_P242_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid && !rx_wr_en |=> rx_rd_ptr == $past(rx_rd_ptr) + 4'd1 && rx_counter == $past(rx_counter) - 4'd1);

  // V-FIFO-4 / P242 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PCLK, PRESETn, TX_WRITE_ENA, TX_RD_EN, TX_F_EMPTY, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.counter, RX_WRITE_ENA, RX_RD_EN, RX_F_EMPTY, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.counter
  // Intent When PRESETn=1 and a read-only operation occurs (rd_en=1, wr_en=0) on DUT_FIFO_TX or DUT_FIFO_RX while f_empty=0, rd_ptr increments by 1 modulo 16 and counter decrements by 1 on posedge PCLK; when f_empty=1, rd_ptr and counter do not underflow.
  a_V_FIFO_4_P242_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_rd_en && !rx_wr_en && rx_f_empty |=> $stable({rx_rd_ptr,rx_counter}));

  // V-FIFO-5 / P229 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_OUT, DUT_FIFO_TX.data_out, DUT_FIFO_TX.mem, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.wr_ptr, DUT_FIFO_RX.data_out, DUT_FIFO_RX.mem, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, data_out (TX_DATA_OUT / RX_DATA_OUT) equals mem[rd_ptr] in the same cycle, and every word written when not full is read out unchanged in strict FIFO order without loss or duplication.
  a_V_FIFO_5_P229: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_data_out == tx_mem[{tx_rd_ptr,5'b0} +: 32] && rx_data_out == rx_mem[{rx_rd_ptr,5'b0} +: 32]);

  // V-FIFO-5 / P229 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_OUT, DUT_FIFO_TX.data_out, DUT_FIFO_TX.mem, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.wr_ptr, DUT_FIFO_RX.data_out, DUT_FIFO_RX.mem, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, data_out (TX_DATA_OUT / RX_DATA_OUT) equals mem[rd_ptr] in the same cycle, and every word written when not full is read out unchanged in strict FIFO order without loss or duplication.
  a_V_FIFO_5_P229_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_pop_valid |-> tx_ordered);

  // V-FIFO-5 / P229 / no MM tag
  // Source §5.3, §6.2, FIFO Queue Semantics
  // Corner case IDs none
  // Signals TX_DATA_OUT, RX_DATA_OUT, DUT_FIFO_TX.data_out, DUT_FIFO_TX.mem, DUT_FIFO_TX.rd_ptr, DUT_FIFO_TX.wr_ptr, DUT_FIFO_RX.data_out, DUT_FIFO_RX.mem, DUT_FIFO_RX.rd_ptr, DUT_FIFO_RX.wr_ptr
  // Intent In both DUT_FIFO_TX and DUT_FIFO_RX, data_out (TX_DATA_OUT / RX_DATA_OUT) equals mem[rd_ptr] in the same cycle, and every word written when not full is read out unchanged in strict FIFO order without loss or duplication.
  a_V_FIFO_5_P229_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_pop_valid |-> rx_ordered);

  // V-FIFO-6 / P694 / no MM tag
  // Source §5.3, FIFO Queue Semantics
  // Corner case IDs none
  // Signals PRESETn, DUT_FIFO_TX.counter, DUT_FIFO_TX.wr_ptr, DUT_FIFO_TX.rd_ptr, DUT_FIFO_RX.counter, DUT_FIFO_RX.wr_ptr, DUT_FIFO_RX.rd_ptr
  // Intent After reset in both DUT_FIFO_TX and DUT_FIFO_RX, counter never exceeds its full limit (15) and always equals (wr_ptr - rd_ptr) modulo 16.
  a_V_FIFO_6_P694: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == tx_distance && rx_counter == rx_distance);
