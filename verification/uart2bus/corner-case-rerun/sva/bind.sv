`ifdef SVA_UART_SERIAL
bind uart_parser uart2bus_plan_checker #(.DUT_AW(AW), .TX_AGENT(1), .BYTE_PULSES(1), .SERIAL_COMMANDS(1), .SERIAL_TX(1), .DEFINED_BINARY(1), .NO_WRAP(1), .FAIR_GRANT(1), .FAIR_TX(1)) sva_checker (
`else
`ifdef SVA_UART_IMMEDIATE
bind uart_parser uart2bus_plan_checker #(.DUT_AW(AW), .IMMEDIATE_GRANT(1), .TX_AGENT(1), .BYTE_PULSES(1)) sva_checker (
`else
bind uart_parser uart2bus_plan_checker #(.DUT_AW(AW)) sva_checker (
`endif
`endif
  .clock(clock),
  .reset(reset),
  .rx_data(rx_data),
  .new_rx_data(new_rx_data),
  .tx_data(tx_data),
  .new_tx_data(new_tx_data),
  .tx_busy(tx_busy),
  .int_address(int_address),
  .int_wr_data(int_wr_data),
  .int_write(int_write),
  .int_rd_data(int_rd_data),
  .int_read(int_read),
  .int_req(int_req),
  .int_gnt(int_gnt),
  .write_req(write_req),
  .read_req(read_req),
  .main_sm(main_sm),
  .data_in_hex_range(data_in_hex_range),
  .data_param(data_param),
  .addr_param(addr_param),
  .data_nibble(data_nibble),
  .read_done(read_done),
  .read_data_s(read_data_s),
  .tx_sm(tx_sm),
  .bin_byte_count(bin_byte_count),
  .tx_end_p(tx_end_p),
  .bin_last_byte(bin_last_byte),
  .bin_read_op(bin_read_op),
  .bin_write_op(bin_write_op),
  .addr_auto_inc(addr_auto_inc),
  .send_stat_flag(send_stat_flag),
  .s_tx_busy(s_tx_busy),
  .tx_nibble(tx_nibble),
  .tx_char(tx_char),
  .read_op(read_op),
  .write_op(write_op),
  .read_done_s(read_done_s)
);
