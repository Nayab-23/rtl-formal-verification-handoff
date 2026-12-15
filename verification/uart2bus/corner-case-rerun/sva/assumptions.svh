  // Plan ENV-2. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Active-high reset is asserted (1) at the start of the proof to initialize uart_parser, then deasserts to 0 and remains 0 for the remainder of the trace.
  // Interpretation: Initial reset assumption. Optional startup-only restriction. Enable only outside reset-reassertion scenarios.
  m_ENV_2_1: assume property (@(posedge clock)
    first_sample |-> reset);

  // Plan ENV-2. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Active-high reset is asserted (1) at the start of the proof to initialize uart_parser, then deasserts to 0 and remains 0 for the remainder of the trace.
  // Interpretation: Initial reset assumption. Optional startup-only restriction. Enable only outside reset-reassertion scenarios.
  m_ENV_2_2: assume property (@(posedge clock)
    first_sample |-> s_eventually !reset);

  // Plan ENV-2. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Active-high reset is asserted (1) at the start of the proof to initialize uart_parser, then deasserts to 0 and remains 0 for the remainder of the trace.
  // Interpretation: Initial reset assumption. Optional startup-only restriction. Enable only outside reset-reassertion scenarios.
  m_ENV_2_3: assume property (@(posedge clock)
    ONE_RESET && !reset |=> !reset);

  // Plan ENV-4. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While reset is asserted tx_busy is 0; while reset is deasserted, if tx_busy is 0 and new_tx_data is 0 on a clock edge then tx_busy remains 0 on the next clock edge, and if new_tx_data is 1 while tx_busy is 0 then tx_busy asserts to 1 from the next clock edge and remains 1 for at least one clock cycle before it may deassert to 0.
  m_ENV_4_1: assume property (@(posedge clock)
    TX_AGENT && reset |-> !tx_busy);

  // Plan ENV-4. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While reset is asserted tx_busy is 0; while reset is deasserted, if tx_busy is 0 and new_tx_data is 0 on a clock edge then tx_busy remains 0 on the next clock edge, and if new_tx_data is 1 while tx_busy is 0 then tx_busy asserts to 1 from the next clock edge and remains 1 for at least one clock cycle before it may deassert to 0.
  m_ENV_4_2: assume property (@(posedge clock) disable iff (reset)
    TX_AGENT && !tx_busy |=> tx_busy == $past(new_tx_data));

  // Plan ENV-5. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Whenever int_req is asserted while reset is deasserted, int_gnt is eventually asserted.
  m_ENV_5_1: assume property (@(posedge clock) disable iff (reset)
    FAIR_GRANT && int_req |-> s_eventually int_gnt);

  // Plan ENV-6. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Whenever tx_busy is asserted while reset is deasserted, tx_busy eventually deasserts to 0.
  m_ENV_6_1: assume property (@(posedge clock) disable iff (reset)
    FAIR_TX && tx_busy |-> s_eventually !tx_busy);

  // Plan ENV-8. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: int_gnt is tied continuously high (1) for the entire proof run in the immediate-grant configuration.
  m_ENV_8_1: assume property (@(posedge clock)
    IMMEDIATE_GRANT |-> int_gnt);

  // Plan ENV-9. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: new_rx_data is asserted for at most one clock cycle per received byte and is never asserted in two consecutive clock cycles.
  m_ENV_9_1: assume property (@(posedge clock) disable iff (reset)
    BYTE_PULSES && new_rx_data |=> !new_rx_data);

  // Plan ENV-10. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: new_rx_data is not asserted while int_req is asserted and int_gnt is deasserted, so each pending bus read or write request is granted before the next received byte arrives.
  m_ENV_10_1: assume property (@(posedge clock) disable iff (reset)
    SERIAL_COMMANDS && stalled |-> !new_rx_data);

  // Plan ENV-11. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: new_rx_data is not asserted while tx_busy or new_tx_data is asserted, nor between receiving Byte 5 (length) of a binary READ command and the deassertion of tx_busy after its final data or 0x5A ACK byte.
  m_ENV_11_1: assume property (@(posedge clock) disable iff (reset)
    SERIAL_TX && (tx_busy || new_tx_data || (binary && reading && read_flow && !complete)) |-> !new_rx_data);

  // Plan ENV-12. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: On Byte 2 of a binary command (the first rx_data byte received with new_rx_data after 0x00 in IDLE), command type bits [5:4] are restricted to 00 (NOP), 01 (READ), or 10 (WRITE) and unused bits [7:6] and [3:2] are 0.
  m_ENV_12_1: assume property (@(posedge clock) disable iff (reset)
    DEFINED_BINARY && options |-> valid_options);

  // Plan ENV-14. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: For auto-increment-enabled binary READ or WRITE commands (Byte 2 bit [1] = 0), the received 16-bit starting address {Byte 3, Byte 4} and transfer length N (N = 256 when Byte 5 = 0, else Byte 5) on rx_data with new_rx_data satisfy {Byte 3, Byte 4} + (N - 1) <= 0xFFFF.
  m_ENV_14_1: assume property (@(posedge clock) disable iff (reset)
    NO_WRAP && length_byte && !hold_address |-> !overflow_address);
