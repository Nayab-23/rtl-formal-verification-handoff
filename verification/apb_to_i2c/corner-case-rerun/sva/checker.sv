`timescale 1ns/1ps

module apb_to_i2c_plan_checker #(
  parameter bit LEGAL_APB = 0, TX_RUN = 0, RX_RUN = 0, ACK_ONLY = 0,
  parameter bit FAIR_RX_DRAIN = 0, NO_EMPTY_READ = 0, FIFO_ISOLATED = 0,
  parameter bit FAIR_TX_MODE = 0, ONE_RESET = 0, OPERATING_TIMING = 0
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
  input logic rx_scl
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

`include "safety.svh"
`include "protocol.svh"
`include "fifo.svh"
`include "reset.svh"
`include "progress.svh"
`include "corner_cases.svh"
`include "covers.svh"
`include "assumptions.svh"
endmodule
