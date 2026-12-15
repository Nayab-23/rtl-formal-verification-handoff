module uart2bus_plan_checker #(
  parameter integer DUT_AW = 16,
  parameter bit IMMEDIATE_GRANT = 0,
  parameter bit SERIAL_COMMANDS = 0,
  parameter bit FAIR_GRANT = 0, FAIR_TX = 0,
  parameter bit ONE_RESET = 0, TX_AGENT = 0, BYTE_PULSES = 0, SERIAL_TX = 0, NO_WRAP = 0,
  parameter bit VALID_TEXT = 0, DEFINED_BINARY = 0,
  parameter bit GRANT_STROBE_SAME_CYCLE = 0
) (
  input logic clock,
  input logic reset,
  input logic [7:0] rx_data,
  input logic new_rx_data,
  input logic [7:0] tx_data,
  input logic new_tx_data,
  input logic tx_busy,
  input logic [15:0] int_address,
  input logic [7:0] int_wr_data,
  input logic int_write,
  input logic [7:0] int_rd_data,
  input logic int_read,
  input logic int_req,
  input logic int_gnt,
  input logic write_req,
  input logic read_req,
  input logic [3:0] main_sm,
  input logic data_in_hex_range,
  input logic [7:0] data_param,
  input logic [15:0] addr_param,
  input logic [3:0] data_nibble,
  input logic read_done,
  input logic [7:0] read_data_s,
  input logic [2:0] tx_sm,
  input logic [7:0] bin_byte_count,
  input logic tx_end_p,
  input logic bin_last_byte,
  input logic bin_read_op,
  input logic bin_write_op,
  input logic addr_auto_inc,
  input logic send_stat_flag,
  input logic s_tx_busy,
  input logic [3:0] tx_nibble,
  input logic [7:0] tx_char,
  input logic read_op,
  input logic write_op,
  input logic read_done_s
);
  localparam logic [3:0] MAIN_IDLE=0, MAIN_WHITE1=1, MAIN_DATA=2,
    MAIN_WHITE2=3, MAIN_ADDR=4, MAIN_EOL=5, MAIN_BIN_CMD=8,
    MAIN_BIN_ADRH=9, MAIN_BIN_ADRL=10, MAIN_BIN_LEN=11, MAIN_BIN_DATA=12;
  localparam logic [2:0] TX_IDLE=0;

  function automatic bit is_hex(input logic [7:0] c);
    return c inside {[8'h30:8'h39],[8'h41:8'h46],[8'h61:8'h66]};
  endfunction
  function automatic logic [3:0] hex_value(input logic [7:0] c);
    if (c <= 8'h39) return c[3:0];
    return c[3:0] + 4'd9;
  endfunction
  function automatic logic [7:0] ascii_hex(input logic [3:0] nibble);
    if (nibble < 10) return 8'h30 + {4'b0,nibble};
    return 8'h41 + {4'b0,nibble} - 8'd10;
  endfunction

  wire ws = rx_data inside {8'h20,8'h09};
  wire eol = rx_data inside {8'h0d,8'h0a};
  wire read_letter = rx_data inside {8'h52,8'h72};
  wire write_letter = rx_data inside {8'h57,8'h77};
  wire hex_byte = is_hex(rx_data);
  wire bus_idle = !(int_req || int_read || int_write);
  wire quiet = bus_idle && !new_tx_data && !tx_busy && tx_sm == TX_IDLE;
  wire xfer = int_read || int_write;

  typedef enum logic [3:0] {
    WAIT_CMD, TEXT_WS, TEXT_FIRST, TEXT_DATA, TEXT_ADDR_FIRST, TEXT_ADDR,
    BAD_LINE, BIN_OPTIONS, BIN_HI, BIN_LO, BIN_LENGTH, BIN_PAYLOAD, EXECUTE
  } ref_state_t;
  ref_state_t ref_state;
  bit binary, write_command, request_ack, hold_address;
  logic [1:0] opcode;
  logic [15:0] expected_address;
  logic [7:0] expected_write, expected_read;
  logic [8:0] length_count, bus_count, tx_count;
  logic [8:0] payload_count;
  bit read_sample_valid, tx_in_flight;
  wire good_text_eol = new_rx_data && ref_state == TEXT_ADDR && eol;
  wire length_byte = new_rx_data && ref_state == BIN_LENGTH;
  wire payload_byte = new_rx_data && ref_state == BIN_PAYLOAD;
  wire invalid_text = new_rx_data &&
    ((ref_state == TEXT_WS && !ws && !eol) ||
     (ref_state inside {TEXT_FIRST,TEXT_ADDR_FIRST} && !ws && !hex_byte && !eol) ||
     (ref_state == TEXT_DATA && !hex_byte && !ws && !eol) ||
     (ref_state == TEXT_ADDR && !hex_byte && !eol));
  wire text_error = ref_state == BAD_LINE;
  wire reading = binary ? opcode == 1 : !write_command;
  wire writing = binary ? opcode == 2 : write_command;
  wire read_flow = ref_state == EXECUTE && reading;
  wire pending_xfer = ref_state == EXECUTE || ref_state == BIN_PAYLOAD;
  wire all_payload = !binary || !writing || payload_count == length_count;
  wire [8:0] expected_tx_count = reading ?
    (binary ? length_count + {8'b0,request_ack} : 9'd4) :
    {8'b0,(binary && request_ack)};
  wire [8:0] expected_bus_count = (reading || writing) ? length_count : 9'd0;
  wire complete = ref_state == EXECUTE && all_payload &&
    bus_count == expected_bus_count && tx_count == expected_tx_count &&
    !tx_in_flight && !tx_busy;
  wire [15:0] bus_address = expected_address +
    ((binary && !hold_address) ? {7'b0,bus_count} : 16'd0);

  logic [7:0] expected_tx;
  always_comb begin
    expected_tx = 8'h5a;
    if (reading && binary && tx_count < length_count) expected_tx = expected_read;
    if (reading && !binary) begin
      case (tx_count)
        0: expected_tx = ascii_hex(expected_read[7:4]);
        1: expected_tx = ascii_hex(expected_read[3:0]);
        2: expected_tx = 8'h0d;
        default: expected_tx = 8'h0a;
      endcase
    end
  end

  bit first_sample = 1;
  bit reset_history;
  always @(posedge clock) begin
    first_sample <= 0;
    reset_history <= !reset;
  end
  initial begin
    if (DUT_AW != 16) $error("uart2bus_sva requires AW=16");
  end

  always @(posedge clock or posedge reset) begin
    if (reset) begin
      ref_state <= WAIT_CMD;
      binary <= 0;
      write_command <= 0;
      request_ack <= 0;
      hold_address <= 0;
      opcode <= 0;
      expected_address <= 0;
      expected_write <= 0;
      expected_read <= 0;
      length_count <= 0;
      bus_count <= 0;
      tx_count <= 0;
      payload_count <= 0;
      read_sample_valid <= 0;
      tx_in_flight <= 0;
    end else begin
      if (tx_end_p) tx_in_flight <= 0;
      if (new_tx_data) tx_in_flight <= 1;
      if (pending_xfer && xfer) bus_count <= bus_count + 9'd1;
      if (read_flow && read_sample_valid) expected_read <= int_rd_data;
      read_sample_valid <= read_flow && int_read;
      if (pending_xfer && new_tx_data) tx_count <= tx_count + 9'd1;
      if (complete) ref_state <= WAIT_CMD;
      if (new_rx_data) begin
        case (ref_state)
          WAIT_CMD: if (quiet) begin
            expected_address <= 0;
            expected_write <= 0;
            payload_count <= 0;
            bus_count <= 0;
            tx_count <= 0;
            binary <= rx_data == 0;
            write_command <= write_letter;
            request_ack <= 0;
            hold_address <= 0;
            length_count <= 9'd1;
            if (rx_data == 0) ref_state <= BIN_OPTIONS;
            else if (read_letter || write_letter) ref_state <= TEXT_WS;
            else if (!eol) ref_state <= BAD_LINE;
          end
          TEXT_WS: if (ws) ref_state <= TEXT_FIRST;
                   else ref_state <= eol ? WAIT_CMD : BAD_LINE;
          TEXT_FIRST: if (hex_byte) begin
            if (write_command) begin
              expected_write <= {4'b0,hex_value(rx_data)};
              ref_state <= TEXT_DATA;
            end else begin
              expected_address <= {12'b0,hex_value(rx_data)};
              ref_state <= TEXT_ADDR;
            end
          end else if (!ws) ref_state <= eol ? WAIT_CMD : BAD_LINE;
          TEXT_DATA: if (ws) ref_state <= TEXT_ADDR_FIRST;
                     else if (hex_byte) expected_write <= {expected_write[3:0],hex_value(rx_data)};
                     else ref_state <= eol ? WAIT_CMD : BAD_LINE;
          TEXT_ADDR_FIRST: if (hex_byte) begin
            expected_address <= {12'b0,hex_value(rx_data)};
            ref_state <= TEXT_ADDR;
          end else if (!ws) ref_state <= eol ? WAIT_CMD : BAD_LINE;
          TEXT_ADDR: if (eol) ref_state <= EXECUTE;
                     else if (hex_byte) expected_address <= {expected_address[11:0],hex_value(rx_data)};
                     else ref_state <= BAD_LINE;
          BAD_LINE: if (eol) ref_state <= WAIT_CMD;
          BIN_OPTIONS: begin
            opcode <= rx_data[5:4];
            hold_address <= rx_data[1];
            request_ack <= rx_data[0];
            if (rx_data[5:4] == 0) ref_state <= EXECUTE;
            else if (rx_data[5:4] == 3) ref_state <= WAIT_CMD;
            else ref_state <= BIN_HI;
          end
          BIN_HI: begin
            expected_address[15:8] <= rx_data;
            ref_state <= BIN_LO;
          end
          BIN_LO: begin
            expected_address[7:0] <= rx_data;
            ref_state <= BIN_LENGTH;
          end
          BIN_LENGTH: begin
            length_count <= rx_data == 0 ? 9'd256 : {1'b0,rx_data};
            ref_state <= opcode == 2 ? BIN_PAYLOAD : EXECUTE;
          end
          BIN_PAYLOAD: begin
            expected_write <= rx_data;
            payload_count <= payload_count + 9'd1;
            if (payload_count + 9'd1 == length_count) ref_state <= EXECUTE;
          end
          default: ;
        endcase
      end
    end
  end

  property read_grant;
    (read_req && int_req && int_gnt) |->
      (((GRANT_STROBE_SAME_CYCLE && int_read && !int_write) ##1 !int_read) or
       ((!GRANT_STROBE_SAME_CYCLE) ##1 (int_read && !int_write) ##1 !int_read));
  endproperty
  property write_grant;
    (write_req && int_req && int_gnt) |->
      (((GRANT_STROBE_SAME_CYCLE && int_write && !int_read) ##1 !int_write) or
       ((!GRANT_STROBE_SAME_CYCLE) ##1 (int_write && !int_read) ##1 !int_write));
  endproperty
  wire coherent_bus = bus_count < expected_bus_count && int_address == bus_address &&
    (reading ? int_read && !int_write :
      int_write && !int_read && bus_count < payload_count + {8'b0,!binary} &&
      int_wr_data == expected_write);
  wire coherent_tx = tx_count < expected_tx_count && tx_data == expected_tx &&
    (!tx_in_flight || tx_end_p) &&
    ((!reading || (binary && tx_count >= length_count)) ? bus_count == expected_bus_count :
     (!binary ? bus_count == 1 : tx_count < bus_count));

  bit command_matches;
  bit text_style_matches;
  bit lower_case_command;
  bit [8:0] separator_count;
  bit [10:0] states_seen;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      command_matches <= 1;
      text_style_matches <= 0;
      lower_case_command <= 0;
      separator_count <= 0;
      states_seen <= 0;
    end else begin
      case (main_sm)
        MAIN_IDLE: states_seen[0] <= 1;
        MAIN_WHITE1: states_seen[1] <= 1;
        MAIN_DATA: states_seen[2] <= 1;
        MAIN_WHITE2: states_seen[3] <= 1;
        MAIN_ADDR: states_seen[4] <= 1;
        MAIN_EOL: states_seen[5] <= 1;
        MAIN_BIN_CMD: states_seen[6] <= 1;
        MAIN_BIN_ADRH: states_seen[7] <= 1;
        MAIN_BIN_ADRL: states_seen[8] <= 1;
        MAIN_BIN_LEN: states_seen[9] <= 1;
        MAIN_BIN_DATA: states_seen[10] <= 1;
        default: ;
      endcase
      if (pending_xfer && ((xfer && !coherent_bus) || (new_tx_data && !coherent_tx)))
        command_matches <= 0;
      if (new_rx_data && ref_state == WAIT_CMD && quiet) begin
        command_matches <= bus_idle && !new_tx_data;
        text_style_matches <= (read_letter || write_letter) && main_sm == MAIN_IDLE;
        lower_case_command <= rx_data == 8'h72 || rx_data == 8'h77;
        separator_count <= 0;
      end
      if (new_rx_data && ref_state inside {TEXT_WS,TEXT_FIRST,TEXT_DATA,TEXT_ADDR_FIRST,TEXT_ADDR}) begin
        if ((ws && rx_data != (lower_case_command ? 8'h09 : 8'h20)) ||
            (eol && rx_data != (lower_case_command ? 8'h0a : 8'h0d)) ||
            (hex_byte && (lower_case_command ? rx_data inside {[8'h41:8'h46]} :
               rx_data inside {[8'h61:8'h66]}))) text_style_matches <= 0;
        if ((ref_state inside {TEXT_WS,TEXT_FIRST}) && ws && separator_count != 9'h1ff)
          separator_count <= separator_count + 9'd1;
      end
    end
  end
  wire checked_completion = complete && command_matches && main_sm == MAIN_IDLE;
  wire mixed_nibbles = (expected_read[7:4] < 10) != (expected_read[3:0] < 10);

  sequence next_rx_byte;
    (!new_rx_data)[*0:$] ##1 new_rx_data;
  endsequence

  sequence nop_start;
    (ref_state == WAIT_CMD && quiet && new_rx_data && rx_data == 0)
      ##1 ((!new_rx_data)[*0:$] ##1 (new_rx_data && rx_data[5:4] == 0));
  endsequence


  localparam logic [2:0] TX_HI_NIB = 3'b001, TX_LO_NIB = 3'b100,
    TX_CHAR_CR = 3'b101, TX_CHAR_LF = 3'b110;
  wire text_parse = main_sm inside {MAIN_WHITE1,MAIN_DATA,MAIN_WHITE2,MAIN_ADDR};
  wire reset_ok = {main_sm,tx_sm,bin_byte_count,int_req,int_read,int_write,new_tx_data} == '0;
  wire options = new_rx_data && main_sm == MAIN_BIN_CMD;
  wire bin_len = new_rx_data && main_sm == MAIN_BIN_LEN;
  wire bin_payload = new_rx_data && main_sm == MAIN_BIN_DATA && bin_write_op;
  wire read_next = bin_read_op && tx_end_p && !bin_last_byte;
  wire req_start = (main_sm == MAIN_ADDR && new_rx_data && !hex_byte && (read_op || write_op)) ||
                   (bin_len && bin_read_op) || bin_payload || read_next;
  wire valid_options = rx_data[5:4] != 3 && {rx_data[7:6],rx_data[3:2]} == 0;
  wire last_read = binary && reading && read_flow && tx_count + 9'd1 == length_count;
  wire last_write = binary && writing && payload_byte && payload_count + 9'd1 == length_count;
  wire overflow_address = ({1'b0,expected_address} +
    (rx_data == 0 ? 17'd255 : {9'b0,rx_data} - 17'd1)) > 17'h0ffff;
  wire command_start = new_rx_data && main_sm == MAIN_IDLE &&
    (read_letter || write_letter || rx_data == 0);
  wire invalid_idle = new_rx_data && main_sm == MAIN_IDLE && !read_letter && !write_letter && !eol && rx_data != 0;
  wire invalid_field = new_rx_data && text_parse && !hex_byte && !eol &&
                        (!ws || main_sm == MAIN_ADDR);
  wire intended_bad_line = invalid_idle || invalid_field;
  wire stalled = int_req && !int_gnt;
  wire reset_activity = text_parse || main_sm inside {MAIN_BIN_CMD,MAIN_BIN_ADRH,MAIN_BIN_ADRL,MAIN_BIN_LEN,MAIN_BIN_DATA}
                        || stalled || int_read || tx_busy || tx_sm != TX_IDLE;
  bit [2:0] address_digits, data_digits;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      address_digits <= 0;
      data_digits <= 0;
    end else if (new_rx_data) begin
      if (main_sm == MAIN_IDLE) begin
        address_digits <= 0;
        data_digits <= 0;
      end
      if (hex_byte && main_sm inside {MAIN_WHITE2,MAIN_ADDR} && address_digits != 7)
        address_digits <= address_digits + 3'd1;
      if (hex_byte && main_sm inside {MAIN_WHITE1,MAIN_DATA} && data_digits != 7)
        data_digits <= data_digits + 3'd1;
    end
  end
  sequence bad_recovery;
    intended_bad_line ##1 (main_sm == MAIN_EOL && new_rx_data && !eol)[->1]
      ##1 (main_sm == MAIN_EOL && new_rx_data && eol)[->1] ##[1:$] command_start;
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
