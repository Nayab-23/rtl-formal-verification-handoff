`timescale 1ns/1ps

module apb_to_i2c_sva #(
  parameter bit LEGAL_APB = 0, TX_RUN = 0, RX_RUN = 0, ACK_ONLY = 0,
  parameter bit FAIR_RX_DRAIN = 0, NO_EMPTY_READ = 0, FIFO_ISOLATED = 0,
  parameter bit FAIR_TX_MODE = 0, ONE_RESET = 1, OPERATING_TIMING = 0
) (
  input logic PCLK,
  input logic PRESETn,
  input logic [31:0] PADDR,
  input logic [31:0] PWDATA,
  input logic PWRITE,
  input logic PSELx,
  input logic PENABLE,
  input logic PREADY,
  input logic PSLVERR,
  input logic INT_RX,
  input logic INT_TX,
  input logic [31:0] PRDATA,
  input logic SDA_ENABLE,
  input logic SCL_ENABLE,
  input logic SDA,
  input logic SCL,
  input logic RESET_N,
  input logic TX_RD_EN,
  input logic [31:0] TX_DATA_IN,
  input logic [31:0] TX_DATA_OUT,
  input logic TX_WRITE_ENA,
  input logic RX_RD_EN,
  input logic RX_F_FULL,
  input logic [31:0] RX_DATA_IN,
  input logic [31:0] RX_DATA_OUT,
  input logic RX_WRITE_ENA,
  input logic [13:0] REGISTER_CONFIG,
  input logic [13:0] TIMEOUT_CONFIG,
  input logic error,
  input logic tx_empty,
  input logic rx_empty,
  input logic w_full,
  input logic tx_reset,
  input logic tx_wr_en,
  input logic tx_rd_en,
  input logic [31:0] tx_data_in,
  input logic tx_f_full,
  input logic tx_f_empty,
  input logic [31:0] tx_data_out,
  input logic [511:0] tx_mem,
  input logic [3:0] tx_wr_ptr,
  input logic [3:0] tx_rd_ptr,
  input logic [3:0] tx_counter,
  input logic rx_reset,
  input logic rx_wr_en,
  input logic rx_rd_en,
  input logic [31:0] rx_data_in,
  input logic rx_f_full,
  input logic rx_f_empty,
  input logic [31:0] rx_data_out,
  input logic [511:0] rx_mem,
  input logic [3:0] rx_wr_ptr,
  input logic [3:0] rx_rd_ptr,
  input logic [3:0] rx_counter,
  input logic [31:0] apb_READ_DATA_ON_RX,
  input logic apb_ERROR,
  input logic apb_TX_EMPTY,
  input logic apb_RX_EMPTY,
  input logic [31:0] apb_PRDATA,
  input logic [13:0] apb_INTERNAL_I2C_REGISTER_CONFIG,
  input logic [13:0] apb_INTERNAL_I2C_REGISTER_TIMEOUT,
  input logic [31:0] apb_WRITE_DATA_ON_TX,
  input logic apb_WR_ENA,
  input logic apb_RD_ENA,
  input logic apb_PREADY,
  input logic apb_PSLVERR,
  input logic apb_INT_RX,
  input logic apb_INT_TX,
  input logic core_fifo_tx_f_empty,
  input logic [31:0] core_fifo_tx_data_out,
  input logic core_fifo_rx_f_full,
  input logic core_fifo_rx_f_empty,
  input logic core_fifo_rx_wr_en,
  input logic [31:0] core_fifo_rx_data_in,
  input logic [13:0] core_DATA_CONFIG_REG,
  input logic [13:0] core_TIMEOUT_TX,
  input logic core_fifo_tx_rd_en,
  input logic core_TX_EMPTY,
  input logic core_RX_EMPTY,
  input logic core_ERROR,
  input logic core_ENABLE_SDA,
  input logic core_ENABLE_SCL,
  input logic core_SDA,
  input logic [1:0] core_count_tx,
  input logic [1:0] core_count_rx,
  input logic [11:0] core_count_send_data,
  input logic [11:0] core_count_receive_data,
  input logic [11:0] core_count_timeout,
  input logic core_RESPONSE,
  input logic [5:0] core_state_tx,
  input logic [5:0] core_state_rx
);
  localparam logic [5:0] IDLE=0, START=1, STOP=40, NACK=39, DELAY_BYTES=38;
  localparam logic [5:0] ACK_CTL=10, ACK_ADDR=19, ACK_D0=28, ACK_D1=37;
  wire setup_phase = PSELx && !PENABLE;
  wire access_phase = PSELx && PENABLE;
  wire accepted = access_phase && PREADY;
  wire tx_addr = PADDR == 32'h0 && PWRITE;
  wire rx_addr = PADDR == 32'h4 && !PWRITE;
  wire cfg_addr = PADDR == 32'h8 && PWRITE;
  wire timeout_addr = PADDR == 32'hc && PWRITE;
  wire legal = tx_addr || rx_addr || cfg_addr || timeout_addr;
  wire cfg_write = accepted && cfg_addr;
  wire timeout_write = accepted && timeout_addr;
  wire [1:0] mode = core_DATA_CONFIG_REG[1:0];
  wire tx_active = core_state_tx != IDLE;
  wire rx_active = core_state_rx != IDLE;
  wire tx_start = core_state_tx == START;
  wire tx_stop = core_state_tx == STOP;
  wire tx_ack = core_state_tx inside {ACK_CTL, ACK_ADDR, ACK_D0, ACK_D1};
  wire rx_ack = core_state_rx inside {ACK_CTL, ACK_ADDR, ACK_D0, ACK_D1};
  wire tx_bits = tx_active && !tx_ack && core_state_tx inside {[6'd2:6'd36]};
  wire rx_bits = rx_active && !rx_ack && core_state_rx inside {[6'd2:6'd36]};
  wire [13:0] timeout_count = {2'b0, core_count_timeout};

  bit first_sample = 1;
  always @(posedge PCLK) first_sample <= 0;
  bit tx_cfg_seen, rx_cfg_seen, timeout_seen;
  always @(posedge PCLK) begin
    if (!PRESETn) begin
      tx_cfg_seen <= 0;
      rx_cfg_seen <= 0;
      timeout_seen <= 0;
    end else begin
      if (cfg_write) begin
        tx_cfg_seen <= PWDATA[1:0] == 2'b10;
        rx_cfg_seen <= PWDATA[1:0] == 2'b01;
      end
      if (timeout_write) timeout_seen <= 1;
    end
  end

  logic [31:0] ref_tx_mem [0:15];
  logic [3:0] ref_tx_read, ref_tx_write, ref_tx_count;
  bit ref_tx_valid;
  bit tx_write_wrap;
  wire tx_push = tx_wr_en && !tx_rd_en;
  wire tx_pop = tx_rd_en && !tx_wr_en;
  wire tx_ordered = ref_tx_count != 0 && tx_data_out == ref_tx_mem[ref_tx_read];
  always @(posedge PCLK) begin
    if (!PRESETn) begin
      ref_tx_read <= 0;
      ref_tx_write <= 0;
      ref_tx_count <= 0;
      ref_tx_valid <= 1;
      tx_write_wrap <= 0;
    end else if (ref_tx_valid) begin
      if ((tx_wr_en && tx_rd_en) || (tx_push && ref_tx_count == 15) ||
          (tx_pop && ref_tx_count == 0)) ref_tx_valid <= 0;
      else if (tx_push) begin
        ref_tx_mem[ref_tx_write] <= tx_data_in;
        ref_tx_write <= ref_tx_write + 4'd1;
        ref_tx_count <= ref_tx_count + 4'd1;
        if (tx_wr_ptr == 15) tx_write_wrap <= 1;
      end else if (tx_pop) begin
        ref_tx_read <= ref_tx_read + 4'd1;
        ref_tx_count <= ref_tx_count - 4'd1;
      end
    end
  end

  logic [31:0] ref_rx_mem [0:15];
  logic [3:0] ref_rx_read, ref_rx_write, ref_rx_count;
  bit ref_rx_valid;
  bit rx_write_wrap;
  wire rx_push = rx_wr_en && !rx_rd_en;
  wire rx_pop = rx_rd_en && !rx_wr_en;
  wire rx_ordered = ref_rx_count != 0 && rx_data_out == ref_rx_mem[ref_rx_read];
  always @(posedge PCLK) begin
    if (!PRESETn) begin
      ref_rx_read <= 0;
      ref_rx_write <= 0;
      ref_rx_count <= 0;
      ref_rx_valid <= 1;
      rx_write_wrap <= 0;
    end else if (ref_rx_valid) begin
      if ((rx_wr_en && rx_rd_en) || (rx_push && ref_rx_count == 15) ||
          (rx_pop && ref_rx_count == 0)) ref_rx_valid <= 0;
      else if (rx_push) begin
        ref_rx_mem[ref_rx_write] <= rx_data_in;
        ref_rx_write <= ref_rx_write + 4'd1;
        ref_rx_count <= ref_rx_count + 4'd1;
        if (rx_wr_ptr == 15) rx_write_wrap <= 1;
      end else if (rx_pop) begin
        ref_rx_read <= ref_rx_read + 4'd1;
        ref_rx_count <= ref_rx_count - 4'd1;
      end
    end
  end

  sequence distinct_divisor_rx;
    logic [11:0] first_divisor;
    (mode == 1 && rx_bits && core_DATA_CONFIG_REG[13:2] != 0 &&
      $changed(core_count_receive_data), first_divisor = core_DATA_CONFIG_REG[13:2])
      ##[1:$] (mode == 1 && rx_bits && core_DATA_CONFIG_REG[13:2] != 0 &&
      core_DATA_CONFIG_REG[13:2] != first_divisor && $changed(core_count_receive_data));
  endsequence
  sequence distinct_tx_writes;
    logic [31:0] first_word;
    (accepted && tx_addr && PWDATA != 0 && apb_WR_ENA &&
      apb_WRITE_DATA_ON_TX == PWDATA, first_word = PWDATA)
      ##[1:$] (accepted && tx_addr && PWDATA != 0 && PWDATA != first_word &&
      apb_WR_ENA && apb_WRITE_DATA_ON_TX == PWDATA);
  endsequence

  // ENV: ENV-2.
  m_ENV_2: assume property (@(posedge PCLK) (first_sample |-> !PRESETn) and (!PRESETn |-> s_eventually PRESETn));

  // ENV: ENV-3.
  // Default single-reset profile. Set ONE_RESET=0 for a reset reassertion cover.
  m_ENV_3: assume property (@(posedge PCLK) ONE_RESET && PRESETn |=> PRESETn);

  // ENV: ENV-4.
  m_ENV_4: assume property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx |-> !PENABLE) and ($rose(PRESETn) |-> !PENABLE) and (accepted |=> !PENABLE));

  // ENV: ENV-5.
  m_ENV_5: assume property (@(posedge PCLK) disable iff (!PRESETn)
    PSELx && !accepted |=> PSELx && PENABLE);

  // ENV: ENV-6.
  m_ENV_6: assume property (@(posedge PCLK) disable iff (!PRESETn)
    PSELx && !accepted |=> $stable({PADDR,PWRITE}) && (!PWRITE || $stable(PWDATA)));

  // ENV: ENV-8. DEPENDS ON Q19.
  // Encodes sampled ACK line stability. Independent peer release is unobservable.
  m_ENV_8: assume property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL && $past(SCL && tx_ack) |-> $stable(SDA));

  // ENV: ENV-11.
  // Optional APB drain fairness.
  m_ENV_11: assume property (@(posedge PCLK) disable iff (!PRESETn)
    FAIR_RX_DRAIN && !INT_RX |-> s_eventually (accepted && rx_addr));

  // ENV: ENV-12. DEPENDS ON Q12, Q22.
  // Candidate covers mode programming and hold. Timeout validity is unresolved.
  m_ENV_12: assume property (@(posedge PCLK) disable iff (!PRESETn)
    (FAIR_TX_MODE && !INT_TX |-> s_eventually (cfg_write && PWDATA[1:0] == 2 && PWDATA[13:2] != 0))
    and (FAIR_TX_MODE && cfg_write && PWDATA[1:0] == 2 |=> (mode == 2 until_with INT_TX)));

  // ENV: ENV-13.
  // Optional TX configuration profile.
  m_ENV_13: assume property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RUN |-> (!(cfg_write && PWDATA[1:0] != 2) && (!tx_active || (tx_cfg_seen && timeout_seen))));

  // ENV: ENV-14.
  // Optional RX configuration profile.
  m_ENV_14: assume property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RUN |-> (!(cfg_write && PWDATA[1:0] != 1) && (!rx_active || (rx_cfg_seen && timeout_seen))));

  // ENV: ENV-15. DEPENDS ON Q21.
  m_ENV_15: assume property (@(posedge PCLK) disable iff (!PRESETn)
    OPERATING_TIMING |-> (!(cfg_write && PWDATA[13:2] == 0) && (!(tx_active || rx_active) || !(cfg_write || timeout_write))));

  // ENV: ENV-16.
  m_ENV_16: assume property (@(posedge PCLK) disable iff (!PRESETn)
    LEGAL_APB && PSELx |-> legal);

  // ENV: ENV-17.
  m_ENV_17: assume property (@(posedge PCLK) disable iff (!PRESETn)
    NO_EMPTY_READ && INT_RX |-> !(PSELx && rx_addr));

  // ENV: ENV-19.
  m_ENV_19: assume property (@(posedge PCLK) disable iff (!PRESETn)
    FIFO_ISOLATED && PSELx && (tx_addr || rx_addr) |-> mode == 0 && !tx_active && !rx_active);

  // ENV: ENV-20. DEPENDS ON Q13, Q19.
  m_ENV_20: assume property (@(posedge PCLK) disable iff (!PRESETn)
    ACK_ONLY && mode == 2 && tx_ack && SCL |-> !SDA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_CFG_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active |=> !tx_active && !core_ERROR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13. DEPENDS ON Q13.
  // Candidate uses high SDA for NACK and samples during the response phase.
  a_V_TX_15: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_ack && SCL && SDA && core_RESPONSE |=> core_state_tx == NACK);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_V_STAT_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSLVERR == error && error == apb_ERROR && error == core_ERROR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_V_STAT_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 3 |=> (mode != 3 || (core_ERROR && PSLVERR))) and (mode != 3 |=> (mode == 3 || !core_ERROR)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_V_STAT_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && core_ERROR && !access_phase |-> PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  c_COV_10: cover property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(mode == 3) ##[0:$] (mode == 3 && core_ERROR && PSLVERR) ##[1:$] (mode != 3) ##[0:$] (!core_ERROR && !PSLVERR));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_PLAN_007: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 3) |=> (REGISTER_CONFIG[1:0] == 3 && core_DATA_CONFIG_REG[1:0] == 3) ##[0:$] (core_ERROR && PSLVERR));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6. DEPENDS ON Q5.
  a_PLAN_008: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_PSLVERR == apb_ERROR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7.
  a_PLAN_009: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode inside {2'd1,2'd2}) |=> (!(mode inside {2'd1,2'd2}) || !core_ERROR));

  // ENV: ENV-1, ENV-2. DEPENDS ON Q7.
  a_PLAN_010: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) && mode == 0 |-> !core_ERROR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  c_PLAN_011: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 3 && core_ERROR && PSLVERR && !PSELx && !PENABLE);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  c_PLAN_012: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active && !core_ERROR);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_RST_2: assert property (@(posedge PCLK) !PRESETn |=> apb_INTERNAL_I2C_REGISTER_CONFIG == 0 && apb_INTERNAL_I2C_REGISTER_TIMEOUT == 0);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q7, Q8, Q17.
  a_V_RST_6: assert property (@(posedge PCLK) (!PRESETn |-> RESET_N)
    and (!PRESETn |=> REGISTER_CONFIG == 0 && TIMEOUT_CONFIG == 0 && !tx_active && !rx_active && tx_counter == 0 && rx_counter == 0 && tx_wr_ptr == 0 && tx_rd_ptr == 0 && rx_wr_ptr == 0 && rx_rd_ptr == 0 && tx_f_empty && rx_f_empty && !tx_f_full && !rx_f_full));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_CFG_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && cfg_addr |-> PREADY
      ##1 (REGISTER_CONFIG == $past(PWDATA[13:0]) && apb_INTERNAL_I2C_REGISTER_CONFIG == REGISTER_CONFIG && core_DATA_CONFIG_REG == REGISTER_CONFIG));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_CFG_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(access_phase && cfg_addr) |=> $stable(apb_INTERNAL_I2C_REGISTER_CONFIG));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5, Q6.
  // Open candidate checks decode and retention. PSLVERR policy is unspecified.
  a_V_APB_9: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (access_phase && !legal |-> !PREADY && !apb_WR_ENA && !apb_RD_ENA)
    and (access_phase && !legal |=> $stable({REGISTER_CONFIG,TIMEOUT_CONFIG})));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q16.
  a_V_CFG_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write |=> REGISTER_CONFIG == $past(PWDATA[13:0])) and (timeout_write |=> TIMEOUT_CONFIG == $past(PWDATA[13:0])));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_019: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INTERNAL_I2C_REGISTER_CONFIG == REGISTER_CONFIG && core_DATA_CONFIG_REG == REGISTER_CONFIG);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_PLAN_020: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INTERNAL_I2C_REGISTER_CONFIG[1:0] == 3 |-> core_ERROR && PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-15, ENV-16.
  c_COV_4: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (setup_phase && cfg_addr) ##1 (cfg_write && PWDATA[13:2] != 0) ##1 (REGISTER_CONFIG == $past(PWDATA[13:0])));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-13, ENV-16.
  c_COV_6: cover property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write
      ##1 (setup_phase && timeout_addr && REGISTER_CONFIG == $past(PWDATA[13:0]))
      ##1 timeout_write
      ##1 (setup_phase && tx_addr && TIMEOUT_CONFIG == $past(PWDATA[13:0]))
      ##1 (accepted && tx_addr && apb_WR_ENA));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16. DEPENDS ON Q5.
  c_PLAN_023: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 3) ##1 (apb_INTERNAL_I2C_REGISTER_CONFIG[1:0] == 3) ##[0:$] PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_CFG_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && timeout_addr |-> PREADY
      ##1 (TIMEOUT_CONFIG == $past(PWDATA[13:0]) && apb_INTERNAL_I2C_REGISTER_TIMEOUT == TIMEOUT_CONFIG && core_TIMEOUT_TX == TIMEOUT_CONFIG));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_CFG_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(access_phase && timeout_addr) |=> $stable(apb_INTERNAL_I2C_REGISTER_TIMEOUT));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_030: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TIMEOUT_CONFIG == apb_INTERNAL_I2C_REGISTER_TIMEOUT && core_TIMEOUT_TX == TIMEOUT_CONFIG);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_031: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (access_phase && timeout_addr) |-> PREADY ##1 apb_INTERNAL_I2C_REGISTER_TIMEOUT == $past(PWDATA[13:0]));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16.
  c_COV_5: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (timeout_write && PWDATA[13:0] == 0) ##1 (TIMEOUT_CONFIG == 0) ##[1:$] (timeout_write && PWDATA[13:0] != 0) ##1 (TIMEOUT_CONFIG == $past(PWDATA[13:0])));

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q17.
  // Requires reset reassertion, which ENV-3 currently forbids.
  c_PLAN_034: cover property (@(posedge PCLK) (PRESETn && timeout_write && PWDATA[13:0] != 0) ##1 (TIMEOUT_CONFIG != 0) ##[1:$] !PRESETn ##1 (TIMEOUT_CONFIG == 0));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q4.
  a_V_STAT_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_RX == apb_RX_EMPTY && INT_RX == rx_empty && INT_RX == core_RX_EMPTY && INT_TX == apb_TX_EMPTY && INT_TX == tx_empty && INT_TX == core_TX_EMPTY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q4.
  a_V_STAT_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_RX == core_RX_EMPTY && core_RX_EMPTY == rx_f_empty && INT_TX == core_TX_EMPTY && core_TX_EMPTY == tx_f_empty);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14, ENV-15, ENV-17. DEPENDS ON Q1, Q4.
  c_COV_17: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_wr_en && INT_RX && rx_f_empty) ##1 (!INT_RX && !rx_f_empty) ##[1:$] (accepted && rx_addr) ##1 (INT_RX && rx_f_empty));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-9. DEPENDS ON Q4.
  c_COV_25: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ($fell(INT_RX) && INT_RX == core_RX_EMPTY)
      ##[1:$] ($rose(INT_RX) && INT_RX == core_RX_EMPTY)
      ##[1:$] ($fell(INT_TX) && INT_TX == core_TX_EMPTY)
      ##[1:$] ($rose(INT_TX) && INT_TX == core_TX_EMPTY));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_040: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_RX == apb_RX_EMPTY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_041: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $stable(core_RX_EMPTY) |-> INT_RX == core_RX_EMPTY && $stable(INT_RX));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_042: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !PSELx |-> apb_INT_RX == apb_RX_EMPTY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  c_PLAN_043: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx && apb_INT_RX && apb_RX_EMPTY) ##[1:$] (accepted && rx_addr && !apb_INT_RX && !apb_RX_EMPTY));

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  c_PLAN_044: cover property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) && rx_f_empty && core_RX_EMPTY && INT_RX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_046: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_TX == apb_TX_EMPTY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_047: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_TX_EMPTY && $past(core_TX_EMPTY) |-> INT_TX && $past(INT_TX));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q4.
  a_PLAN_050: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && INT_TX && accepted && tx_addr && !tx_rd_en |=> !tx_f_empty && !INT_TX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15.
  c_COV_14: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && accepted && tx_addr) ##[1:$] (accepted && tx_addr) ##[1:$] core_fifo_tx_rd_en ##[1:$] core_fifo_tx_rd_en ##[1:$] (tx_f_empty && INT_TX));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8.
  c_PLAN_053: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx && $rose(INT_TX) && core_TX_EMPTY) ##1 (!PSELx && INT_TX && core_TX_EMPTY));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  c_PLAN_054: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (apb_TX_EMPTY && apb_INT_TX) ##[1:$] (!apb_TX_EMPTY && !apb_INT_TX));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_APB_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && rx_addr |-> PREADY && apb_RD_ENA && RX_RD_EN && rx_rd_en && PRDATA == apb_READ_DATA_ON_RX && PRDATA == rx_data_out);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_APB_7: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PRDATA == apb_READ_DATA_ON_RX && PRDATA == RX_DATA_OUT && PRDATA == rx_data_out);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16, ENV-17. DEPENDS ON Q1, Q9.
  // Checks data and pop ordering on every accepted read under the supported traffic profile. Drain liveness is separately modeled by ENV-11.
  a_V_E2E_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (ref_rx_valid && accepted && rx_addr |-> !rx_f_empty && rx_pop && rx_ordered && PRDATA == ref_rx_mem[ref_rx_read])
    and (ref_rx_valid && accepted && rx_addr |=> rx_rd_ptr == $past(rx_rd_ptr) + 4'd1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16, ENV-17.
  c_COV_3: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (setup_phase && rx_addr && !INT_RX) ##1 (accepted && rx_addr && apb_RD_ENA && PRDATA == rx_data_out));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_062: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_PRDATA == apb_READ_DATA_ON_RX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q9.
  // Candidate for empty reads. Keep NO_EMPTY_READ disabled.
  a_PLAN_063: assert property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && rx_f_empty && INT_RX |-> PRDATA == rx_data_out);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q7, Q17.
  a_PLAN_064: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) |-> rx_f_empty && rx_counter == 0 && PRDATA == rx_data_out);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_APB_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> PREADY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_APB_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !access_phase |-> !PREADY && !apb_WR_ENA && !apb_RD_ENA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16.
  a_V_APB_8: assert property (@(posedge PCLK) disable iff (!PRESETn)
    setup_phase && legal |=> (accepted && $stable({PADDR,PWRITE}) && (!PWRITE || $stable(PWDATA))) ##1 !PENABLE);

  // ENV: ENV-1, ENV-2, ENV-3.
  a_PLAN_075: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PREADY == apb_PREADY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_076: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && legal |-> apb_PREADY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16.
  c_COV_2: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (setup_phase && tx_addr) ##1 (accepted && tx_addr && apb_WR_ENA && apb_WRITE_DATA_ON_TX == PWDATA));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15, ENV-16, ENV-18.
  c_COV_23: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && accepted && tx_addr && !tx_f_full && tx_bits);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_084: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_PSLVERR == apb_ERROR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_PLAN_086: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] == 3 |=> REGISTER_CONFIG[1:0] == 3 && PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  a_PLAN_087: assert property (@(posedge PCLK) disable iff (!PRESETn)
    cfg_write && PWDATA[1:0] != 3 |=> REGISTER_CONFIG[1:0] == $past(PWDATA[1:0]) && !PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5.
  c_PLAN_092: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (cfg_write && PWDATA[1:0] == 3) ##[1:$] PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q5, Q6.
  c_PLAN_093: cover property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && !legal && PSLVERR);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_V_APB_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !(access_phase && rx_addr) |-> !apb_RD_ENA);

  // ENV: ENV-1, ENV-2, ENV-3.
  a_PLAN_100: assert property (@(posedge PCLK) disable iff (!PRESETn)
    RX_RD_EN == apb_RD_ENA && rx_rd_en == RX_RD_EN);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_101: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_RD_ENA |-> !apb_WR_ENA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  c_PLAN_104: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (setup_phase && rx_addr && !apb_RD_ENA) ##1 (accepted && rx_addr && apb_RD_ENA));

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_RST_1: assert property (@(posedge PCLK) RESET_N == !PRESETn && tx_reset == RESET_N && rx_reset == RESET_N);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q7, Q8, Q17.
  a_V_RST_3: assert property (@(posedge PCLK) !PRESETn && RESET_N |=> tx_wr_ptr == 0 && tx_rd_ptr == 0 && tx_counter == 0 && tx_f_empty && !tx_f_full);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q7, Q8, Q17.
  a_V_RST_4: assert property (@(posedge PCLK) !PRESETn && RESET_N |=> rx_wr_ptr == 0 && rx_rd_ptr == 0 && rx_counter == 0 && rx_f_empty && !rx_f_full);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16. DEPENDS ON Q2, Q8, Q9.
  a_V_FIFO_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && !tx_rd_en && !tx_f_full |=> tx_wr_ptr == ($past(tx_wr_ptr) + 4'd1) && $stable(tx_rd_ptr) && tx_counter == $past(tx_counter) + 4'd1 && tx_mem[{$past(tx_wr_ptr), 5'b0} +: 32] == $past(tx_data_in));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16. DEPENDS ON Q2, Q8, Q9.
  a_V_FIFO_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_rd_en && !tx_wr_en && !tx_f_empty |=> tx_rd_ptr == ($past(tx_rd_ptr) + 4'd1) && $stable(tx_wr_ptr) && tx_counter == $past(tx_counter) - 4'd1);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16.
  a_V_FIFO_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_wr_en && !tx_rd_en |=> $stable({tx_wr_ptr,tx_rd_ptr,tx_counter}));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12, ENV-16, ENV-18, ENV-19, ENV-21. DEPENDS ON Q2, Q9.
  // Checks ordering for each legal read. Eventual drain is a separate progress obligation.
  a_V_FIFO_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    ref_tx_valid && tx_pop |-> tx_ordered && tx_counter == ref_tx_count);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-16. DEPENDS ON Q2, Q8, Q9.
  a_V_FIFO_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_wr_en && !rx_rd_en && !rx_f_full |=> rx_wr_ptr == ($past(rx_wr_ptr) + 4'd1) && $stable(rx_rd_ptr) && rx_counter == $past(rx_counter) + 4'd1 && rx_mem[{$past(rx_wr_ptr), 5'b0} +: 32] == $past(rx_data_in));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-16. DEPENDS ON Q2, Q8, Q9.
  a_V_FIFO_7: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_rd_en && !rx_wr_en && !rx_f_empty |=> rx_rd_ptr == ($past(rx_rd_ptr) + 4'd1) && $stable(rx_wr_ptr) && rx_counter == $past(rx_counter) - 4'd1);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-16.
  a_V_FIFO_9: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !rx_wr_en && !rx_rd_en |=> $stable({rx_wr_ptr,rx_rd_ptr,rx_counter}));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-11, ENV-16, ENV-17, ENV-19. DEPENDS ON Q2, Q9.
  // Checks ordering for each legal read. Eventual drain is a separate progress obligation.
  a_V_FIFO_10: assert property (@(posedge PCLK) disable iff (!PRESETn)
    ref_rx_valid && rx_pop |-> rx_ordered && rx_counter == ref_rx_count);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  c_COV_1: cover property (@(posedge PCLK) (!PRESETn && RESET_N) ##1 (PRESETn && !RESET_N && tx_f_empty && rx_f_empty && !tx_active && !rx_active));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16.
  c_PLAN_118: cover property (@(posedge PCLK) disable iff (!PRESETn)
    tx_wr_en && !tx_rd_en && !tx_f_full && !RESET_N);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q11, Q13.
  // Candidate treats sampled SCL rising in an ACK state as the capture event.
  a_V_TX_8: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && core_state_tx == 6'd9 ##1 (core_state_tx != 6'd9) |-> core_state_tx == ACK_CTL)
    and (mode == 2 && core_state_tx == ACK_CTL && $rose(SCL) |=> core_RESPONSE == $past(SDA))
    and (mode == 2 && core_state_tx == 6'd18 ##1 (core_state_tx != 6'd18) |-> core_state_tx == ACK_ADDR)
    and (mode == 2 && core_state_tx == ACK_ADDR && $rose(SCL) |=> core_RESPONSE == $past(SDA))
    and (mode == 2 && core_state_tx == 6'd27 ##1 (core_state_tx != 6'd27) |-> core_state_tx == ACK_D0)
    and (mode == 2 && core_state_tx == ACK_D0 && $rose(SCL) |=> core_RESPONSE == $past(SDA))
    and (mode == 2 && core_state_tx == 6'd36 ##1 (core_state_tx != 6'd36) |-> core_state_tx == ACK_D1)
    and (mode == 2 && core_state_tx == ACK_D1 && $rose(SCL) |=> core_RESPONSE == $past(SDA)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q11, Q13.
  // Captures the ordered byte groups and observed ACKs.
  c_COV_11: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!tx_active && mode == 2 && !core_fifo_tx_f_empty)
      ##[1:$] tx_start
      ##[1:$] (core_state_tx == 6'd9)
      ##1 (core_state_tx == ACK_CTL)
      ##[0:$] (ACK_CTL == core_state_tx && SCL && !SDA && !core_RESPONSE)
      ##[1:$] (core_state_tx == 6'd18)
      ##1 (core_state_tx == ACK_ADDR)
      ##[0:$] (ACK_ADDR == core_state_tx && SCL && !SDA && !core_RESPONSE)
      ##[1:$] (core_state_tx == 6'd27)
      ##1 (core_state_tx == ACK_D0)
      ##[0:$] (ACK_D0 == core_state_tx && SCL && !SDA && !core_RESPONSE)
      ##[1:$] (core_state_tx == 6'd36)
      ##1 (core_state_tx == ACK_D1)
      ##[0:$] (ACK_D1 == core_state_tx && SCL && !SDA && !core_RESPONSE)
      ##[1:$] tx_stop
      ##[0:$] core_fifo_tx_rd_en);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q13.
  c_COV_12: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && SCL && SDA && core_RESPONSE) ##[1:$] (core_state_tx == NACK) ##[1:$] (tx_ack && !core_RESPONSE) ##[1:$] core_fifo_tx_rd_en);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q13.
  c_COV_16: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_ack && core_RESPONSE == SDA) ##[1:$] (core_state_rx inside {DELAY_BYTES,NACK}) ##[1:$] (core_state_rx inside {STOP,IDLE}));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q11, Q13.
  c_PLAN_129: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_ack && SCL && !SDA && !core_RESPONSE) ##[1:$] rx_bits);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_134: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_RX == apb_RX_EMPTY);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  c_PLAN_135: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx && apb_RX_EMPTY && apb_INT_RX) ##[1:$] (!PSELx && !apb_RX_EMPTY && !apb_INT_RX));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7. DEPENDS ON Q4.
  a_PLAN_136: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_RX_EMPTY == core_fifo_rx_f_empty);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7.
  c_PLAN_137: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (core_fifo_rx_f_empty && core_RX_EMPTY) ##[1:$] (!core_fifo_rx_f_empty && !core_RX_EMPTY));

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_138: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) |-> rx_f_empty && core_RX_EMPTY && apb_RX_EMPTY && INT_RX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q1, Q4.
  a_PLAN_139: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty && core_RX_EMPTY && core_fifo_rx_wr_en && !apb_RD_ENA |=> !rx_f_empty && !core_RX_EMPTY && !INT_RX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q1, Q4.
  a_PLAN_140: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_counter == 1 && !core_RX_EMPTY && accepted && rx_addr && !rx_wr_en |=> rx_f_empty && core_RX_EMPTY && INT_RX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q19.
  a_V_TX_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_start) |-> strong(tx_start[*0:$] ##1 (tx_start && SCL && $fell(SDA))));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q19.
  a_V_TX_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && $rose(tx_stop) |-> strong(tx_stop[*0:$] ##1 (tx_stop && SCL && $rose(SDA))));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q19.
  a_V_TX_7: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL && $past(SCL && tx_bits) |-> $stable(SDA));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14. DEPENDS ON Q11, Q14, Q15, Q20.
  // Checks the sampled SCL gating candidate.
  a_V_RX_6: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && !SCL |=> $stable(core_fifo_rx_data_in));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. DEPENDS ON Q14, Q19.
  // Resolved line levels depend on peer release.
  a_V_LINE_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode inside {2'd0,2'd3}) && !tx_active && !rx_active |=> !tx_active && !rx_active && SDA && SCL);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-9. DEPENDS ON Q14.
  a_V_LINE_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    SCL_ENABLE == core_ENABLE_SCL && SDA_ENABLE == core_ENABLE_SDA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-9. DEPENDS ON Q14.
  c_COV_22: cover property (@(posedge PCLK) disable iff (!PRESETn)
    ((tx_active || rx_active) && SDA_ENABLE && SCL_ENABLE) ##[1:$] ((tx_active || rx_active) && !SDA_ENABLE && !SCL_ENABLE));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8.
  a_V_LINE_1: assert property (@(posedge PCLK) disable iff (!PRESETn)
    SCL_ENABLE == core_ENABLE_SCL && SDA_ENABLE == core_ENABLE_SDA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. DEPENDS ON Q14.
  c_PLAN_164: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 0 && !tx_active && !rx_active && !SCL_ENABLE && !SDA_ENABLE) ##[1:$] (mode == 3 && !tx_active && !rx_active && !SCL_ENABLE && !SDA_ENABLE));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13. DEPENDS ON Q14, Q19.
  c_PLAN_165: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !INT_TX && !tx_active) ##[1:$] (tx_start && SCL_ENABLE) ##[1:$] (tx_bits && $changed(SCL)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14. DEPENDS ON Q11, Q14, Q15, Q20.
  c_PLAN_166: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && !rx_active) ##[1:$] (mode == 1 && rx_bits && SCL && $changed(core_count_receive_data)));

  // ENV: ENV-1, ENV-2, ENV-7.
  a_PLAN_181: assert property (@(posedge PCLK) disable iff (!PRESETn)
    SDA === core_SDA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q14.
  c_PLAN_196: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_bits && SCL && SDA_ENABLE);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. DEPENDS ON Q14.
  c_PLAN_197: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode inside {2'd0,2'd3}) && !tx_active && !rx_active && !SDA_ENABLE && !SCL_ENABLE);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_200: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_INT_TX == apb_TX_EMPTY);

  // ENV: ENV-1, ENV-2, ENV-3. DEPENDS ON Q4.
  a_PLAN_201: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_TX_EMPTY == core_fifo_tx_f_empty);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_202: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) && !apb_WR_ENA |-> tx_counter == 0 && tx_f_empty && core_TX_EMPTY && INT_TX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_203: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty && core_TX_EMPTY && !core_fifo_tx_rd_en && accepted && tx_addr |=> !tx_f_empty && !core_TX_EMPTY && !INT_TX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_204: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_counter == 1 && core_fifo_tx_rd_en && !apb_WR_ENA |=> tx_f_empty && core_TX_EMPTY && INT_TX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  c_PLAN_207: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (!PSELx && $fell(apb_TX_EMPTY) && !apb_INT_TX) ##[1:$] (!PSELx && $rose(apb_TX_EMPTY) && apb_INT_TX));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_APB_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr |-> apb_WR_ENA && TX_WRITE_ENA && tx_wr_en && apb_WRITE_DATA_ON_TX == PWDATA && TX_DATA_IN == PWDATA && tx_data_in == PWDATA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_210: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr |-> apb_PREADY && apb_WR_ENA && apb_WRITE_DATA_ON_TX == PWDATA);

  // ENV: ENV-1, ENV-2, ENV-3.
  a_PLAN_211: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_DATA_IN == apb_WRITE_DATA_ON_TX && tx_data_in == TX_DATA_IN);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_212: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr && tx_f_empty && !tx_rd_en |=> tx_counter == 1 && !tx_f_empty && tx_data_out == $past(PWDATA));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_213: assert property (@(posedge PCLK) disable iff (!PRESETn)
    access_phase && tx_addr |-> apb_WRITE_DATA_ON_TX == PWDATA);

  // ENV: ENV-1, ENV-2, ENV-4. DEPENDS ON Q7.
  a_PLAN_214: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) |-> !apb_WR_ENA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-16.
  c_PLAN_215: cover property (@(posedge PCLK) disable iff (!PRESETn)
    distinct_tx_writes);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  c_PLAN_216: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && tx_addr && PWDATA != 0 && apb_WR_ENA && apb_WRITE_DATA_ON_TX == PWDATA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_V_APB_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_WR_ENA |-> access_phase && tx_addr);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-18. DEPENDS ON Q9.
  c_COV_24: cover property (@(posedge PCLK) disable iff (!PRESETn)
    apb_WR_ENA && core_fifo_tx_rd_en && !tx_f_empty && !tx_f_full);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6.
  a_PLAN_227: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_WR_ENA |-> apb_PREADY && !apb_RD_ENA);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-18.
  a_PLAN_228: assert property (@(posedge PCLK) disable iff (!PRESETn)
    apb_WR_ENA && !core_fifo_tx_rd_en && !tx_f_full |=> tx_counter == $past(tx_counter) + 4'd1 && !tx_f_empty && !INT_TX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q11.
  c_COV_9: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_DATA_CONFIG_REG[13:2] != 0 && rx_bits && $changed(core_count_receive_data));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q11.
  a_PLAN_234: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !rx_active |=> !rx_active && $stable(core_count_receive_data));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13. DEPENDS ON Q11.
  a_PLAN_236: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && tx_active && !rx_active && $changed(core_count_send_data) |=> !rx_active && $stable(core_count_receive_data));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q11, Q20.
  c_PLAN_237: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_bits && SCL && core_count_receive_data == core_DATA_CONFIG_REG[13:2]) ##1 (rx_active && $changed(core_state_rx)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14. DEPENDS ON Q11.
  c_PLAN_238: cover property (@(posedge PCLK) disable iff (!PRESETn)
    distinct_divisor_rx);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7.
  a_PLAN_242: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> $stable(core_count_rx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q11, Q13.
  a_PLAN_243: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_bits && $stable(core_state_rx) |-> $stable(core_count_rx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q13, Q20.
  a_PLAN_245: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && rx_ack && SCL && SDA && core_RESPONSE |-> strong(rx_ack[*0:$] ##1 (core_state_rx inside {NACK,DELAY_BYTES}) ##[1:$] (core_state_rx inside {STOP,IDLE})));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7, ENV-9, ENV-14, ENV-15. DEPENDS ON Q13.
  c_PLAN_247: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && rx_ack && SCL && SDA && core_RESPONSE) ##1 (core_state_rx == NACK));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7.
  c_PLAN_248: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode != 1 && !rx_active) ##1 (!rx_active && $stable(core_count_rx)));

  // ENV: ENV-1, ENV-2, ENV-3. DEPENDS ON Q11.
  a_PLAN_253: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 2 && !tx_active |=> !tx_active);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7, ENV-8. DEPENDS ON Q11.
  c_PLAN_256: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && core_DATA_CONFIG_REG[13:2] != 0 && !core_fifo_tx_f_empty && !tx_active) ##[1:$] (tx_active && $changed(core_count_send_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7, ENV-8. DEPENDS ON Q11, Q13.
  c_PLAN_257: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !core_fifo_tx_f_empty && tx_ack && SCL && SDA && core_RESPONSE) ##1 (core_state_tx == NACK && $changed(core_count_send_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13. DEPENDS ON Q12, Q22.
  // Candidate compares the zero-extended counter against the full timeout.
  a_V_TX_14: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && timeout_count < core_TIMEOUT_TX |=> !tx_start);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15. DEPENDS ON Q12, Q22.
  c_COV_13: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && !tx_active && $changed(core_count_timeout)) ##[0:$] (!tx_active && timeout_count == core_TIMEOUT_TX) ##1 tx_start);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_262: assert property (@(posedge PCLK) disable iff (!PRESETn)
    timeout_write |=> core_TIMEOUT_TX == $past(PWDATA[13:0]));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_263: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 0 && !tx_active |=> !tx_active);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13.
  a_PLAN_264: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 2 && !tx_active && core_fifo_tx_f_empty |=> !tx_active);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7.
  a_PLAN_274: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && (mode == 0 || core_fifo_tx_f_empty) |=> !tx_active && $stable(core_count_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7.
  a_PLAN_275: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !tx_active |=> $stable(core_count_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16.
  a_V_FIFO_3: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty == (tx_counter == 0) && tx_data_out == tx_mem[{tx_rd_ptr, 5'b0} +: 32]);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-16.
  a_V_FIFO_8: assert property (@(posedge PCLK) disable iff (!PRESETn)
    rx_f_empty == (rx_counter == 0) && rx_data_out == rx_mem[{rx_rd_ptr, 5'b0} +: 32]);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q2.
  a_V_FIFO_11: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_counter == 15 |-> tx_f_full) and (rx_counter == 15 |-> rx_f_full));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q2, Q9.
  a_V_FIFO_12: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_wr_en && !tx_rd_en && !tx_f_full |=> tx_counter == $past(tx_counter) + 4'd1)
    and (tx_rd_en && !tx_wr_en && !tx_f_empty |=> tx_counter == $past(tx_counter) - 4'd1)
    and (rx_wr_en && !rx_rd_en && !rx_f_full |=> rx_counter == $past(rx_counter) + 4'd1)
    and (rx_rd_en && !rx_wr_en && !rx_f_empty |=> rx_counter == $past(rx_counter) - 4'd1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q8, Q9.
  // Checks sampled occupancy updates; subcycle transitions need an event-based proof.
  a_V_FIFO_13: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_wr_en && !tx_rd_en && !tx_f_full |=> tx_counter == $past(tx_counter) + 4'd1)
    and (tx_rd_en && !tx_wr_en && !tx_f_empty |=> tx_counter == $past(tx_counter) - 4'd1)
    and (rx_wr_en && !rx_rd_en && !rx_f_full |=> rx_counter == $past(rx_counter) + 4'd1)
    and (rx_rd_en && !rx_wr_en && !rx_f_empty |=> rx_counter == $past(rx_counter) - 4'd1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q4.
  a_PLAN_294: assert property (@(posedge PCLK) disable iff (!PRESETn)
    INT_TX == (tx_counter == 0) && INT_RX == (rx_counter == 0));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-18. DEPENDS ON Q2.
  c_COV_18: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_f_empty && tx_counter == 0) ##[1:$] !tx_f_empty ##[1:$] tx_f_full ##[1:$] (tx_f_empty && tx_counter == 0));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-18. DEPENDS ON Q2, Q9.
  // Read-pointer wrap follows a reference-tracked write-pointer wrap.
  c_COV_19: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (ref_tx_valid && tx_write_wrap && tx_pop && tx_rd_ptr == 15 && tx_ordered && tx_counter == ref_tx_count)
      ##1 (tx_rd_ptr == 0 && tx_wr_ptr == ref_tx_write && tx_counter == ref_tx_count));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-17. DEPENDS ON Q1, Q2.
  c_COV_20: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (rx_f_empty && rx_counter == 0) ##[1:$] !rx_f_empty ##[1:$] rx_f_full ##[1:$] (rx_f_empty && rx_counter == 0));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-17. DEPENDS ON Q2, Q9.
  // Read-pointer wrap follows a reference-tracked write-pointer wrap.
  c_COV_21: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (ref_rx_valid && rx_write_wrap && rx_pop && rx_rd_ptr == 15 && rx_ordered && rx_counter == ref_rx_count)
      ##1 (rx_rd_ptr == 0 && rx_wr_ptr == ref_rx_write && rx_counter == ref_rx_count));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_313: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_tx_data_out == TX_DATA_OUT && TX_DATA_OUT == tx_data_out);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  c_PLAN_314: cover property (@(posedge PCLK) disable iff (!PRESETn)
    accepted && rx_addr && !rx_f_empty && PRDATA == rx_data_out);

  // ENV: none listed.
  a_PLAN_327: assert property (@(posedge PCLK) disable iff (!PRESETn)
    tx_f_empty == (tx_counter == 0) && rx_f_empty == (rx_counter == 0) && !(tx_f_empty && tx_f_full) && !(rx_f_empty && rx_f_full));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  c_COV_7: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 0 && !tx_f_empty && !tx_active) ##1 !tx_active);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q10.
  a_V_FIFO_14: assert property (@(posedge PCLK) disable iff (!PRESETn)
    w_full == tx_f_full && RX_F_FULL == rx_f_full && core_fifo_rx_f_full == RX_F_FULL);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14. DEPENDS ON Q1, Q13.
  // Candidate uses entry to STOP as the receive-word completion marker.
  a_V_RX_5: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 1 && core_state_rx == ACK_D1) ##1 (core_state_rx == STOP) |-> s_eventually (core_fifo_rx_wr_en && rx_wr_en && rx_data_in == core_fifo_rx_data_in));

  // ENV: ENV-1, ENV-2.
  a_PLAN_351: assert property (@(posedge PCLK) disable iff (!PRESETn)
    RX_DATA_IN == core_fifo_rx_data_in && rx_data_in == RX_DATA_IN);

  // ENV: ENV-1, ENV-2, ENV-3. DEPENDS ON Q11.
  a_PLAN_353: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> $stable(core_fifo_rx_data_in));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-9, ENV-14. DEPENDS ON Q1.
  c_PLAN_355: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && core_fifo_rx_wr_en && core_fifo_rx_data_in != 0 && rx_wr_en && rx_data_in == core_fifo_rx_data_in);

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7.
  a_PLAN_359: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_wr_en == RX_WRITE_ENA && RX_WRITE_ENA == rx_wr_en);

  // ENV: ENV-1, ENV-2.
  a_PLAN_360: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) |-> !core_fifo_rx_wr_en);

  // ENV: ENV-1, ENV-2, ENV-3.
  a_PLAN_361: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |-> !core_fifo_rx_wr_en);

  // ENV: ENV-1, ENV-2, ENV-3. DEPENDS ON Q1, Q9.
  a_PLAN_362: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_f_full |-> !core_fifo_rx_wr_en);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q1, Q4.
  a_PLAN_363: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_wr_en && !rx_rd_en && !rx_f_full |=> rx_counter == $past(rx_counter) + 4'd1 && rx_wr_ptr == $past(rx_wr_ptr) + 4'd1 && !rx_f_empty && !INT_RX);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q1.
  a_PLAN_364: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_wr_en && !rx_rd_en && !rx_f_full |=> rx_mem[{$past(rx_wr_ptr), 5'b0} +: 32] == $past(core_fifo_rx_data_in));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q9.
  a_PLAN_365: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_rx_wr_en && apb_RD_ENA && !rx_f_empty && !rx_f_full |=> rx_rd_ptr == $past(rx_rd_ptr) + 4'd1 && rx_wr_ptr == $past(rx_wr_ptr) + 4'd1 && $stable(rx_counter));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-7, ENV-9. DEPENDS ON Q1.
  c_PLAN_366: cover property (@(posedge PCLK) disable iff (!PRESETn)
    mode == 1 && !core_fifo_rx_f_full && core_fifo_rx_wr_en && core_fifo_rx_data_in != 0);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16.
  a_V_TX_11: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (mode != 2 || core_fifo_tx_f_empty) |-> !core_fifo_tx_rd_en);

  // ENV: ENV-1, ENV-2.
  a_PLAN_371: assert property (@(posedge PCLK) disable iff (!PRESETn)
    TX_RD_EN == core_fifo_tx_rd_en && tx_rd_en == TX_RD_EN);

  // ENV: ENV-1, ENV-2.
  a_PLAN_372: assert property (@(posedge PCLK) disable iff (!PRESETn)
    $rose(PRESETn) |-> !core_fifo_tx_rd_en);

  // ENV: ENV-1, ENV-2, ENV-3.
  a_PLAN_373: assert property (@(posedge PCLK) disable iff (!PRESETn)
    core_fifo_tx_rd_en && !apb_WR_ENA && !tx_f_empty |=> tx_rd_ptr == $past(tx_rd_ptr) + 4'd1 && tx_counter == $past(tx_counter) - 4'd1);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-13, ENV-15, ENV-16. DEPENDS ON Q13.
  c_PLAN_377: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (mode == 2 && tx_ack && SCL && SDA && core_RESPONSE && !core_fifo_tx_rd_en) ##1 (core_state_tx == NACK && !core_fifo_tx_rd_en));

  // ENV: none listed. DEPENDS ON Q9.
  // Applied independently to both FIFO instances.
  a_PLAN_391: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_wr_en && tx_rd_en && !tx_f_empty && !tx_f_full |=> tx_rd_ptr == $past(tx_rd_ptr) + 4'd1 && tx_wr_ptr == $past(tx_wr_ptr) + 4'd1 && $stable(tx_counter))
    and (rx_wr_en && rx_rd_en && !rx_f_empty && !rx_f_full |=> rx_rd_ptr == $past(rx_rd_ptr) + 4'd1 && rx_wr_ptr == $past(rx_wr_ptr) + 4'd1 && $stable(rx_counter)));

  // ENV: none listed. DEPENDS ON Q9.
  // Applied independently to both FIFO instances.
  a_PLAN_392: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_pop && tx_f_empty |=> $stable({ tx_rd_ptr, tx_counter })) and (rx_pop && rx_f_empty |=> $stable({ rx_rd_ptr, rx_counter })));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16.
  c_PLAN_393: cover property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_pop && !tx_f_empty) ##1 (tx_rd_ptr == $past(tx_rd_ptr) + 4'd1));

  // ENV: ENV-1, ENV-2, ENV-4, ENV-5, ENV-6, ENV-7. DEPENDS ON Q7, Q17.
  a_V_RST_5: assert property (@(posedge PCLK) !PRESETn |=> !tx_active && !rx_active);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7.
  a_V_RX_4: assert property (@(posedge PCLK) disable iff (!PRESETn)
    mode != 1 && !rx_active |=> !rx_active);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-16.
  a_V_TX_2: assert property (@(posedge PCLK) disable iff (!PRESETn)
    !tx_active && (mode != 2 || core_fifo_tx_f_empty) |=> !tx_start);

  // ENV: ENV-1, ENV-2, ENV-3. DEPENDS ON Q9.
  // Applied independently to both FIFO instances.
  a_PLAN_446: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_pop && !tx_f_empty |=> $stable(tx_wr_ptr)) and (rx_pop && !rx_f_empty |=> $stable(rx_wr_ptr)));

  // ENV: ENV-1, ENV-2, ENV-3. DEPENDS ON Q9.
  // Applied independently to both FIFO instances.
  a_PLAN_447: assert property (@(posedge PCLK) disable iff (!PRESETn)
    (tx_push && !tx_f_full |=> tx_wr_ptr == $past(tx_wr_ptr) + 4'd1) and (rx_push && !rx_f_full |=> rx_wr_ptr == $past(rx_wr_ptr) + 4'd1));
endmodule
