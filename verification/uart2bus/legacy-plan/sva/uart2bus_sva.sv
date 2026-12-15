module uart2bus_sva #(
  parameter integer DUT_AW = 16,
  parameter bit IMMEDIATE_GRANT = 0,
  parameter bit SERIAL_COMMANDS = 0,
  parameter bit FAIR_GRANT = 0, FAIR_TX = 0,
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
  input logic tx_end_p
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

  // ENV: ENV-1.
  m_ENV_1: assume property (@(posedge clock) (first_sample |-> reset) and (reset |-> s_eventually !reset));

  // ENV: ENV-2. DEPENDS ON Q21.
  m_ENV_2: assume property (@(posedge clock) !reset |=> !reset);

  // ENV: ENV-4. DEPENDS ON Q6, Q22.
  m_ENV_4: assume property (@(posedge clock) disable iff (reset)
    new_rx_data |=> !new_rx_data);

  // ENV: ENV-5. DEPENDS ON Q19.
  m_ENV_5: assume property (@(posedge clock) (reset |-> !tx_busy) and (!reset && !tx_busy |=> tx_busy == $past(new_tx_data)));

  // ENV: ENV-6.
  m_ENV_6: assume property (@(posedge clock) disable iff (reset)
    FAIR_TX && tx_busy |-> s_eventually !tx_busy);

  // ENV: ENV-7.
  m_ENV_7: assume property (@(posedge clock) disable iff (reset)
    FAIR_GRANT && int_req |-> s_eventually int_gnt);

  // ENV: ENV-9.
  m_ENV_9: assume property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT |-> int_gnt);

  // ENV: ENV-10. DEPENDS ON Q7, Q18.
  m_ENV_10: assume property (@(posedge clock) disable iff (reset)
    SERIAL_COMMANDS |-> (!new_rx_data || (!(int_req || xfer || new_tx_data || tx_busy) && ref_state != EXECUTE)));

  // ENV: ENV-11. DEPENDS ON Q8, Q9.
  m_ENV_11: assume property (@(posedge clock) disable iff (reset)
    VALID_TEXT && new_rx_data |-> !(invalid_text || (ref_state inside {TEXT_WS,TEXT_FIRST,TEXT_DATA,TEXT_ADDR_FIRST} && eol)));

  // ENV: ENV-12. DEPENDS ON Q11.
  m_ENV_12: assume property (@(posedge clock) disable iff (reset)
    DEFINED_BINARY && ref_state == BIN_OPTIONS && new_rx_data |-> rx_data[5:4] != 3);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q9.
  a_V_TXT_2: assert property (@(posedge clock) disable iff (reset)
    (ref_state inside {TEXT_WS,TEXT_FIRST,TEXT_ADDR} && !write_command && quiet |-> !read_req && !int_req)
    and (good_text_eol && !write_command && quiet |=> read_req && int_req && addr_param == expected_address));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3.
  a_V_TXT_3: assert property (@(posedge clock) disable iff (reset)
    ref_state == EXECUTE && !binary && !write_command |-> (read_grant and (int_read |-> int_address == expected_address && bus_count == 0)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q8, Q9.
  a_V_TXT_4: assert property (@(posedge clock) disable iff (reset)
    (ref_state inside {TEXT_WS,TEXT_FIRST,TEXT_DATA,TEXT_ADDR_FIRST,TEXT_ADDR} && write_command |-> !write_req && !int_req)
    and (good_text_eol && write_command |=> write_req && int_req && !read_req && addr_param == expected_address && data_param == expected_write));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3.
  a_V_TXT_5: assert property (@(posedge clock) disable iff (reset)
    ref_state == EXECUTE && !binary && write_command |-> (write_grant and (int_write |-> coherent_bus && bus_count == 0)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q8, Q9.
  // The independent decoder normalizes all accepted letters, hex case and delimiters to the same value.
  a_V_TXT_7: assert property (@(posedge clock) disable iff (reset)
    good_text_eol |=> addr_param == expected_address && (!write_command || data_param == expected_write));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_V_TXT_8: assert property (@(posedge clock) disable iff (reset)
    !new_rx_data && quiet |=> $stable({main_sm,addr_param,data_param}) && !int_req);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q8, Q9, Q10.
  a_V_TXT_10: assert property (@(posedge clock) disable iff (reset)
    (new_rx_data && ref_state == TEXT_ADDR && hex_byte |=> addr_param == expected_address)
    and (new_rx_data && ref_state == TEXT_DATA && hex_byte |=> data_param == expected_write)
    and (invalid_text && quiet |=> main_sm == MAIN_EOL));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q12.
  a_V_BIN_2: assert property (@(posedge clock) disable iff (reset)
    (new_rx_data && ref_state == BIN_LO |=> addr_param == expected_address)
    and (binary && pending_xfer && xfer && bus_count == 0 |-> int_address == expected_address));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q14.
  a_V_BIN_7: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && xfer && bus_address != 16'hffff |-> int_address == bus_address && addr_param == bus_address);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_V_BIN_8: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && hold_address && xfer |-> int_address == expected_address && addr_param == expected_address);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q14.
  // Candidate expects 16-bit wrap before the next strobe.
  a_V_BIN_17: assert property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && !hold_address && bus_count != 0 && bus_address == 0 && xfer |-> int_address == 0 && addr_param == 0);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_V_INT_1: assert property (@(posedge clock) disable iff (reset)
    (xfer |-> int_address == addr_param) and (int_write |-> int_wr_data == data_param));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q4.
  a_PLAN_016: assert property (@(posedge clock) disable iff (reset)
    int_req && !int_gnt && !new_rx_data |=> $stable({int_address,addr_param}));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q14.
  c_COV_19: cover property (@(posedge clock) disable iff (reset)
    (binary && pending_xfer && !hold_address && xfer && coherent_bus && int_address == 16'hffff && bus_count + 9'd1 < length_count)
      ##1 ((pending_xfer && !xfer)[*0:$]
      ##1 (pending_xfer && xfer && coherent_bus && int_address == 0)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  c_PLAN_018: cover property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && xfer && expected_address != 0 && int_address == expected_address && int_address == addr_param);

  // ENV: ENV-1, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q2.
  // Checks settled reset with clock low and before the next active edge.
  a_V_RST_2: assert property (@(negedge clock) reset |-> main_sm == MAIN_IDLE && tx_sm == TX_IDLE && bin_byte_count == 0 && bus_idle && !new_tx_data);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q18.
  // Checks decoded length at strobe and completion. E2E checks add completion liveness.
  a_V_BIN_3: assert property (@(posedge clock) disable iff (reset)
    (binary && pending_xfer && xfer |-> bus_count < length_count)
    and (binary && complete && (reading || writing) |-> bus_count == length_count));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q15, Q18.
  a_V_BIN_5: assert property (@(posedge clock) disable iff (reset)
    (binary && read_flow && int_read |-> coherent_bus)
    and (binary && read_flow && $rose(read_req) && bus_count != 0 |-> tx_count == bus_count && (!tx_in_flight || tx_end_p) && bus_count < length_count)
    and (binary && read_flow && tx_end_p && tx_count == bus_count && bus_count < length_count |-> s_eventually (read_req && int_req)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q3, Q7, Q13.
  a_V_BIN_6: assert property (@(posedge clock) disable iff (reset)
    (payload_byte |=> data_param == expected_write && write_req && int_req && !read_req)
    and (binary && pending_xfer && writing |-> (write_grant and !int_read
    and (int_write |-> coherent_bus))));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q3, Q14, Q15, Q18.
  a_V_E2E_3: assert property (@(posedge clock) disable iff (reset)
    (length_byte && opcode == 1 |=> s_eventually (complete && main_sm == MAIN_IDLE))
    and (binary && read_flow && xfer |-> coherent_bus)
    and (binary && read_flow && new_tx_data |-> coherent_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q3, Q13, Q14, Q18.
  a_V_E2E_4: assert property (@(posedge clock) disable iff (reset)
    (payload_byte && payload_count + 9'd1 == length_count |=> s_eventually (complete && main_sm == MAIN_IDLE))
    and (binary && pending_xfer && writing && xfer |-> coherent_bus)
    and (binary && pending_xfer && writing && new_tx_data |-> coherent_tx && all_payload));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q12.
  // Five-byte NOP candidate. The principal NOP model completes after the options byte.
  a_PLAN_028: assert property (@(posedge clock) disable iff (reset)
    nop_start |-> (bus_idle) throughout (next_rx_byte ##1 next_rx_byte ##1 next_rx_byte ##1 1'b1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_11: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 1 && length_count == 1 && !request_ack && bus_count == 1 && tx_count == 1);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_12: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 1 && length_count >= 2 && !hold_address && request_ack);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_13: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 1 && length_count >= 2 && hold_address && !request_ack);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_14: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 2 && length_count == 1 && !request_ack);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_15: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 2 && length_count >= 2 && !hold_address && request_ack);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_16: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 2 && length_count >= 2 && hold_address && !request_ack);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_17: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && (reading || writing) && length_count == 256 && bus_count == 256);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_COV_18: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && (reading || writing) && length_count == 255 && bus_count == 255);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  c_PLAN_047: cover property (@(posedge clock) disable iff (reset)
    !binary && pending_xfer && writing && int_write && expected_write != 0 && coherent_bus);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  c_PLAN_048: cover property (@(posedge clock) disable iff (reset)
    (binary && pending_xfer && writing && int_write && coherent_bus && data_param == int_wr_data && bus_count == 0)
      ##[1:$] (binary && pending_xfer && writing && int_write && coherent_bus && data_param == int_wr_data && bus_count == 1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q3, Q4, Q16.
  a_V_BUS_8: assert property (@(posedge clock) disable iff (reset)
    (xfer |-> int_address == addr_param) and (int_write |-> int_wr_data == data_param));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-7, ENV-8. DEPENDS ON Q1, Q3, Q9, Q18.
  a_V_E2E_1: assert property (@(posedge clock) disable iff (reset)
    (good_text_eol && !write_command |=> s_eventually (complete && main_sm == MAIN_IDLE))
    and (!binary && read_flow && xfer |-> coherent_bus)
    and (!binary && read_flow && new_tx_data |-> coherent_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-7, ENV-8. DEPENDS ON Q1, Q3, Q8, Q9, Q18.
  a_V_E2E_2: assert property (@(posedge clock) disable iff (reset)
    (good_text_eol && write_command |=> s_eventually (complete && main_sm == MAIN_IDLE))
    and (!binary && pending_xfer && writing && xfer |-> coherent_bus)
    and (!binary && pending_xfer && writing |-> !new_tx_data));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q9, Q16.
  a_PLAN_064: assert property (@(posedge clock) disable iff (reset)
    (ref_state inside {TEXT_ADDR_FIRST,TEXT_ADDR} && new_rx_data && hex_byte |-> data_in_hex_range && data_nibble == hex_value(rx_data))
    and (ref_state inside {TEXT_ADDR_FIRST,TEXT_ADDR} && new_rx_data && hex_byte |=> addr_param == expected_address));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q9.
  c_COV_2: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && text_style_matches && !lower_case_command);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q9.
  c_COV_3: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && reading && text_style_matches && lower_case_command && separator_count >= 2 && mixed_nibbles);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q8, Q9.
  c_COV_4: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && writing && text_style_matches && !lower_case_command);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q8, Q9.
  c_COV_5: cover property (@(posedge clock) disable iff (reset)
    checked_completion && !binary && writing && text_style_matches && lower_case_command);

  // ENV: ENV-1, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  a_V_RST_4: assert property (@(posedge clock) disable iff (reset)
    $fell(reset) |-> (!new_rx_data && !xfer && !new_tx_data && !int_req && main_sm == MAIN_IDLE) until new_rx_data);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q3.
  a_V_BUS_4: assert property (@(posedge clock) disable iff (reset)
    read_grant);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q3, Q5.
  a_V_BUS_5: assert property (@(posedge clock) disable iff (reset)
    (int_read |-> (GRANT_STROBE_SAME_CYCLE ? read_req && int_req && int_gnt : $past(read_req && int_req && int_gnt)))
    and (int_write |-> (GRANT_STROBE_SAME_CYCLE ? write_req && int_req && int_gnt : $past(write_req && int_req && int_gnt))));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q5.
  a_V_BUS_6: assert property (@(posedge clock) disable iff (reset)
    !(int_read && int_write) && !(read_req && write_req));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q3.
  a_V_BUS_7: assert property (@(posedge clock) disable iff (reset)
    (write_grant and read_grant) and (int_req && int_gnt |=> !int_req));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q16.
  // The read-return register is checked after the documented data-sampling cycle. TX formatting has separate checks.
  a_V_BUS_9: assert property (@(posedge clock) disable iff (reset)
    int_read |=> read_done ##1 (read_data_s == $past(int_rd_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-9. DEPENDS ON Q1, Q3.
  a_V_BUS_10: assert property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT |-> (read_grant and write_grant));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q3.
  a_V_BUS_11: assert property (@(posedge clock) disable iff (reset)
    int_req && !int_gnt |-> (!xfer && int_req) ##1 int_req);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q10.
  a_V_ERR_1: assert property (@(posedge clock) disable iff (reset)
    (invalid_text && quiet |=> main_sm == MAIN_EOL && bus_idle && !new_tx_data)
    and (text_error && !(new_rx_data && eol) |=> main_sm == MAIN_EOL && bus_idle && !new_tx_data));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q10.
  a_V_ERR_2: assert property (@(posedge clock) disable iff (reset)
    text_error && new_rx_data && eol |=> main_sm == MAIN_IDLE && quiet);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1.
  a_V_BIN_4: assert property (@(posedge clock) disable iff (reset)
    (length_byte && opcode == 1 |=> read_req && int_req) and (binary && read_flow |-> !int_write));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q12.
  a_V_BIN_9: assert property (@(posedge clock) disable iff (reset)
    binary && ref_state == EXECUTE && opcode == 0 |-> bus_idle);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q12, Q18.
  a_V_E2E_5: assert property (@(posedge clock) disable iff (reset)
    (new_rx_data && ref_state == BIN_OPTIONS && rx_data[5:4] == 0 |=> s_eventually (complete && main_sm == MAIN_IDLE))
    and (binary && ref_state == EXECUTE && opcode == 0 |-> bus_idle)
    and (binary && ref_state == EXECUTE && opcode == 0 && new_tx_data |-> coherent_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q7, Q12, Q18.
  // Any output must belong to the independently decoded command. Use the serialized environment for this full stream check.
  a_V_E2E_6: assert property (@(posedge clock) disable iff (reset)
    (xfer |-> (pending_xfer && coherent_bus)) and (new_tx_data |-> (pending_xfer && coherent_tx)));

  // ENV: ENV-1, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  c_COV_1: cover property (@(posedge clock) reset ##1 (!reset && main_sm == MAIN_IDLE && quiet));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q10.
  c_COV_6: cover property (@(posedge clock) disable iff (reset)
    new_rx_data && (read_letter || write_letter) && main_sm == MAIN_IDLE
      ##[1:$] invalid_text
      ##1 (main_sm == MAIN_EOL && quiet)
      ##[1:$] (new_rx_data && eol)
      ##1 (main_sm == MAIN_IDLE && quiet));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q3.
  c_COV_7: cover property (@(posedge clock) disable iff (reset)
    (int_req && !int_gnt)[*3] ##1 (int_req && int_gnt) ##[0:1] xfer);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-9. DEPENDS ON Q1, Q3.
  c_COV_8: cover property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT && int_req && int_gnt ##[0:1] int_read ##[1:$] (int_req && int_gnt) ##[0:1] int_write);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q7, Q18, Q22.
  c_COV_22: cover property (@(posedge clock) disable iff (reset)
    (checked_completion && !binary && reading)
      ##1 (quiet && new_rx_data && rx_data == 0)
      ##[1:$] (checked_completion && binary && reading)
      ##1 (quiet && new_rx_data && read_letter)
      ##[1:$] (checked_completion && !binary && reading && mixed_nibbles));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_V_BUS_1: assert property (@(posedge clock) disable iff (reset)
    int_req == (read_req || write_req));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_V_BUS_2: assert property (@(posedge clock) disable iff (reset)
    int_req && !int_gnt |=> int_req);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3.
  a_V_BUS_3: assert property (@(posedge clock) disable iff (reset)
    write_grant);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q11, Q12.
  a_V_BIN_14: assert property (@(posedge clock) disable iff (reset)
    (new_rx_data && ref_state == BIN_OPTIONS |-> !int_req)
    and (length_byte && opcode == 1 |=> read_req && int_req)
    and (length_byte && opcode == 2 |=> !int_req)
    and (binary && ref_state == EXECUTE && opcode == 0 |-> bus_idle));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q15.
  a_V_BIN_18: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && $rose(read_req) && bus_count != 0 |-> tx_count == bus_count && (!tx_in_flight || tx_end_p) && bus_count < length_count);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q12.
  c_COV_9: cover property (@(posedge clock) disable iff (reset)
    checked_completion && binary && opcode == 0 && !request_ack && bus_count == 0 && tx_count == 0);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q12.
  c_COV_10: cover property (@(posedge clock) disable iff (reset)
    (binary && opcode == 0 && request_ack && new_tx_data && tx_data == 8'h5a && bus_idle) ##[1:$] (checked_completion && bus_count == 0 && tx_count == 1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q13, Q18.
  a_V_BIN_16: assert property (@(posedge clock) disable iff (reset)
    binary && ref_state == EXECUTE && writing && request_ack && bus_count == length_count |-> s_eventually (new_tx_data && coherent_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  a_V_TXT_1: assert property (@(posedge clock) disable iff (reset)
    main_sm == MAIN_IDLE && new_rx_data && (read_letter || write_letter) |=> main_sm != MAIN_IDLE && !main_sm[3]);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q8, Q9.
  a_V_TXT_9: assert property (@(posedge clock) disable iff (reset)
    (new_rx_data && ref_state == TEXT_WS && ws |=> main_sm != MAIN_IDLE && !main_sm[3])
    and (good_text_eol |=> int_req && (read_req != write_req)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q10.
  a_V_ERR_3: assert property (@(posedge clock) disable iff (reset)
    (invalid_text |=> bus_idle && !new_tx_data) and (text_error && new_rx_data && eol |=> main_sm == MAIN_IDLE && bus_idle));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q12, Q17.
  a_V_BIN_1: assert property (@(posedge clock) disable iff (reset)
    (new_rx_data && ref_state == WAIT_CMD && quiet && rx_data == 0 |=> main_sm == MAIN_BIN_CMD)
    and (new_rx_data && ref_state == BIN_OPTIONS && (rx_data[5:4] inside {2'd1,2'd2}) |=> main_sm == MAIN_BIN_ADRH)
    and (new_rx_data && ref_state == BIN_HI |=> main_sm == MAIN_BIN_ADRL)
    and (new_rx_data && ref_state == BIN_LO |=> main_sm == MAIN_BIN_LEN)
    and (length_byte && opcode == 2 |=> main_sm == MAIN_BIN_DATA));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  a_V_BIN_13: assert property (@(posedge clock) disable iff (reset)
    main_sm != MAIN_IDLE && new_rx_data && rx_data == 0 |=> main_sm != MAIN_BIN_CMD);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q12, Q18.
  a_V_BIN_15: assert property (@(posedge clock) disable iff (reset)
    binary && ref_state == EXECUTE && opcode == 0 |-> (bus_idle and s_eventually (complete && main_sm == MAIN_IDLE)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q17, Q18.
  // Checks state membership; transition and completion checks are separate.
  a_V_INT_2: assert property (@(posedge clock) disable iff (reset)
    main_sm inside {MAIN_IDLE,MAIN_WHITE1,MAIN_DATA,MAIN_WHITE2,MAIN_ADDR,MAIN_EOL,MAIN_BIN_CMD,MAIN_BIN_ADRH,MAIN_BIN_ADRL,MAIN_BIN_LEN,MAIN_BIN_DATA});

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q17.
  c_COV_23: cover property (@(posedge clock) disable iff (reset)
    &states_seen);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-11. DEPENDS ON Q1, Q18.
  a_V_TXT_6: assert property (@(posedge clock) disable iff (reset)
    ref_state == EXECUTE && !binary && write_command |-> !new_tx_data);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-6, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q12, Q18, Q19.
  a_V_BIN_10: assert property (@(posedge clock) disable iff (reset)
    (binary && ref_state == EXECUTE && opcode == 0 && new_tx_data |-> request_ack && tx_count == 0 && tx_data == 8'h5a)
    and (binary && ref_state == EXECUTE && opcode == 0 && request_ack |-> s_eventually complete));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q15, Q18, Q19.
  a_V_BIN_11: assert property (@(posedge clock) disable iff (reset)
    (binary && read_flow && new_tx_data && tx_count >= length_count |-> coherent_tx)
    and (binary && read_flow && request_ack && tx_count == length_count && tx_end_p |-> s_eventually (new_tx_data && tx_data == 8'h5a)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10, ENV-12. DEPENDS ON Q1, Q13, Q18, Q19.
  a_V_BIN_12: assert property (@(posedge clock) disable iff (reset)
    (binary && pending_xfer && writing && new_tx_data |-> all_payload && coherent_tx)
    and (binary && ref_state == EXECUTE && writing && request_ack && bus_count == length_count |-> s_eventually complete));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10. DEPENDS ON Q1, Q16, Q18, Q19.
  a_V_TX_1: assert property (@(posedge clock) disable iff (reset)
    (!binary && read_flow && new_tx_data |-> coherent_tx) and (!binary && read_flow && int_read |-> s_eventually complete));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10. DEPENDS ON Q1, Q16.
  a_V_TX_2: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && new_tx_data && tx_count < length_count |-> coherent_tx);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10. DEPENDS ON Q1, Q15, Q19.
  a_V_TX_4: assert property (@(posedge clock) disable iff (reset)
    pending_xfer && new_tx_data && tx_count != 0 |-> !tx_in_flight || tx_end_p);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10. DEPENDS ON Q1, Q16.
  a_V_TX_5: assert property (@(posedge clock) disable iff (reset)
    !binary && read_flow && new_tx_data && tx_count < 2 |-> tx_data inside {[8'h30:8'h39],[8'h41:8'h46]});

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q15, Q19.
  a_V_TX_6: assert property (@(posedge clock) disable iff (reset)
    pending_xfer && new_tx_data |-> coherent_tx && !tx_busy);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q19.
  c_COV_21: cover property (@(posedge clock) disable iff (reset)
    new_tx_data ##1 tx_busy[*2:$] ##1 (tx_end_p && !tx_busy) ##[1:$] new_tx_data);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q16.
  a_PLAN_290: assert property (@(posedge clock) disable iff (reset)
    read_flow && bus_count != 0 && !int_read && !read_sample_valid && !$past(read_sample_valid) && !complete |=> $stable(read_data_s));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8, ENV-10. DEPENDS ON Q1, Q15, Q16.
  a_PLAN_291: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && int_read && bus_count > 0 && length_count >= 2 |=> read_done ##1 (read_data_s == $past(int_rd_data)));

  // ENV: ENV-1, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q2, Q16.
  // Checks the reset observation; quiescence for post-reset commands is covered by V-RST-4.
  a_PLAN_292: assert property (@(negedge clock) reset |-> !new_tx_data);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_PLAN_293: cover property (@(posedge clock) disable iff (reset)
    (!binary && read_flow && read_done) ##1 (read_data_s == $past(int_rd_data))
      ##[0:$] (checked_completion && !binary && reading));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_PLAN_294: cover property (@(posedge clock) disable iff (reset)
    (binary && read_flow && read_done) ##1 (read_data_s == $past(int_rd_data))
      ##[0:$] (binary && read_flow && new_tx_data && tx_count < length_count && tx_data == read_data_s && coherent_tx));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  c_PLAN_295: cover property (@(posedge clock) disable iff (reset)
    (binary && read_flow && request_ack && length_count >= 2 && tx_count == 0 && new_tx_data && coherent_tx)
      ##[1:$] (binary && read_flow && request_ack && tx_count == 1 && new_tx_data && coherent_tx && tx_data != $past(tx_data))
      ##[1:$] (checked_completion && binary && reading && request_ack));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q15, Q16.
  a_PLAN_299: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && read_done |-> (!int_read until !read_done));

  // ENV: ENV-1, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q2, Q16.
  a_PLAN_300: assert property (@(posedge clock) disable iff (reset)
    $fell(reset) |-> !read_done until int_read);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3, Q16.
  a_PLAN_301: assert property (@(posedge clock) disable iff (reset)
    read_req && int_req && !int_gnt && !int_read && !read_sample_valid |=> !read_done);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8, ENV-9. DEPENDS ON Q1, Q3, Q16.
  a_PLAN_302: assert property (@(posedge clock) disable iff (reset)
    IMMEDIATE_GRANT && int_read |=> read_done ##1 (read_data_s == $past(int_rd_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q16.
  a_PLAN_303: assert property (@(posedge clock) disable iff (reset)
    binary && read_flow && length_count >= 2 && int_read |=> read_done ##1 (read_data_s == $past(int_rd_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3, Q16.
  // Checks the returned byte after the documented sampling cycle.
  c_V_BUS_9: cover property (@(posedge clock) disable iff (reset)
    (good_text_eol && !write_command)
      ##[1:$] (int_req && int_gnt)
      ##[0:1] (int_read && !binary && read_flow && coherent_bus)
      ##1 (!int_read && read_done)
      ##1 (read_data_s == $past(int_rd_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1, Q15, Q16.
  c_PLAN_305: cover property (@(posedge clock) disable iff (reset)
    (binary && read_flow && length_count >= 2 && int_read)
      ##1 read_done ##1 (read_data_s == $past(int_rd_data))
      ##[0:$] new_tx_data
      ##[1:$] tx_end_p
      ##[1:$] int_read
      ##1 read_done ##1 (read_data_s == $past(int_rd_data)));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8, ENV-12. DEPENDS ON Q1, Q12.
  // Five-byte NOP candidate. The principal NOP model completes after the options byte.
  a_PLAN_316: assert property (@(posedge clock) disable iff (reset)
    nop_start |-> (!read_req && !int_read) throughout (next_rx_byte ##1 next_rx_byte ##1 next_rx_byte ##1 1'b1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-8. DEPENDS ON Q1, Q3.
  c_PLAN_317: cover property (@(posedge clock) disable iff (reset)
    (read_req && int_req && !int_gnt) ##[1:$] (int_req && int_gnt) ##[0:1] int_read ##1 !int_read);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-5, ENV-8. DEPENDS ON Q1.
  a_PLAN_336: assert property (@(posedge clock) disable iff (reset)
    text_error |-> !new_tx_data);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_V_TX_3: assert property (@(posedge clock) disable iff (reset)
    reset_history |-> tx_end_p == ($past(tx_busy) && !tx_busy));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1.
  a_PLAN_347: assert property (@(posedge clock) $fell(reset) && !tx_busy |-> !tx_end_p until $rose(tx_busy));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3.
  a_PLAN_378: assert property (@(posedge clock) disable iff (reset)
    write_req && !int_gnt |=> write_req && int_req && (!int_write || int_gnt));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q12.
  // Five-byte NOP candidate. The principal NOP model completes after the options byte.
  a_PLAN_379: assert property (@(posedge clock) disable iff (reset)
    nop_start |-> (!write_req && !int_write) throughout (next_rx_byte ##1 next_rx_byte ##1 next_rx_byte ##1 1'b1));

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3.
  c_PLAN_380: cover property (@(posedge clock) disable iff (reset)
    (!binary && pending_xfer && write_req && int_req && !int_gnt) ##[1:$] (int_req && int_gnt) ##[0:1] int_write ##1 !int_write);

  // ENV: ENV-1, ENV-2, ENV-3, ENV-4, ENV-8. DEPENDS ON Q1, Q3.
  c_PLAN_381: cover property (@(posedge clock) disable iff (reset)
    binary && pending_xfer && writing && write_req && int_req ##[0:$] (int_req && int_gnt) ##[0:1] int_write);
endmodule
