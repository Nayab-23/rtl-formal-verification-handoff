  // Plan ENV-2. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Every proof starts with active-low PRESETn asserted LOW (0) across at least one rising PCLK edge long enough to clear APB configuration and timeout registers, TX/RX FIFO pointers and counters, and I2C TX/RX control state before transitioning HIGH (1); PRESETn may be re-asserted LOW later unless restricted by a check precondition.
  m_ENV_2_1: assume property (@(posedge PCLK)
    first_sample |-> !PRESETn);

  // Plan ENV-2. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: Every proof starts with active-low PRESETn asserted LOW (0) across at least one rising PCLK edge long enough to clear APB configuration and timeout registers, TX/RX FIFO pointers and counters, and I2C TX/RX control state before transitioning HIGH (1); PRESETn may be re-asserted LOW later unless restricted by a check precondition.
  m_ENV_2_2: assume property (@(posedge PCLK)
    first_sample |-> s_eventually PRESETn);

  // Plan ENV-3. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: After the initial start-up reset deassertion, PRESETn remains HIGH (1) for the remainder of the checked operation.
  // Interpretation: Optional startup-only profile. Disabled for reset reassertion checks.
  m_ENV_3_1: assume property (@(posedge PCLK)
    ONE_RESET && PRESETn |=> PRESETn);

  // Plan ENV-4. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While PRESETn is HIGH (1), PENABLE is LOW (0) on the first rising PCLK edge after reset deassertion and whenever PSELx is LOW (0); on the rising PCLK edge after a setup phase (PSELx=1 and PENABLE=0), PSELx stays HIGH (1) and PENABLE rises to HIGH (1); and on the rising PCLK edge after a completed access phase (PSELx=1, PENABLE=1, and PREADY=1), PENABLE falls to LOW (0) while PSELx either falls to 0 (idle) or remains 1 (back-to-back setup phase).
  m_ENV_4_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_APB && !PSELx |-> !PENABLE);

  // Plan ENV-4. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While PRESETn is HIGH (1), PENABLE is LOW (0) on the first rising PCLK edge after reset deassertion and whenever PSELx is LOW (0); on the rising PCLK edge after a setup phase (PSELx=1 and PENABLE=0), PSELx stays HIGH (1) and PENABLE rises to HIGH (1); and on the rising PCLK edge after a completed access phase (PSELx=1, PENABLE=1, and PREADY=1), PENABLE falls to LOW (0) while PSELx either falls to 0 (idle) or remains 1 (back-to-back setup phase).
  m_ENV_4_2: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_APB && setup_phase |=> access_phase);

  // Plan ENV-4. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While PRESETn is HIGH (1), PENABLE is LOW (0) on the first rising PCLK edge after reset deassertion and whenever PSELx is LOW (0); on the rising PCLK edge after a setup phase (PSELx=1 and PENABLE=0), PSELx stays HIGH (1) and PENABLE rises to HIGH (1); and on the rising PCLK edge after a completed access phase (PSELx=1, PENABLE=1, and PREADY=1), PENABLE falls to LOW (0) while PSELx either falls to 0 (idle) or remains 1 (back-to-back setup phase).
  m_ENV_4_3: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_APB && accepted |=> !PENABLE);

  // Plan ENV-4. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While PRESETn is HIGH (1), PENABLE is LOW (0) on the first rising PCLK edge after reset deassertion and whenever PSELx is LOW (0); on the rising PCLK edge after a setup phase (PSELx=1 and PENABLE=0), PSELx stays HIGH (1) and PENABLE rises to HIGH (1); and on the rising PCLK edge after a completed access phase (PSELx=1, PENABLE=1, and PREADY=1), PENABLE falls to LOW (0) while PSELx either falls to 0 (idle) or remains 1 (back-to-back setup phase).
  m_ENV_4_4: assume property (@(posedge PCLK)
    LEGAL_APB && $rose(PRESETn) |-> !PENABLE);

  // Plan ENV-5. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While PRESETn is HIGH (1), from an APB setup phase (PSELx=1, PENABLE=0) through the access phase (PSELx=1, PENABLE=1) until PREADY is HIGH (1) on a rising PCLK edge, PSELx, PADDR, PWRITE, and (when PWRITE=1) PWDATA hold their values unchanged, and while PSELx=1, PENABLE=1, and PREADY=0, PENABLE also remains HIGH (1).
  m_ENV_5_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_APB && setup_phase |=> $stable({PADDR,PWRITE,PWDATA}));

  // Plan ENV-5. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While PRESETn is HIGH (1), from an APB setup phase (PSELx=1, PENABLE=0) through the access phase (PSELx=1, PENABLE=1) until PREADY is HIGH (1) on a rising PCLK edge, PSELx, PADDR, PWRITE, and (when PWRITE=1) PWDATA hold their values unchanged, and while PSELx=1, PENABLE=1, and PREADY=0, PENABLE also remains HIGH (1).
  m_ENV_5_2: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_APB && access_phase && !PREADY |=> access_phase && $stable({PADDR,PWRITE,PWDATA}));

  // Plan ENV-11. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: For TX-mode proof runs, software programs 0x0000_0008 with PWDATA[1:0]=2'b10 (TX mode) and issues no further APB writes to 0x0000_0008 or 0x0000_000C while the checked TX transfer sequence is active.
  // Interpretation: Optional precondition on APB writes. Restricts mode but does not force software to program it.
  m_ENV_11_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RUN && cfg_write |-> PWDATA[1:0] == 2);

  // Plan ENV-12. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: For RX-mode proof runs, software programs 0x0000_0008 with PWDATA[1:0]=2'b01 (RX mode) and issues no further APB writes to 0x0000_0008 while the checked RX transfer sequence is active.
  // Interpretation: Optional precondition on APB writes. Restricts mode but does not force software to program it.
  m_ENV_12_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RUN && cfg_write |-> PWDATA[1:0] == 1);

  // Plan ENV-13. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: 'For normal TX and RX functional and completion proof runs (excluding extreme-value corner checks), software programs 0x0000_0008 with a non-zero timing divisor in PWDATA[13:2] (1..4095, structure: count_send_data, count_receive_data, 12 bits) and 0x0000_000C with a timeout value in PWDATA[13:0] that permits TX transfer start progression from IDLE.'
  // Interpretation: Optional nonzero-divisor fragment. Timeout operating interval requires specification clarification.
  m_ENV_13_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    OPERATING_TIMING && cfg_write |-> PWDATA[13:2] != 0);

  // Plan ENV-14. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: 'Whenever PSELx is HIGH (1), (PADDR, PWRITE) selects only one of the four implemented APB operations: write (PWRITE=1) to 0x0000_0000, 0x0000_0008, or 0x0000_000C, or read (PWRITE=0) from 0x0000_0004.'
  m_ENV_14_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    FIFO_ISOLATED && PSELx |-> legal);

  // Plan ENV-17. Corner cases none.
  // Referenced plan signals: see expression and RTL bind.
  // Intent: While INT_RX is HIGH (1, indicating RX FIFO empty), the APB master does not issue an APB read transfer to 0x0000_0004 (PSELx=1, PWRITE=0, PADDR=0x0000_0004).
  m_ENV_17_1: assume property (@(posedge PCLK) disable iff (!PRESETn)
    NO_EMPTY_READ && INT_RX |-> !(PSELx && rx_addr));
