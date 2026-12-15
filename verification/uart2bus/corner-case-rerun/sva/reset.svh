  // Plan V-RST-1. Corner cases none.
  // Referenced plan signals: reset, main_sm, tx_sm, bin_byte_count, int_req, int_read, int_write, new_tx_data.
  // Intent: When asynchronous active-high reset is asserted, uart_parser initializes parser state (main_sm, tx_sm), the binary length counter (bin_byte_count), and handshake control outputs (int_req, int_read, int_write, new_tx_data) without waiting for a clock edge.
  // Interpretation: Clock-sampled check verifies the post-reset state. Asynchronous timing between clocks requires a second event or simulation check.
  a_V_RST_1_1: assert property (@(posedge clock)
    reset |=> reset_ok);

  // Plan V-RST-2. Corner cases none.
  // Referenced plan signals: reset, int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, tx_data, main_sm, tx_sm, addr_param, data_param, bin_byte_count, read_req, write_req.
  // Intent: 'Open: exact asynchronous reset values for all top-level outputs (int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, tx_data) and internal registers/state machines (main_sm, tx_sm, addr_param, data_param, bin_byte_count, read_req, write_req) must be decided.'
  a_V_RST_2_1: assert property (@(posedge clock)
    reset |=> reset_ok && {int_address,int_wr_data,tx_data,addr_param,data_param,read_req,write_req,read_done,read_data_s} == '0);

  // Plan V-RST-3. Corner cases none.
  // Referenced plan signals: clock, main_sm, tx_sm, int_req, int_read, int_write, new_tx_data.
  // Intent: 'Open: active clock edge (rising edge or falling edge of clock) on which all synchronous logic in uart_parser updates must be confirmed.'
  a_V_RST_3_1: assert property (@(posedge clock)
    $fell(reset) |-> reset_ok);
