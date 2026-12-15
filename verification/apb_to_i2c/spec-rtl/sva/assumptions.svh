  // ENV-3 / canonical / no MM tag
  // Source §4.6, §7
  // Corner case IDs none
  // Signals see expression and bind
  // Intent After initial reset deassertion completes, PRESETn remains HIGH (1) on every subsequent cycle so active APB, FIFO, TX, and RX operations are not interrupted by a mid-run reset.
  m_ENV_3: assume property (@(posedge PCLK)
    ONE_RESET && PRESETn |=> PRESETn);

  // ENV-4 / canonical / no MM tag
  // Source AMBA APB Protocol Specification, §3, §3.1
  // Corner case IDs none
  // Signals see expression and bind
  // Intent 'While PRESETn is HIGH (1), APB phase transitions obey AMBA APB: on the first cycle after reset or whenever PSELx rises from 0 to 1, PENABLE is 0 (Setup phase); from Setup (PSELx==1 && PENABLE==0) the next cycle is Access (PSELx==1 && PENABLE==1); while in Access with PREADY==0 both PSELx and PENABLE remain 1; and on the cycle after Access completes (PSELx==1 && PENABLE==1 && PREADY==1), PENABLE is 0.'
  m_ENV_4: assume property (@(posedge PCLK) disable iff (!PRESETn)
    APB_AGENT && $rose(PSELx) |-> !PENABLE);

  // ENV-4 / canonical / no MM tag
  // Source AMBA APB Protocol Specification, §3, §3.1
  // Corner case IDs none
  // Signals see expression and bind
  // Intent 'While PRESETn is HIGH (1), APB phase transitions obey AMBA APB: on the first cycle after reset or whenever PSELx rises from 0 to 1, PENABLE is 0 (Setup phase); from Setup (PSELx==1 && PENABLE==0) the next cycle is Access (PSELx==1 && PENABLE==1); while in Access with PREADY==0 both PSELx and PENABLE remain 1; and on the cycle after Access completes (PSELx==1 && PENABLE==1 && PREADY==1), PENABLE is 0.'
  m_ENV_4_2: assume property (@(posedge PCLK) disable iff (!PRESETn)
    APB_AGENT && setup_phase |=> access_phase);

  // ENV-4 / canonical / no MM tag
  // Source AMBA APB Protocol Specification, §3, §3.1
  // Corner case IDs none
  // Signals see expression and bind
  // Intent 'While PRESETn is HIGH (1), APB phase transitions obey AMBA APB: on the first cycle after reset or whenever PSELx rises from 0 to 1, PENABLE is 0 (Setup phase); from Setup (PSELx==1 && PENABLE==0) the next cycle is Access (PSELx==1 && PENABLE==1); while in Access with PREADY==0 both PSELx and PENABLE remain 1; and on the cycle after Access completes (PSELx==1 && PENABLE==1 && PREADY==1), PENABLE is 0.'
  m_ENV_4_3: assume property (@(posedge PCLK) disable iff (!PRESETn)
    APB_AGENT && access_phase && !PREADY |=> access_phase);

  // ENV-4 / canonical / no MM tag
  // Source AMBA APB Protocol Specification, §3, §3.1
  // Corner case IDs none
  // Signals see expression and bind
  // Intent 'While PRESETn is HIGH (1), APB phase transitions obey AMBA APB: on the first cycle after reset or whenever PSELx rises from 0 to 1, PENABLE is 0 (Setup phase); from Setup (PSELx==1 && PENABLE==0) the next cycle is Access (PSELx==1 && PENABLE==1); while in Access with PREADY==0 both PSELx and PENABLE remain 1; and on the cycle after Access completes (PSELx==1 && PENABLE==1 && PREADY==1), PENABLE is 0.'
  m_ENV_4_4: assume property (@(posedge PCLK) disable iff (!PRESETn)
    APB_AGENT && accepted |=> !PENABLE);

  // ENV-4 / canonical / no MM tag
  // Source AMBA APB Protocol Specification, §3, §3.1
  // Corner case IDs none
  // Signals see expression and bind
  // Intent 'While PRESETn is HIGH (1), APB phase transitions obey AMBA APB: on the first cycle after reset or whenever PSELx rises from 0 to 1, PENABLE is 0 (Setup phase); from Setup (PSELx==1 && PENABLE==0) the next cycle is Access (PSELx==1 && PENABLE==1); while in Access with PREADY==0 both PSELx and PENABLE remain 1; and on the cycle after Access completes (PSELx==1 && PENABLE==1 && PREADY==1), PENABLE is 0.'
  m_ENV_4_5: assume property (@(posedge PCLK)
    APB_AGENT && $rose(PRESETn) |-> !PENABLE);

  // ENV-5 / canonical / no MM tag
  // Source AMBA APB Protocol Specification, §3.1
  // Corner case IDs none
  // Signals see expression and bind
  // Intent While PRESETn is HIGH (1), during an APB Setup phase (PSELx==1 && PENABLE==0) and during any Access wait cycle (PSELx==1 && PENABLE==1 && PREADY==0), PADDR and PWRITE hold their values unchanged on the next rising edge of PCLK, and when PWRITE==1 then PWDATA also holds its value unchanged until PREADY==1 completes the transfer.
  m_ENV_5: assume property (@(posedge PCLK) disable iff (!PRESETn)
    APB_AGENT && (setup_phase || (access_phase && !PREADY)) |=> $stable({PADDR,PWRITE}) && (!$past(PWRITE) || $stable(PWDATA)));

  // ENV-6 / canonical / no MM tag
  // Source §3.1, §4.1, §8
  // Corner case IDs none
  // Signals see expression and bind
  // Intent 'Whenever an APB transfer selects this peripheral (PSELx==1), PADDR and PWRITE select only one of the four implemented operations: (PADDR==32''h0000_0000 && PWRITE==1''b1), (PADDR==32''h0000_0004 && PWRITE==1''b0), (PADDR==32''h0000_0008 && PWRITE==1''b1), or (PADDR==32''h0000_000C && PWRITE==1''b1).'
  m_ENV_6: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_OPS && PSELx |-> legal);

  // ENV-7 / canonical / no MM tag
  // Source §4.6
  // Corner case IDs none
  // Signals see expression and bind
  // Intent After reset deassertion, software issues APB writes to 0x0000_0008 (configuration) and 0x0000_000C (timeout) before issuing TX writes to 0x0000_0000 or RX reads from 0x0000_0004, and does not issue an APB write to 0x0000_0008 between an I2C START condition and its corresponding STOP condition on SDA and SCL.
  m_ENV_7: assume property (@(posedge PCLK) disable iff (!PRESETn)
    RUN_INIT && PSELx && (tx_addr || rx_addr) |-> saw_config && saw_timeout);

  // ENV-7 / canonical / no MM tag
  // Source §4.6
  // Corner case IDs none
  // Signals see expression and bind
  // Intent After reset deassertion, software issues APB writes to 0x0000_0008 (configuration) and 0x0000_000C (timeout) before issuing TX writes to 0x0000_0000 or RX reads from 0x0000_0004, and does not issue an APB write to 0x0000_0008 between an I2C START condition and its corresponding STOP condition on SDA and SCL.
  m_ENV_7_2: assume property (@(posedge PCLK) disable iff (!PRESETn)
    RUN_INIT && serial_frame |-> !cfg_write);

  // ENV-8 / canonical / no MM tag
  // Source §4.1, §4.5, §4.6
  // Corner case IDs none
  // Signals see expression and bind
  // Intent When software programs the timeout register via an APB write to 0x0000_000C for normal TX operation, PWDATA[13:0] is driven to a non-zero value so TX start progression is not immediately blocked by a zero timeout threshold.
  m_ENV_8: assume property (@(posedge PCLK) disable iff (!PRESETn)
    NO_ZERO_TIMEOUT && timeout_write |-> |PWDATA[13:0]);

  // ENV-17 / canonical / no MM tag
  // Source §3.1, §4.2, §4.5
  // Corner case IDs none
  // Signals see expression and bind
  // Intent Whenever INT_RX is LOW (0, indicating the RX FIFO is non-empty), the external APB master eventually initiates an APB read transfer to address 0x0000_0004 (PSELx==1, PWRITE==0, PADDR==32'h0000_0004, progressing through Setup to Access with PENABLE==1).
  m_ENV_17: assume property (@(posedge PCLK) disable iff (!PRESETn)
    FAIR_RX_READ && !INT_RX |-> s_eventually (accepted && rx_addr));
