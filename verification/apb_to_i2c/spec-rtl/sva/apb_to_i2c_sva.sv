`timescale 1ns/1ps

module apb_to_i2c_sva #(
  parameter bit APB_AGENT = 0, LEGAL_OPS = 0, RUN_INIT = 0,
  parameter bit NO_ZERO_TIMEOUT = 0, FAIR_RX_READ = 0, ONE_RESET = 0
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
  input logic [5:0] core_state_rx,
  input logic core_tx_full,
  input logic tx_sda,
  input logic rx_sda,
  input logic tx_scl,
  input logic rx_scl,
  input logic [5:0] next_rx, next_tx,
  input logic [3:0] tx_next_count, rx_next_count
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

  bit sampled_reset;
  bit saw_config, saw_timeout;
  always @(posedge PCLK) begin
    sampled_reset <= !PRESETn;
    if (!PRESETn) begin
      saw_config <= 0;
      saw_timeout <= 0;
    end else begin
      if (cfg_write) saw_config <= 1;
      if (timeout_write) saw_timeout <= 1;
    end
  end
  logic prev_sda, prev_scl;
  always @(posedge PCLK) begin
    prev_sda <= SDA;
    prev_scl <= SCL;
  end
  wire bus_start = prev_sda && !SDA && SCL && prev_scl;
  wire bus_stop = !prev_sda && SDA && SCL && prev_scl;
  bit serial_frame, tx_accounting_contaminated;
  always @(posedge PCLK) begin
    if (!PRESETn) tx_accounting_contaminated <= 0;
    else if (tx_wr_en && tx_rd_en) tx_accounting_contaminated <= 1;
  end
  always @(posedge PCLK) begin
    if (!PRESETn || bus_stop) serial_frame <= 0;
    else if (bus_start) serial_frame <= 1;
  end
  wire [11:0] divisor = core_DATA_CONFIG_REG[13:2];
  wire tx_pending = !tx_f_empty;
  wire tx_eligible = mode == 2 && !tx_active && tx_pending && timeout_count < core_TIMEOUT_TX;
  wire fifo_tx_reset_ok = {tx_wr_ptr, tx_rd_ptr, tx_counter} == '0 && tx_f_empty && !tx_f_full && INT_TX;
  wire fifo_rx_reset_ok = {rx_wr_ptr, rx_rd_ptr, rx_counter} == '0 && rx_f_empty && !rx_f_full && INT_RX;
  wire reset_ok = REGISTER_CONFIG == 0 && TIMEOUT_CONFIG == 0 && !tx_active && !rx_active;
  wire tx_pop_valid = tx_rd_en && !tx_f_empty;
  wire rx_pop_valid = rx_rd_en && !rx_f_empty;
  wire tx_push_valid = tx_wr_en && !tx_f_full;
  wire rx_push_valid = rx_wr_en && !rx_f_full;
  wire tx_response_complete = tx_ack && core_count_send_data == divisor;
  wire rx_response_complete = rx_ack && core_count_receive_data == divisor;
  bit tx_frame_open;
  bit tx_final_ack;
  always @(posedge PCLK) begin
    if (!PRESETn || tx_rd_en) begin
      tx_frame_open <= 0;
      tx_final_ack <= 0;
    end else begin
      if (tx_start) tx_frame_open <= 1;
      if (core_state_tx == ACK_D1 && !core_RESPONSE) tx_final_ack <= 1;
    end
  end
  wire [4:0] tx_bit_index = 5'(core_state_tx - 6'd2 -
    (core_state_tx >= 6'd11 ? 6'd1 : 6'd0) -
    (core_state_tx >= 6'd20 ? 6'd1 : 6'd0) -
    (core_state_tx >= 6'd29 ? 6'd1 : 6'd0));
  wire [4:0] rx_bit_index = 5'(core_state_rx - 6'd2 -
    (core_state_rx >= 6'd11 ? 6'd1 : 6'd0) -
    (core_state_rx >= 6'd20 ? 6'd1 : 6'd0) -
    (core_state_rx >= 6'd29 ? 6'd1 : 6'd0));
  logic [31:0] tx_queue [0:15], rx_queue [0:15];
  logic [3:0] tx_head, tx_tail, rx_head, rx_tail;
  logic [4:0] tx_size, rx_size;
  wire tx_take = tx_rd_en && tx_size != 0;
  wire rx_take = rx_rd_en && rx_size != 0;
  wire tx_put = tx_wr_en && tx_size < 15;
  wire rx_put = rx_wr_en && rx_size < 15;
  wire tx_ordered = tx_size != 0 && tx_data_out == tx_queue[tx_head];
  wire rx_ordered = rx_size != 0 && rx_data_out == rx_queue[rx_head];
  always @(posedge PCLK) begin
    if (!PRESETn) begin
      {tx_head, tx_tail, rx_head, rx_tail, tx_size, rx_size} <= '0;
    end else begin
      if (tx_put) begin
        tx_queue[tx_tail] <= tx_data_in;
        tx_tail <= tx_tail + 4'd1;
      end
      if (rx_put) begin
        rx_queue[rx_tail] <= rx_data_in;
        rx_tail <= rx_tail + 4'd1;
      end
      if (tx_take) tx_head <= tx_head + 4'd1;
      if (rx_take) rx_head <= rx_head + 4'd1;
      tx_size <= tx_size + {4'b0,tx_put} - {4'b0,tx_take};
      rx_size <= rx_size + {4'b0,rx_put} - {4'b0,rx_take};
    end
  end
  sequence tx_phases;
    tx_start ##[1:$] (core_state_tx == ACK_CTL) ##[1:$] (core_state_tx == ACK_ADDR)
      ##[1:$] (core_state_tx == ACK_D0) ##[1:$] (core_state_tx == ACK_D1)
      ##[1:$] tx_stop;
  endsequence
  sequence rx_phases;
    (core_state_rx == 6'd2) ##[1:$] (core_state_rx == ACK_CTL)
      ##[1:$] (core_state_rx == ACK_ADDR) ##[1:$] (core_state_rx == ACK_D0)
      ##[1:$] (core_state_rx == ACK_D1) ##[1:$] (core_state_rx == STOP);
  endsequence

  wire [3:0] tx_distance = tx_wr_ptr - tx_rd_ptr;
  wire [3:0] rx_distance = rx_wr_ptr - rx_rd_ptr;
  wire [4:0] tx_msb_index = tx_bit_index ^ 5'd7;
  wire [4:0] rx_msb_index = rx_bit_index ^ 5'd7;
  wire [13:0] retry_ticks = {2'b0,divisor} << 1;
  wire ready_to_transmit = mode == 2 && !tx_active && tx_pending &&
                           timeout_count < TIMEOUT_CONFIG;
  wire rx_start = core_state_rx == START;
  wire [31:0] current_tx_word = tx_queue[tx_head];


  // Retain the last completed visit to each specific TX state.
  // A saturated observation is excluded from relative duration comparisons.
  logic [5:0] phase_state;
  logic [11:0] phase_divisor, phase_history_divisor [0:40];
  logic [13:0] phase_ticks, phase_history_ticks [0:40];
  logic [40:0] phase_seen;
  bit phase_valid;
  wire phase_complete = phase_valid && core_state_tx != phase_state && mode == 2 &&
                        divisor == phase_divisor && phase_ticks != 14'h3fff && phase_state <= STOP;
  wire phase_measure_match = phase_complete && phase_seen[phase_state];
  wire [11:0] phase_prev_divisor = phase_history_divisor[phase_state];
  wire [13:0] phase_prev_ticks = phase_history_ticks[phase_state];
  wire phase_was_response = phase_state inside {ACK_CTL,ACK_ADDR,ACK_D0,ACK_D1};
  wire phase_was_data = !phase_was_response && phase_state inside {[6'd2:6'd36]};
  always @(posedge PCLK) begin
    if (!PRESETn) begin
      phase_valid <= 0;
      phase_seen <= 0;
      phase_ticks <= 0;
    end else begin
      if (mode != 2 || phase_state != core_state_tx || phase_divisor != divisor) begin
        phase_state <= core_state_tx;
        phase_divisor <= divisor;
        phase_ticks <= 14'd1;
        phase_valid <= mode == 2 && phase_state != core_state_tx;
        if (phase_complete) begin
          phase_history_divisor[phase_state] <= phase_divisor;
          phase_history_ticks[phase_state] <= phase_ticks;
          phase_seen[phase_state] <= 1;
        end
      end else if (phase_ticks != 14'h3fff) phase_ticks <= phase_ticks + 14'd1;
    end
  end

  property tx_pair_order;
    logic [31:0] second_word;
    ((tx_f_empty && tx_push_valid && !tx_rd_en) ##1
     (TX_DATA_OUT == $past(TX_DATA_IN) && setup_phase) ##1
     (tx_push_valid && !tx_rd_en, second_word = TX_DATA_IN))
      |-> strong(tx_pop_valid[->1] ##1 (TX_DATA_OUT == second_word));
  endproperty

  property tx_enqueue_progress;
    logic [3:0] slot;
    (mode == 2 && tx_put && timeout_count < TIMEOUT_CONFIG, slot = tx_tail)
      |-> strong((tx_take && tx_head == slot && tx_ordered && tx_frame_open && tx_final_ack)[->1]);
  endproperty

`include "safety.svh"
`include "protocol.svh"
`include "fifo.svh"
`include "reset.svh"
`include "progress.svh"
`include "corner_cases.svh"
`include "mismatches.svh"
`include "covers.svh"
`include "assumptions.svh"
endmodule
