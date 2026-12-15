// Property module for uart_parser (AW=16). Bound into every uart_parser instance by uart_parser_bind.sv.
// Every port and internal signal of uart_parser is an INPUT here, with the width from
// 03_rtl_structure/rtl_structure.txt; the bind connects them by name (.*). Write assertions, assumptions
// and covers below the port list. Do not add outputs and do not drive anything.
module uart_parser_props (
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
  input logic read_op,
  input logic write_op,
  input logic data_in_hex_range,
  input logic [7:0] data_param,
  input logic [15:0] addr_param,
  input logic [3:0] data_nibble,
  input logic read_done,
  input logic read_done_s,
  input logic [7:0] read_data_s,
  input logic [3:0] tx_nibble,
  input logic [7:0] tx_char,
  input logic [2:0] tx_sm,
  input logic s_tx_busy,
  input logic bin_read_op,
  input logic bin_write_op,
  input logic addr_auto_inc,
  input logic send_stat_flag,
  input logic [7:0] bin_byte_count,
  input logic bin_last_byte,
  input logic tx_end_p
);

  // Active edges sample RX and the bus. ENV-1 is applied by the reset sequence in Tcl.
  default clocking cb @(posedge clock); endclocking
  default disable iff (reset);
  ENV_2: assume property (new_rx_data |=> !new_rx_data);
  // A transmitter can take an arbitrary number of cycles to start and finish.
  // Track launches accepted while the transmitter is ready.
  logic launch_pending, past_valid;
  always_ff @(posedge clock or posedge reset)
    if (reset) begin
      launch_pending <= 0;
      past_valid <= 0;
    end else begin
      past_valid <= 1;
      if (tx_busy) launch_pending <= 0;
      else if (new_tx_data) launch_pending <= 1;
    end
  ENV_3_cause: assume property (!tx_busy && !new_tx_data && !launch_pending |=> !tx_busy);
`ifdef UART_RATE
  // Reviewer’s line-rate model. A byte occupies 100 parser clocks in each UART direction.
  ENV_rate_rx: assume property (new_rx_data |=> !new_rx_data[*99]);
  ENV_rate_start: assume property (new_tx_data && !tx_busy |=> tx_busy);
  ENV_rate_duration: assume property ($rose(tx_busy) |-> tx_busy[*100] ##1 !tx_busy);
`endif
  ENV_3_accept: assume property (new_tx_data && !tx_busy |=> s_eventually tx_busy);
  ENV_3_finish: assume property (tx_busy |=> s_eventually !tx_busy);
  // ENV-4 fairness is used only in the separate command-completion run.
`ifdef COMPLETION
  ENV_4: assume property (int_req |-> s_eventually int_gnt);
`endif
  // ENV-5: int_rd_data is a free byte at the return edge. No hold-time assumption.
  // ENV-6/7: field and command predicates below qualify individual transactions.
  localparam IDLE=0, WS_DATA=1, DATA=2, WS_ADDR=3, ADDR=4, ERROR_EOL=5,
             CMD=8, HIGH_ADDR=9, LOW_ADDR=10, LENGTH=11, PAYLOAD=12;
  localparam TX_IDLE=0, HIGH_DIGIT=1, LOW_DIGIT=4, CR_SENT=5, LF_SENT=6;
  wire rx = new_rx_data;
  wire space_char = rx_data == " " || rx_data == 9;
  wire eol = rx_data == 13 || rx_data == 10;
  wire r_char = rx_data == "R" || rx_data == "r";
  wire w_char = rx_data == "W" || rx_data == "w";
  wire digit = rx_data inside {["0":"9"],["A":"F"],["a":"f"]};
  wire [3:0] nib = rx_data <= "9" ? rx_data[3:0] : rx_data[3:0]+4'd9;
  function automatic logic [7:0] ascii_hex(input logic [3:0] n);
    return n < 10 ? 8'h30+n : 8'h41+(n-10);
  endfunction
  wire text_phase = main_sm inside {WS_DATA, DATA, WS_ADDR, ADDR};
  wire cmd = rx && main_sm == CMD;
  wire nop = cmd && rx_data[5:4]==0;
  wire length_rx = rx && main_sm == LENGTH;
  wire payload_rx = rx && main_sm == PAYLOAD;
  wire term_rx = rx && main_sm == ADDR && eol;
  wire transfer = int_read || int_write;
  wire ack_byte = new_tx_data && tx_data == 8'h5a;
  wire bus_gap = !(transfer || new_tx_data);
  wire bus_quiet = !(int_req || transfer);
  wire command_ready = main_sm==IDLE && tx_sm==TX_IDLE && bus_quiet &&
    !(tx_busy || s_tx_busy || launch_pending || new_tx_data || read_done || read_done_s || bin_read_op || bin_write_op);
  wire reset_state = {main_sm,tx_sm,bin_byte_count,int_req,int_read,int_write,
    int_address,int_wr_data,new_tx_data,tx_data,read_done,read_done_s,read_data_s,
    addr_auto_inc,send_stat_flag,read_req,write_req,addr_param,data_param,
    bin_read_op,bin_write_op,read_op,write_op,s_tx_busy} == '0;

  // Falling-edge snapshot detects updates on the inactive clock edge.
  wire [95:0] regs_checked = {main_sm,tx_sm,bin_byte_count,int_req,int_read,int_write,
    int_address,int_wr_data,new_tx_data,tx_data,read_done,read_done_s,read_data_s,
    addr_auto_inc,send_stat_flag,read_req,write_req,addr_param,data_param,
    bin_read_op,bin_write_op,read_op,write_op,s_tx_busy};
  logic [$bits(regs_checked)-1:0] half_cycle;
  always_ff @(negedge clock or posedge reset)
    if (reset) half_cycle <= 0;
    else half_cycle <= regs_checked;

  // Reference fields are accumulated from qualified bytes, independently of DUT data registers.
  logic [15:0] frame_addr;
  logic [7:0] frame_data;
  logic increment, want_ack, frame_read, frame_write;
  logic [8:0] frame_length, received, issued, returned_bytes;
  logic [7:0] expected_return;
  always_ff @(posedge clock or posedge reset) begin
    if (reset) begin
      frame_addr<=0; frame_data<=0; increment<=0; want_ack<=0;
      frame_read<=0; frame_write<=0; frame_length<=0;
      received<=0; issued<=0; returned_bytes<=0; expected_return<=0;
    end else begin
      if (rx && main_sm==WS_ADDR && digit) frame_addr <= {12'b0,nib};
      if (rx && main_sm==ADDR && digit) frame_addr <= {frame_addr[11:0],nib};
      if (rx && main_sm==WS_DATA && digit) frame_data <= {4'b0,nib};
      if (rx && main_sm==DATA && digit) frame_data <= {frame_data[3:0],nib};
      if (rx && main_sm==HIGH_ADDR) frame_addr[15:8] <= rx_data;
      if (rx && main_sm==LOW_ADDR) frame_addr[7:0] <= rx_data;
      if (cmd) begin
        increment <= !rx_data[1]; want_ack <= rx_data[0];
        frame_read <= rx_data[5:4]==1; frame_write <= rx_data[5:4]==2;
      end
      if (length_rx) begin
        frame_length <= rx_data==0 ? 9'd256 : {1'b0,rx_data};
        received<=0; issued<=0; returned_bytes<=0;
      end else begin
        if (payload_rx) received <= received+1'b1;
        if (transfer) issued <= issued+1'b1;
        if (new_tx_data) returned_bytes <= returned_bytes+1'b1;
      end
      if (read_done) expected_return <= int_rd_data;
    end
  end
  wire [15:0] expected_addr = frame_addr + (increment ? {7'd0,issued} : 16'd0);
  // The spec requires a separator before the first digit of the first field.
  // A write's address separator is consumed when its data phase exits.
  logic first_field_separator;
  always_ff @(posedge clock or posedge reset)
    if (reset) first_field_separator <= 0;
    else if (rx && main_sm==IDLE) first_field_separator <= 0;
    else if (rx && space_char && main_sm inside {WS_DATA,WS_ADDR}) first_field_separator <= 1;
  wire missing_separator = rx && digit && !first_field_separator &&
    (main_sm==WS_DATA || (main_sm==WS_ADDR && read_op));
  wire invalid_text = missing_separator || (rx && ((main_sm==IDLE && !(r_char||w_char||eol||rx_data==0)) ||
       (text_phase && !digit && !eol && !(space_char && main_sm!=ADDR))));
  wire last_read = bin_read_op && tx_end_p && bin_last_byte;
  wire last_write = payload_rx && bin_last_byte;
  wire reset_exit = !past_valid && !reset;

  function automatic bit byte_at(input logic [7:0] b); return
    rx && rx_data == b;
  endfunction
  function automatic bit tx(input logic [7:0] b); return
    new_tx_data && tx_data == b;
  endfunction
  sequence response;
    (new_tx_data && tx_sm==HIGH_DIGIT && tx_data==ascii_hex(expected_return[7:4]))
    ##[1:$] (new_tx_data && tx_sm==LOW_DIGIT && tx_data==ascii_hex(expected_return[3:0]))
    ##[1:$] tx(13) ##[1:$] tx(10);
  endsequence
  sequence raw_byte;
    int_read ##1 read_done ##1 (read_done_s && read_data_s==$past(int_rd_data))
    ##1 (new_tx_data && tx_data==expected_return);
  endsequence
  sequence binary_header(op,hi,lo,n);
    (command_ready && byte_at(0)) ##2 byte_at(op) ##2 byte_at(hi) ##2 byte_at(lo) ##2 byte_at(n);
  endsequence


  property pending_read(address);
    (1 |=> read_req && int_address==$past(address))
    and (1 |=> read_req until_with int_gnt)
    and (1 |=> (($stable(int_address) || $past(!read_req)) throughout
          (int_gnt[->1] ##1 (int_read && !int_write && $stable(int_address)))) ##1 !int_read);
  endproperty
  property pending_write(address,value);
    (1 |=> write_req && int_address==$past(address) && int_wr_data==$past(value))
    and (1 |=> write_req until_with int_gnt)
    and (1 |=> (($stable({int_address,int_wr_data}) || $past(!write_req)) throughout
          (int_gnt[->1] ##1 (int_write && !int_read && $stable({int_address,int_wr_data}))))
          ##1 !int_write);
  endproperty
`ifndef RESET_TEST
  SANITY_AW16: cover property (transfer && int_address[15]);


  logic [15:0] start_addr;
  logic burst_inc, burst_ack;
  logic [7:0] reply_byte;
  logic text_return;
  always_ff @(posedge clock or posedge reset)
    if (reset) begin
      start_addr<=0; burst_inc<=0; burst_ack<=0; reply_byte<=0; text_return<=0;
    end else begin
      text_return <= int_read && read_op;
      if (text_return) reply_byte <= int_rd_data;
      if (length_rx) begin
        start_addr<=frame_addr; burst_inc<=increment; burst_ack<=want_ack;
      end
    end
  wire [15:0] burst_addr = start_addr+(burst_inc ? {7'b0,issued} : 16'd0);
  wire final_write = int_write && issued+9'd1==frame_length && received==frame_length;
  wire final_tx_end = returned_bytes==frame_length && tx_end_p;
  property formatted_read;
    (int_read && read_op) |=> strong(
       !new_tx_data ##1 !new_tx_data[*0:$] ##1 tx(ascii_hex(reply_byte[7:4]))
       ##1 !new_tx_data[*0:$] ##1 tx(ascii_hex(reply_byte[3:0]))
       ##1 !new_tx_data[*0:$] ##1 tx(13)
       ##1 !new_tx_data[*0:$] ##1 tx(10) ##1 !new_tx_data);
  endproperty
  property read_stream;
    length_rx && frame_read |=>
      ((!length_rx && issued<=frame_length && returned_bytes<=issued && !int_write &&
        (!int_read || (issued<frame_length && issued==returned_bytes && int_address==burst_addr)) &&
        (!new_tx_data || (returned_bytes<issued && tx_data==expected_return)))
       s_until_with final_tx_end)
      and strong(##[1:$] final_tx_end ##1 (main_sm==IDLE && (burst_ack ? ack_byte : !new_tx_data)) ##1 !new_tx_data);
  endproperty
  property write_stream;
    length_rx && frame_write |=>
      ((!length_rx && !int_read && issued<=received && received<=frame_length &&
        (!int_write || (issued<received && int_address==burst_addr)) &&
        !new_tx_data) until final_write)
      and ((received==frame_length)[->1] |-> strong(##[0:$] final_write
        ##1 (main_sm==IDLE && (burst_ack ? ack_byte : !new_tx_data)) ##1 !new_tx_data));
  endproperty
  // Witness templates choose concrete legal frames. All input constraints in a
  // cover sequence are local to that witness, including the prompt grants.
  sequence upper_read;
    (command_ready && byte_at("R")) ##2 byte_at(" ") ##2 byte_at("9")
    ##2 byte_at("A") ##2 byte_at(13) ##1 (read_req && int_gnt) ##1 (int_read && int_address==16'h9a);
  endsequence
  sequence lower_read;
    (command_ready && byte_at("r")) ##2 byte_at(9) ##2 byte_at(9)
    ##2 byte_at("f") ##2 byte_at(10) ##1 (read_req && int_gnt) ##1 (int_read && int_address==15);
  endsequence
  sequence text_write(w,ws,d,a,e);
    (command_ready && byte_at(w)) ##2 byte_at(ws) ##2 byte_at(d)
    ##2 byte_at(ws) ##2 byte_at(a) ##2 byte_at(e) ##1 (write_req && int_gnt)
    ##1 (int_write && int_wr_data==8'h0a && int_address==15);
  endsequence
  sequence read_beat;
    (read_req && int_gnt && !rx && bus_gap) ##1 (int_read && !int_write && !new_tx_data && int_address==expected_addr && !rx)
    ##1 (read_done && !rx && bus_gap) ##1 (read_done_s && !rx && bus_gap) ##1 (new_tx_data && tx_data==expected_return && !rx && !transfer)
    ##1 (tx_busy && !rx && bus_gap) ##1 (tx_end_p && !rx && bus_gap);
  endsequence
  sequence write_beat;
    (payload_rx && rx_data==received[7:0] && !transfer) ##1 (write_req && int_gnt && !rx && !transfer)
    ##1 (int_write && int_address==expected_addr && int_wr_data==issued[7:0] && !int_read && !rx)
    ##1 (!rx && !transfer);
  endsequence

  `ifdef UART_RATE
  RateSilentNopSendsAck: cover property (
    (command_ready && byte_at(0)) ##100 (nop && !rx_data[0]) ##1 ack_byte);
  RateMissingSeparatorRead: cover property (
    (command_ready && byte_at("R")) ##100 byte_at("1") ##100 byte_at(13)
    ##1 (read_req && int_gnt) ##1 (int_read && int_address==1));
  RateMalformedAddressRead: cover property (
    (command_ready && byte_at("R")) ##100 byte_at(" ") ##100 byte_at("1")
    ##100 byte_at("!") ##1 (main_sm==ERROR_EOL && read_req && int_gnt)
    ##1 (int_read && int_address==1));
  RateOverwrittenWrite: cover property (
    (command_ready && byte_at(0)) ##100 byte_at(32) ##100 byte_at(0)
    ##100 byte_at(0) ##100 byte_at(2) ##100 byte_at(17)
    ##1 (write_req && !int_gnt && !int_write)[*99]
    ##1 (byte_at(34) && !int_gnt && write_req && int_wr_data==17)
    ##1 (write_req && int_gnt && int_wr_data==34) ##1 (int_write && int_wr_data==34));
  RateAckBeforeWriteGrant: cover property (
    (command_ready && byte_at(0)) ##100 byte_at(33) ##100 byte_at(0)
    ##100 byte_at(0) ##100 byte_at(1) ##100 payload_rx
    ##1 (ack_byte && write_req && !int_gnt && !int_write));
  RateNopDuringTextTx: cover property (
    (command_ready && byte_at("R")) ##100 byte_at(" ") ##100 byte_at("1")
    ##100 byte_at(13) ##1 (read_req && int_gnt) ##1 int_read
    ##98 byte_at(0) ##100 (nop && rx_data[0] && tx_busy && tx_sm!=TX_IDLE)
    ##1 !ack_byte);
  `endif

  // Short, attributable witnesses for boundary and overlap cases in the plans.
`ifndef COMPLETION
  MalformedAddressRead: cover property (
    (command_ready && byte_at("R")) ##2 byte_at(" ") ##2 byte_at("1")
    ##2 byte_at("!") ##1 (main_sm==ERROR_EOL && read_req && int_gnt)
    ##1 (int_read && int_address==1));
  SilentNopSendsAck: cover property (
    (command_ready && byte_at(0)) ##2 (nop && !rx_data[0]) ##1 ack_byte);
  AckBeforeWriteGrant: cover property (
    binary_header(33,0,0,1) ##2 payload_rx ##1 (ack_byte && write_req && !int_gnt));
  UnstrobedAddressChange: cover property (
    (command_ready && byte_at(0)) ##2 byte_at(16) ##1 (!rx && rx_data!=addr_param[15:8])
    ##1 $changed(addr_param));
  OverwrittenWrite: cover property (
    binary_header(32,0,0,2) ##2 byte_at(17) ##1 (write_req && !int_gnt)
    ##1 (byte_at(34) && !int_gnt && write_req && int_wr_data==17)
    ##1 (write_req && int_gnt && int_wr_data==34) ##1 (int_write && int_wr_data==34));
`endif

  property rst1;
    reset_exit |-> reset_state;
  endproperty

  property rst2;
    reset_exit |-> reset_state;
  endproperty

  property rst3;
    past_valid |-> regs_checked==half_cycle;
  endproperty

  property rst4;
    past_valid |-> regs_checked==half_cycle;
  endproperty

  property bus1;
    (read_req || write_req) |-> int_req;
  endproperty

  property bus2;
    int_req==(read_req||write_req);
  endproperty

  property bus3;
    int_req && !int_gnt |=> int_req;
  endproperty

  property bus4;
    write_req && int_gnt |=> int_write ##1 !int_write;
  endproperty

  property bus5;
    read_req && int_gnt |=> int_read ##1 !int_read;
  endproperty

  property bus6;
    (!int_read || (int_gnt && read_req)) && (!int_write || (int_gnt && write_req));
  endproperty

  property bus7;
    int_read |=> 1 ##1 read_data_s==$past(int_rd_data);
  endproperty

  property bus8;
    (int_gnt && write_req |=> int_write) and
    (int_gnt && read_req |=> int_read);
  endproperty

  property bus9;
    (!transfer || int_address==addr_param) && (!int_write || int_wr_data==data_param);
  endproperty

  property bus10;
    int_read |=> read_done ##1 (read_done_s && read_data_s==$past(int_rd_data)) ##1 new_tx_data;
  endproperty

  property bus11;
    int_req && int_gnt |=> (!int_req && (int_read ^ int_write)) ##1 !transfer;
  endproperty

  property bus12;
    (!(int_read && int_write)) and
    (int_req |=> $stable(int_address)) and
    (write_req |=> $stable(int_wr_data));
  endproperty

  property text_decode;
    (rx && main_sm==IDLE && r_char |=> main_sm==WS_ADDR && read_op) and
    (rx && main_sm==IDLE && w_char |=> main_sm==WS_DATA && write_op) and
    (rx && main_sm inside {WS_DATA,WS_ADDR} && space_char |=> $stable(main_sm)) and
    (rx && main_sm inside {WS_DATA,DATA} && digit |=> main_sm==DATA && data_param==frame_data) and
    (rx && main_sm==DATA && space_char |=> main_sm==WS_ADDR) and
    (rx && main_sm inside {WS_ADDR,ADDR} && digit |=> main_sm==ADDR && addr_param==frame_addr);
  endproperty

  property txt1;
    (text_decode) and
    (term_rx && read_op |-> pending_read(frame_addr)) and
    (text_phase && read_op |-> bus_quiet);
  endproperty

  property txt2;
    text_phase |-> bus_quiet;
  endproperty

  property txt3;
    formatted_read;
  endproperty

  property txt4;
    (text_decode) and
    (term_rx && write_op |-> pending_write(frame_addr,frame_data)) and
    (text_phase && write_op |-> bus_quiet);
  endproperty

  property txt5;
    write_op && (text_phase || int_write) |-> !new_tx_data;
  endproperty

  property txt6;
    !rx |=> $stable({main_sm,addr_param,data_param}) && (!$rose(int_req) || bin_read_op && $past(tx_end_p));
  endproperty

  property txt7;
    text_decode;
  endproperty

  property txt8;
    (invalid_text |=> main_sm==ERROR_EOL && bus_quiet) and
    (main_sm==ERROR_EOL && !(rx && eol) |=> main_sm==ERROR_EOL && bus_quiet) and
    (main_sm==ERROR_EOL && rx && eol |=> main_sm==IDLE);
  endproperty

  property txt9;
    (invalid_text |=> bus_quiet && !new_tx_data) and
    (main_sm==ERROR_EOL |-> bus_quiet && !new_tx_data);
  endproperty

  property txt10;
    (text_decode) and
    (term_rx |=> int_address==frame_addr && (!write_op || int_wr_data==frame_data));
  endproperty

  property txt11;
    (txt8) and
    (term_rx |=> int_req) and
    (rx && eol && main_sm==IDLE |=> main_sm==IDLE);
  endproperty

  property decode;
    (cmd && rx_data[5:4]==0 |=> main_sm==IDLE) and
    (cmd && rx_data[5:4]==1 |=> bin_read_op && main_sm==HIGH_ADDR) and
    (cmd && rx_data[5:4]==2 |=> bin_write_op && main_sm==HIGH_ADDR) and
    (cmd |=> addr_auto_inc==!$past(rx_data[1]) && send_stat_flag==$past(rx_data[0]));
  endproperty

  property header_fields;
    (rx && main_sm==IDLE && rx_data==0 |=> main_sm==CMD) and
    (decode) and
    (rx && main_sm==HIGH_ADDR |=> main_sm==LOW_ADDR && addr_param[15:8]==$past(rx_data)) and
    (rx && main_sm==LOW_ADDR |=> main_sm==LENGTH && addr_param[7:0]==$past(rx_data)) and
    (length_rx |=> bin_byte_count==$past(rx_data) && int_address==frame_addr && main_sm==($past(bin_write_op)?PAYLOAD:IDLE));
  endproperty

  property raw_return;
    int_read && bin_read_op |=> 1 ##1 (read_done_s && read_data_s==$past(int_rd_data)) ##1 (new_tx_data && tx_data==$past(read_data_s));
  endproperty

  property payload_write;
    payload_rx |-> pending_write(frame_addr+(increment ? received : 0),rx_data);
  endproperty

  property more_reads;
    (bin_read_op && tx_end_p && !bin_last_byte |=> read_req) and
    (bin_read_op && $rose(read_req) |-> $past(length_rx || tx_end_p));
  endproperty

  property read_ack;
    last_read |=> (want_ack ? ack_byte : !new_tx_data) ##1 !new_tx_data;
  endproperty

  property write_ack;
    last_write |=> (want_ack ? ack_byte : !new_tx_data) ##1 !new_tx_data;
  endproperty

  property nop_ack;
    nop |=> (bus_quiet && main_sm==IDLE && ($past(rx_data[0]) ? ack_byte : !new_tx_data)) ##1 !new_tx_data;
  endproperty

  property data_count;
    (payload_rx |=> bin_byte_count==$past(bin_byte_count)-8'd1 && main_sm==($past(bin_last_byte)?IDLE:PAYLOAD)) and
    (bin_read_op && tx_end_p && !length_rx |=> bin_byte_count==$past(bin_byte_count)-8'd1) and
    (bin_last_byte==(bin_byte_count==1));
  endproperty

  property binary_address;
    transfer && (frame_read || frame_write) && issued<frame_length && !(read_op||write_op) |-> int_address==expected_addr;
  endproperty

  property binp1;
    header_fields;
  endproperty

  property binp2;
    rx && main_sm!=IDLE && rx_data==0 |=> main_sm!=CMD;
  endproperty

  property binp3;
    (header_fields) and
    (main_sm inside {CMD,HIGH_ADDR,LOW_ADDR} |-> bus_quiet) and
    (length_rx && frame_read |-> pending_read(frame_addr));
  endproperty

  property binp4;
    length_rx && frame_read && rx_data!=0 |-> read_stream;
  endproperty

  property binp5;
    length_rx && frame_read && rx_data==0 |-> read_stream;
  endproperty

  property binp6;
    read_ack;
  endproperty

  property binp7;
    (length_rx && frame_write && rx_data!=0 |-> write_stream) and
    (payload_rx && frame_length!=256 |-> payload_write);
  endproperty

  property binp8;
    (length_rx && frame_write && rx_data==0 |-> write_stream) and
    (payload_rx && frame_length==256 |-> payload_write);
  endproperty

  property binp9;
    (write_ack) and
    (main_sm==PAYLOAD && !want_ack |-> !new_tx_data);
  endproperty

  property binp10;
    increment |-> binary_address;
  endproperty

  property binp11;
    !increment |-> binary_address;
  endproperty

  property binp12;
    nop_ack;
  endproperty

  property binp13;
    (header_fields) and
    (data_count);
  endproperty

  property binp14;
    nop_ack;
  endproperty

  property binp15;
    decode;
  endproperty

  property binp16;
    binary_address;
  endproperty

  property binp17;
    last_write && want_ack |=> !new_tx_data until_with int_write and strong(int_write[->1] ##[1:$] ack_byte);
  endproperty

  property binp18;
    (header_fields) and
    (data_count) and
    (bus10) and
    (more_reads) and
    (payload_write);
  endproperty

  property binp19;
    more_reads;
  endproperty

  property txp1;
    past_valid |-> tx_end_p==$fell(tx_busy);
  endproperty

  property txp2;
    (tx_sm!=TX_IDLE && !tx_end_p |=> $stable(tx_sm) && !new_tx_data) and
    (new_tx_data |-> !tx_busy);
  endproperty

  property txp3;
    (read_ack) and
    (write_ack) and
    (nop && rx_data[0] |=> ack_byte);
  endproperty

  property txp4;
    tx_sm==TX_IDLE && !(read_done_s || ((want_ack && (last_read || last_write)) || (nop && rx_data[0]))) |=> !new_tx_data;
  endproperty

  property txp5;
    (new_tx_data |=> !new_tx_data) and
    (txp2);
  endproperty

  property e2e1;
    (txt1) and
    (formatted_read) and
    (term_rx && read_op |=> main_sm==IDLE) and
    (bus5);
  endproperty

  property e2e2;
    (txt4) and
    (txt5) and
    (term_rx && write_op |=> main_sm==IDLE) and
    (bus4);
  endproperty

  property e2e3;
    (header_fields) and
    (read_stream) and
    (raw_return);
  endproperty

  property e2e4;
    (header_fields) and
    (write_stream) and
    (payload_write);
  endproperty

  // Attribute the next frame to a mode switch after the prior transaction drains.
  // This qualification applies to V-E2E-5 only. RX timing and overlap stay free elsewhere.
  typedef enum logic [1:0] {NO_PRIOR, TEXT_PRIOR, BINARY_PRIOR} prior_mode_t;
  prior_mode_t prior_mode;
  logic switched_frame;
  wire binary_start = command_ready && byte_at(0) && prior_mode==TEXT_PRIOR;
  wire text_start = command_ready && rx && (r_char || w_char) && prior_mode==BINARY_PRIOR;
  always_ff @(posedge clock or posedge reset)
    if (reset) begin
      prior_mode <= NO_PRIOR;
      switched_frame <= 0;
    end else begin
      if (term_rx || (main_sm==ERROR_EOL && rx && eol)) prior_mode <= TEXT_PRIOR;
      if (nop || last_read || last_write) prior_mode <= BINARY_PRIOR;
      if (main_sm==IDLE && rx) switched_frame <= binary_start || text_start;
    end
  property e2e5;
    (binary_start |=> main_sm==CMD) and
    (text_start && r_char |=> main_sm==WS_ADDR && read_op) and
    (text_start && w_char |=> main_sm==WS_DATA && write_op) and
    (switched_frame && nop |-> nop_ack) and
    (switched_frame && length_rx && frame_read |-> read_stream) and
    (switched_frame && length_rx && frame_write |-> write_stream) and
    (switched_frame && payload_rx |-> payload_write) and
    (switched_frame && term_rx && read_op |-> pending_read(frame_addr)) and
    (switched_frame && term_rx && write_op |-> pending_write(frame_addr,frame_data));
  endproperty

  MissingTextSeparator: assert property (missing_separator |=> main_sm==ERROR_EOL && bus_quiet);
  `ifdef COMPLETION
  TextToBinaryStart: cover property (binary_start);
  BinaryToTextStart: cover property (text_start);
  `endif

  property e2e6;
    bus3;
  endproperty

`ifndef COMPLETION
  // V-RST-2 (open) — on the clock edge following deassertion of asynchronous active-high reset, int_address, int_req, int_read, int_write, int_wr_data, new_tx_data, tx_data, and main_sm are in their initialized reset state.
  P_B1_1: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-BUS-9 — in the same cycle that int_read or int_write is asserted high on a granted bus transaction, int_address equals addr_param, and in the same cycle that int_write is asserted high, int_wr_data equals data_param.
  P_B1_2: assert property (bus9);
`endif

`ifndef COMPLETION
  // V-BUS-12 (open) — while int_req is asserted high waiting for int_gnt until the resulting one-cycle int_read or int_write strobe completes, int_address and int_wr_data hold the pending transaction address and write data and int_read and int_write are not asserted together in the same cycle.
  P_B1_3: assert property (bus12);
`endif

`ifdef COMPLETION
  // V-TXT-1 — starting with main_sm in IDLE, when a valid Text Read command is received on rx_data with new_rx_data (R 0x52 or r 0x72, one or more space 0x20 or tab 0x09 bytes, ASCII hex digits 0-9, A-F, or a-f, and EOL CR 0x0D or LF 0x0A), int_req is not asserted for that command before EOL is received, and after EOL reception int_req asserts and produces exactly one one-cycle int_read strobe upon int_gnt with int_address equal to the parsed hexadecimal address on the int_read cycle.
  P_B1_4: assert property (txt1);
`endif

`ifdef COMPLETION
  // V-TXT-4 — starting with main_sm in IDLE, when a valid Text Write command is received on rx_data with new_rx_data (W 0x57 or w 0x77, whitespace 0x20 or 0x09, ASCII hex data digits, whitespace 0x20 or 0x09, ASCII hex address digits, and EOL CR 0x0D or LF 0x0A), int_req is not asserted for that command before EOL is received, and after EOL reception int_req asserts and produces exactly one one-cycle int_write strobe upon int_gnt with int_address equal to the parsed hexadecimal address and int_wr_data equal to the parsed hexadecimal data byte on the int_write cycle.
  P_B1_5: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-10 (open) — when a Text Read or Text Write command supplies ASCII hexadecimal address digits on rx_data with new_rx_data, the parsed value is accumulated into addr_param and driven onto int_address upon the resulting granted bus strobe, and for Text Write the parsed data digits are accumulated into data_param and driven onto int_wr_data.
  P_B1_6: assert property (txt10);
`endif

`ifdef COMPLETION
  // V-BIN-3 — starting with main_sm in IDLE, when a Binary READ command (Byte 1 equal to 0x00, Byte 2 bits [5:4] equal to 01, Byte 3 address high byte, Byte 4 address low byte, Byte 5 length byte) is received on rx_data with new_rx_data, int_req and int_read remain deasserted during Bytes 1 through 4, and after Byte 5 is received int_req asserts and produces the first one-cycle int_read strobe on int_gnt with int_address equal to {Byte 3, Byte 4} in that int_read cycle.
  P_B1_7: assert property (binp3);
`endif

`ifdef COMPLETION
  // V-BIN-10 — during a multi-byte Binary READ or Binary WRITE command with address auto-increment enabled (Byte 2 bit [1] equal to 0, tracked by addr_auto_inc), int_address equals {Byte 3, Byte 4} on the first granted int_read or int_write strobe and increments after each granted transfer so that each subsequent int_read or int_write strobe targets the incremented address.
  P_B1_8: assert property (binp10);
`endif

`ifdef COMPLETION
  // V-BIN-11 — during a multi-byte Binary READ or Binary WRITE command with address auto-increment disabled (Byte 2 bit [1] equal to 1, tracked by addr_auto_inc), int_address remains equal to {Byte 3, Byte 4} on every granted int_read or int_write strobe throughout the transfer.
  P_B1_9: assert property (binp11);
`endif

`ifdef COMPLETION
  // V-BIN-16 (open) — during a multi-byte Binary READ or Binary WRITE with auto-increment enabled (Byte 2 bit [1] equal to 0, tracked by addr_auto_inc), int_address advances after each granted int_read or int_write strobe.
  P_B1_10: assert property (binp16);
`endif

`ifdef COMPLETION
  // V-E2E-1 — starting with main_sm in IDLE, every valid Text Read command received on rx_data with new_rx_data produces in order exactly one granted int_read strobe with int_address equal to the parsed 16-bit address, samples int_rd_data on the cycle following int_read, transmits on tx_data with new_tx_data (paced by tx_busy and tx_end_p) the two uppercase ASCII hex characters of the sampled byte followed by CR (0x0D) and LF (0x0A) with no lost or duplicated bytes, and returns main_sm to IDLE.
  P_B1_11: assert property (e2e1);
`endif

`ifdef COMPLETION
  // V-E2E-2 — starting with main_sm in IDLE, every valid Text Write command received on rx_data with new_rx_data produces exactly one granted int_write strobe with int_address equal to the parsed 16-bit address and int_wr_data equal to the parsed 8-bit data, keeps new_tx_data deasserted with zero TX bytes issued for the command, and returns main_sm to IDLE.
  P_B1_12: assert property (e2e2);
`endif

`ifdef COMPLETION
  // V-E2E-3 — starting with main_sm in IDLE, every valid Binary READ command of length N (1 to 256, where Byte 5 equal to 0 means 256) received on rx_data with new_rx_data executes in order exactly N granted int_read strobes at the configured incrementing (Byte 2 bit [1] equal to 0) or fixed (Byte 2 bit [1] equal to 1) int_address starting from {Byte 3, Byte 4}, samples int_rd_data on the cycle following each int_read, transmits all N raw bytes unchanged and in order on tx_data with new_tx_data (paced by tx_busy and tx_end_p), appends 0x5A if and only if Byte 2 bit [0] equals 1, and returns main_sm to IDLE.
  P_B1_13: assert property (e2e3);
`endif

`ifdef COMPLETION
  // V-E2E-4 — starting with main_sm in IDLE, every valid Binary WRITE command of length N (1 to 256, where Byte 5 equal to 0 means 256) received on rx_data with new_rx_data executes in order exactly N granted int_write strobes with int_wr_data carrying the N payload bytes unchanged and in order at the configured incrementing (Byte 2 bit [1] equal to 0) or fixed (Byte 2 bit [1] equal to 1) int_address starting from {Byte 3, Byte 4}, transmits 0x5A on tx_data with new_tx_data if and only if Byte 2 bit [0] equals 1, and returns main_sm to IDLE.
  P_B1_14: assert property (e2e4);
`endif

`ifndef COMPLETION
  // COV-2 — a Text Read command using uppercase R (0x52), space (0x20) delimiter, uppercase hex digits 0-9 and A-F, terminated by CR (0x0D) completes a granted int_read at the parsed int_address and transmits the 4-byte ASCII TX response on tx_data
  P_B1_15: cover property (upper_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-3 — a Text Read command using lowercase r (0x72), multiple tab (0x09) delimiters, lowercase hex digits a-f, terminated by LF (0x0A) completes a granted int_read at the parsed int_address and transmits the 4-byte uppercase ASCII TX response on tx_data
  P_B1_16: cover property (lower_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-5 — a Text Write command using uppercase W (0x57), space (0x20) delimiters, uppercase hex data and address, terminated by CR (0x0D) completes a granted int_write with the parsed int_address and int_wr_data and no new_tx_data assertion
  P_B1_17: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // COV-6 — a Text Write command using lowercase w (0x77), tab (0x09) delimiters, lowercase hex data and address, terminated by LF (0x0A) completes a granted int_write with the parsed int_address and int_wr_data and no new_tx_data assertion
  P_B1_18: cover property (!new_tx_data throughout text_write("w",9,"a","f",10));
`endif

`ifndef COMPLETION
  // COV-11 — a Binary READ multi-byte transfer (length > 1) with auto-increment enabled (Byte 2 bit [1] equal to 0) and ACK enabled (Byte 2 bit [0] equal to 1) increments int_address across granted int_read strobes and transmits the raw read bytes followed by 0x5A on tx_data
  P_B1_19: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-12 — a Binary READ multi-byte transfer (length > 1) with auto-increment disabled (Byte 2 bit [1] equal to 1) performs multiple granted int_read strobes from the same int_address
  P_B1_20: cover property (binary_header(18,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-15 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment enabled (Byte 2 bit [1] equal to 0) and ACK enabled (Byte 2 bit [0] equal to 1) increments int_address after each granted int_write strobe and transmits 0x5A on tx_data
  P_B1_21: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-16 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment disabled (Byte 2 bit [1] equal to 1) writes all payload bytes on int_wr_data to the same int_address across granted int_write strobes
  P_B1_22: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // COV-20 — boundary values 0x0000 and 0xFFFF are driven on int_address during granted bus transfers, including a multi-byte auto-incrementing binary transfer starting at 0xFFFF
  P_B1_23: cover property (binary_header(16,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // V-RST-1 — while asynchronous active-high reset is asserted, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and handshake control outputs int_req, int_read, int_write, and new_tx_data are held inactive on the same cycle.
  P_B1_24: assert property (rst1);
`endif


`ifndef COMPLETION
  // V-RST-3 (open) — when reset is deasserted, synchronous logic driving int_read and parser state updates only synchronously with clock.
  P_B1_26: assert property (rst3);
`endif

`ifndef COMPLETION
  // V-RST-4 — when reset is deasserted, main_sm, tx_sm, bin_byte_count, int_req, int_read, int_write, and new_tx_data update only on active edges of clock and do not change between active clock edges.
  P_B1_27: assert property (rst4);
`endif

`ifdef COMPLETION
  // V-BUS-5 — when read_req is pending with int_req asserted and int_gnt is observed high, int_read asserts for exactly one clock cycle and is deasserted on the following clock cycle for that request.
  P_B1_28: assert property (bus5);
`endif

`ifndef COMPLETION
  // V-BUS-6 — in any clock cycle where int_gnt is low, or where read_req is low for int_read or write_req is low for int_write, neither int_read nor int_write is asserted on that cycle.
  P_B1_29: assert property (bus6);
`endif

`ifdef COMPLETION
  // V-BUS-7 — when int_read is asserted on a clock cycle, read_data_s samples int_rd_data on the immediately following clock edge.
  P_B1_30: assert property (bus7);
`endif

`ifdef COMPLETION
  // V-BUS-8 — when int_gnt is continuously high and a bus read or write request is pending on read_req or write_req with int_req asserted, the parser grants the access without arbitration wait and issues the one-cycle int_read or int_write strobe.
  P_B1_31: assert property (bus8);
`endif


`ifdef COMPLETION
  // V-BUS-10 — following an int_read strobe assertion, int_rd_data is sampled into read_data_s on the next clock edge and read_done and read_done_s are asserted in order to trigger tx_sm to transmit the read response.
  P_B1_33: assert property (bus10);
`endif

`ifndef COMPLETION
  // V-BUS-11 (open) — when int_req is asserted for a pending read_req or write_req and int_gnt is asserted, a one-cycle int_read or int_write pulse is issued and int_req subsequently deasserts.
  P_B1_34: assert property (bus11);
`endif



`ifdef COMPLETION
  // V-TXT-2 — while main_sm is parsing a text mode command before the terminating CR (0x0D) or LF (0x0A) is received on rx_data with new_rx_data, int_req, int_read, and int_write remain deasserted on every clock cycle.
  P_B1_37: assert property (txt2);
`endif

`ifdef COMPLETION
  // V-TXT-3 — after a granted int_read strobe for a Text Read command (read_op active) samples int_rd_data on the following clock cycle, tx_sm transmits exactly four bytes on tx_data with new_tx_data synchronized to tx_end_p in order: uppercase ASCII hex for the high nibble (0-9 as 0x30-0x39, A-F as 0x41-0x46), uppercase ASCII hex for the low nibble, CR (0x0D), and LF (0x0A).
  P_B1_38: assert property (txt3);
`endif

`ifdef COMPLETION
  // V-TXT-8 — when an illegal character or invalid sequence is received on rx_data with new_rx_data during text mode, main_sm transitions to the end-of-line wait state, ignores all subsequent non-EOL bytes without asserting int_req, int_read, or int_write, and returns to IDLE after CR (0x0D) or LF (0x0A) is received so subsequent valid commands are accepted.
  P_B1_39: assert property (txt8);
`endif

`ifdef COMPLETION
  // V-TXT-9 — whenever a malformed text mode command is received on rx_data with new_rx_data, int_req, int_read, int_write, and new_tx_data remain deasserted through EOL recovery until main_sm returns to IDLE.
  P_B1_40: assert property (txt9);
`endif


`ifdef COMPLETION
  // V-BIN-4 — for a Binary READ command (bin_read_op active) with non-zero length byte N (1 to 255) tracked by bin_byte_count, the parser issues exactly N granted int_read strobes with each subsequent int_req asserted only after the previous read byte is transmitted, and transmits each sampled int_rd_data byte unchanged on tx_data with new_tx_data.
  P_B1_42: assert property (binp4);
`endif

`ifdef COMPLETION
  // V-BIN-5 — for a Binary READ command (bin_read_op active) with length byte equal to 0x00 loaded into bin_byte_count, the parser executes exactly 256 granted int_read strobes and transmits all 256 sampled int_rd_data bytes unchanged as raw binary bytes on tx_data with new_tx_data.
  P_B1_43: assert property (binp5);
`endif



`ifdef COMPLETION
  // V-BIN-12 — for a Binary NOP command (0x00 in IDLE followed by command byte with bits [5:4] equal to 00) received on rx_data with new_rx_data, int_req, int_read, and int_write remain deasserted throughout the command; if send_stat_flag is set (command byte bit [0] = 1), exactly one 0x5A byte is transmitted on tx_data with new_tx_data, and if send_stat_flag is clear (bit [0] = 0), new_tx_data remains deasserted.
  P_B1_46: assert property (binp12);
`endif


`ifdef COMPLETION
  // V-BIN-19 (open) — during a multi-byte Binary READ (bin_read_op active), additional bus read requests leading to int_read are issued after each transmitted read byte and TX progression is synchronized to tx_end_p.
  P_B1_48: assert property (binp19);
`endif



`ifdef COMPLETION
  // V-E2E-5 — after completing any text mode command or EOL error recovery with main_sm in IDLE, receiving 0x00 on rx_data with new_rx_data enters binary mode and executes the binary command (including int_read for Binary READ), and after completing any binary mode command with main_sm in IDLE, receiving R, r, W, or w on rx_data with new_rx_data enters text mode and executes the text command (including int_read for Text Read).
  P_B1_51: assert property (e2e5);
`endif

`ifndef COMPLETION
  // none — during a valid Text Write command (write_op active) or Binary WRITE command (bin_write_op active), int_read remains deasserted on every clock cycle while only write transactions are issued on int_write.
  P_B1_52: assert property (write_op || bin_write_op |-> !int_read);
`endif

`ifndef COMPLETION
  // COV-1 — asynchronous active-high reset is asserted and then deasserted, leaving main_sm in IDLE and handshake outputs int_req, int_read, int_write, and new_tx_data inactive
  P_B1_53: cover property (reset_exit && reset_state);
`endif



`ifndef COMPLETION
  // COV-4 — Text Read responses following int_read strobes format both numeric nibbles (0-9) and alphabetic nibbles (A-F) in high and low nibble positions on tx_data with new_tx_data, including boundary int_rd_data values 0x00 and 0xFF
  P_B1_56: cover property ((upper_read ##1 int_rd_data==0 ##[1:$] response) ##[1:$] (lower_read ##1 int_rd_data==255 ##[1:$] response));
`endif

`ifndef COMPLETION
  // COV-7 — an illegal character on rx_data with new_rx_data causes main_sm to enter the end-of-line wait state, ignore intermediate bytes until CR (0x0D) or LF (0x0A) without asserting int_req, int_read, or int_write, return to IDLE, and then execute a subsequent valid command asserting int_read or int_write
  P_B1_57: cover property (invalid_text ##1 main_sm==ERROR_EOL ##1 (main_sm==ERROR_EOL && bus_quiet && byte_at("!")) ##2 byte_at(13) ##2 upper_read);
`endif

`ifndef COMPLETION
  // COV-10 — a Binary READ single-byte transfer (length = 1) with ACK disabled (send_stat_flag = 0) completes one granted int_read strobe and transmits one raw binary byte on tx_data with new_tx_data
  P_B1_58: cover property (binary_header(16,255,255,1) ##1 read_beat[*1] ##1 !new_tx_data);
`endif



`ifndef COMPLETION
  // COV-13 — a Binary READ maximum-length transfer with length byte equal to 0x00 (256 bytes) completes all 256 granted int_read strobes and transmits all 256 raw binary bytes on tx_data with new_tx_data
  P_B1_61: cover property (binary_header(16,255,255,0) ##1 read_beat[*256] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-18 — int_req remains asserted across multiple clock cycles while int_gnt is low before int_gnt asserts and triggers int_read or int_write
  P_B1_62: cover property ((int_req && !int_gnt)[*3] ##1 (int_req && int_gnt) ##1 transfer);
`endif

`ifndef COMPLETION
  // COV-19 — with int_gnt tied continuously high, both int_read and int_write transactions are granted immediately
  P_B1_63: cover property (int_gnt throughout (upper_read ##[1:$] text_write("W",32,"A","F",13)));
`endif


`ifndef COMPLETION
  // COV-23 — back-to-back mode switching occurs with a text mode command completing and immediately followed by a binary mode command, and a binary mode command completing and immediately followed by a text mode command, exercising int_read
  P_B1_65: cover property (upper_read ##[1:$] response ##[1:$] (tx_end_p && tx_sm==LF_SENT) ##1 binary_header(16,0,0,1) ##1 read_beat ##1 lower_read);
`endif





`ifndef COMPLETION
  // V-BUS-1 — whenever a bus read or bus write operation is pending (read_req or write_req is asserted) from a completed command or binary transfer step, int_req is asserted high in the same cycle.
  P_B1_70: assert property (bus1);
`endif

`ifndef COMPLETION
  // V-BUS-2 — in every clock cycle when reset is inactive, int_req equals the logical OR of read_req and write_req in the same cycle.
  P_B1_71: assert property (bus2);
`endif

`ifndef COMPLETION
  // V-BUS-3 — when int_req is asserted high and int_gnt is low, int_req remains continuously asserted high from the next clock edge until int_gnt is observed high.
  P_B1_72: assert property (bus3);
`endif

`ifdef COMPLETION
  // V-BUS-4 — when int_req and write_req are asserted and int_gnt is observed high, uart_parser issues exactly one single-cycle pulse on int_write and does not assert int_write on the following clock cycle for that same request.
  P_B1_73: assert property (bus4);
`endif









`ifdef COMPLETION
  // V-TXT-6 — whenever new_rx_data is low on a clock edge, changes on rx_data do not advance main_sm, do not modify addr_param or data_param, and do not cause int_req to assert from the next clock edge.
  P_B1_82: assert property (txt6);
`endif



`ifdef COMPLETION
  // V-TXT-11 (open) — in text mode valid commands delimited by space (0x20) or tab (0x09) and terminated by CR (0x0D) or LF (0x0A) assert int_req after EOL, while invalid sequences enter the end-of-line wait state without asserting int_req.
  P_B1_85: assert property (txt11);
`endif




`ifdef COMPLETION
  // V-BIN-7 — for a Binary WRITE command (0x00 in IDLE followed by command byte with bits [5:4] equal to 10) with non-zero length byte N (1 to 255), int_req remains deasserted before the first payload byte arrives, and each of the N payload bytes received on rx_data with new_rx_data asserts int_req and issues one int_write strobe on int_gnt with int_wr_data equal to that payload byte.
  P_B1_89: assert property (binp7);
`endif

`ifdef COMPLETION
  // V-BIN-8 — for a Binary WRITE command with length byte equal to 0x00, uart_parser consumes 256 payload bytes on rx_data with new_rx_data and generates exactly 256 bus write transactions via int_req, int_gnt, and int_write with matching int_wr_data.
  P_B1_90: assert property (binp8);
`endif


`ifdef COMPLETION
  // V-BIN-15 (open) — in binary mode, command byte bits [5:4] select NOP (00) with no int_req, READ (01) with read int_req, or WRITE (10) with write int_req.
  P_B1_92: assert property (binp15);
`endif







`ifdef COMPLETION
  // V-E2E-6 (open) — while int_req is asserted waiting for int_gnt, int_req remains asserted until int_gnt is observed.
  P_B1_99: assert property (e2e6);
`endif







`ifndef COMPLETION
  // COV-8 — a Binary NOP command with ACK disabled (Byte 2 bits [5:4] = 00, bit [0] = 0) completes with int_req and new_tx_data remaining deasserted
  P_B1_106: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(0) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && !new_tx_data));
`endif

`ifndef COMPLETION
  // COV-9 — a Binary NOP command with ACK enabled (Byte 2 bits [5:4] = 00, bit [0] = 1) completes with int_req remaining deasserted while transmitting 0x5A on tx_data with new_tx_data
  P_B1_107: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(1) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && ack_byte));
`endif




`ifndef COMPLETION
  // COV-14 — a Binary WRITE single-byte transfer (length = 1) with ACK disabled (bit [0] = 0) asserts int_req once, completes one int_write on int_gnt, and keeps new_tx_data deasserted
  P_B1_111: cover property (!new_tx_data throughout (binary_header(32,255,255,1) ##2 write_beat[*1]));
`endif





`ifndef COMPLETION
  // COV-24 — new_rx_data asserts while tx_busy is high or while int_req is high waiting for int_gnt
  P_B1_116: cover property (rx && ((int_req && !int_gnt) || tx_busy));
`endif















`ifndef COMPLETION
  // COV-17 — a Binary WRITE transfer with length byte equal to 0x00 consumes 256 payload bytes on rx_data with new_rx_data and completes 256 granted bus writes on int_write with matching int_wr_data
  P_B1_131: cover property (!new_tx_data throughout (binary_header(32,255,255,0) ##2 write_beat[*256]));
`endif

`ifndef COMPLETION
  // COV-21 — data boundary values 0x00 and 0xFF occur on int_wr_data during int_write, on int_rd_data during binary reads, and on binary tx_data with new_tx_data, including receiving 0x00 on rx_data as binary address or write payload data without restarting binary mode
  P_B1_132: cover property (binary_header(32,0,0,2) ##2 byte_at(0) ##1 int_gnt ##1 (int_write && int_wr_data==0) ##2 byte_at(255) ##1 int_gnt ##1 (int_write && int_wr_data==255) ##[1:$] binary_header(16,0,0,2) ##1 (read_beat intersect (1 ##2 int_rd_data==0 ##4 1)) ##1 (read_beat intersect (1 ##2 int_rd_data==255 ##4 1)));
`endif













`ifdef COMPLETION
  // V-TXT-5 — when a valid Text Write command is executed and issues int_write, new_tx_data remains deasserted throughout the command and after int_write completes.
  P_B1_145: assert property (txt5);
`endif





`ifdef COMPLETION
  // V-BIN-9 — for a Binary WRITE command issuing int_write transactions, when command byte bit [0] is 1 (enabling send_stat_flag), new_tx_data asserts once after the final payload byte with tx_data equal to 0x5A, and when command byte bit [0] is 0, new_tx_data remains deasserted throughout and after the command.
  P_B1_150: assert property (binp9);
`endif





`ifdef COMPLETION
  // V-BIN-17 (open) — for a Binary WRITE command with ACK enabled (command byte bit [0] equal to 1), tx_data transmits 0x5A with new_tx_data asserted after the final payload byte and its write transfer.
  P_B1_155: assert property (binp17);
`endif




`ifndef COMPLETION
  // none — during a valid Text Read or Binary READ command, int_write remains deasserted on every cycle while int_read is issued for the read transaction.
  P_B1_159: assert property (read_op || bin_read_op |-> !int_write);
`endif






















`ifdef COMPLETION
  // V-BIN-6 — for a Binary READ command, when Byte 2 bit [0] is 1 (send_stat_flag enabled), new_tx_data asserts once with tx_data equal to 0x5A on the same cycle after the final read data byte transmission completes; when Byte 2 bit [0] is 0, no 0x5A ACK byte is transmitted on new_tx_data after the final read data byte.
  P_B1_181: assert property (binp6);
`endif



`ifdef COMPLETION
  // V-BIN-14 (open) — for a Binary NOP command (Byte 2 bits [5:4] equal to 00), no bus transaction is issued and when Byte 2 bit [0] is 1, 0x5A is transmitted on tx_data with new_tx_data after the command completes.
  P_B1_184: assert property (binp14);
`endif


`ifdef COMPLETION
  // V-BIN-17 (open) — in Binary WRITE with ACK enabled (Byte 2 bit [0] equal to 1), new_tx_data asserts with tx_data equal to 0x5A after the final payload byte.
  P_B1_186: assert property (write_ack);
`endif

`ifndef COMPLETION
  // V-TX-2 — during multi-byte UART transmissions (4-byte Text Read response, multi-byte Binary READ stream, and trailing 0x5A ACK after Binary READ), tx_sm advances synchronized to tx_end_p (falling-edge detection of tx_busy), and new_tx_data is never asserted for a subsequent byte before tx_busy deasserts for the previous byte.
  P_B1_187: assert property (txp2);
`endif

`ifndef COMPLETION
  // V-TX-3 — whenever a binary-mode ACK byte is transmitted (send_stat_flag enabled at binary command completion), tx_data equals 0x5A on the same cycle that new_tx_data is asserted.
  P_B1_188: assert property (txp3);
`endif

`ifndef COMPLETION
  // V-TX-4 — when no read response byte (read_done or read_done_s) and no enabled binary ACK byte (send_stat_flag) is pending transmission in tx_sm, new_tx_data remains deasserted on that cycle.
  P_B1_189: assert property (txp4);
`endif

`ifndef COMPLETION
  // V-TX-5 (open) — new_tx_data initiates byte transmission on tx_data with TX progression synchronized to tx_busy falling-edge detection on tx_end_p.
  P_B1_190: assert property (txp5);
`endif





`ifdef COMPLETION
  // V-E2E-6 (open) — when a command is in progress with int_req pending or TX bytes being sent on new_tx_data and tx_busy, valid command framing is maintained by main_sm and tx_sm.
  P_B1_195: assert property ((bus3) and (txp2) and (text_decode));
`endif














`ifndef COMPLETION
  // COV-22 — new_tx_data asserts to launch a byte transmission followed by multi-cycle tx_busy assertion and falling-edge detection on tx_end_p advancing tx_sm to assert new_tx_data for the next byte
  P_B1_209: cover property ((new_tx_data && tx_sm==HIGH_DIGIT) ##1 tx_busy[*3] ##1 tx_end_p ##1 (new_tx_data && tx_sm==LOW_DIGIT));
`endif


















`ifndef COMPLETION
  // none — when an illegal character or invalid sequence is received in text mode and main_sm transitions to the end-of-line wait state until CR (0x0D) or LF (0x0A) returns main_sm to IDLE, new_tx_data remains deasserted and no response byte is transmitted on tx_data.
  P_B1_227: assert property (txt9);
`endif














`ifdef COMPLETION
  // V-BIN-18 (open) — when main_sm is in the command byte phase of binary mode and new_rx_data is asserted, addr_auto_inc and send_stat_flag capture the auto-increment and ACK option bits from rx_data from the next clock edge while main_sm, tx_sm, read_req, write_req, bin_byte_count, read_done, read_done_s, and read_data_s sequence the binary transfer.
  P_B2_4: assert property (binp18);
`endif

`ifndef COMPLETION
  // none — after Byte 2 is received on rx_data with new_rx_data high while main_sm is in the command byte phase of binary mode, addr_auto_inc remains unchanged from the next clock edge throughout the address bytes, length, and optional data stream phases until the binary command completes and main_sm returns to IDLE.
  P_B2_5: assert property (!cmd |=> $stable(addr_auto_inc));
`endif

`ifndef COMPLETION
  // none — when a Text Read (read_op active) or Text Write (write_op active) command is granted on the internal bus (int_req and int_gnt high with int_read or int_write pulsed), int_address equals the address parsed from the text command in addr_param on the same cycle regardless of the value of addr_auto_inc.
  P_B2_6: assert property (transfer && (read_op||write_op) |-> int_address==addr_param);
`endif











`ifdef COMPLETION
  // V-TXT-7 — during valid text mode command reception starting from main_sm in IDLE, main_sm progresses through the whitespace/data/address parsing phases as bytes arrive on rx_data with new_rx_data high, updating data_param with each parsed hexadecimal data digit and updating addr_param with each parsed hexadecimal address digit on the clock edge following each digit's reception.
  P_B2_17: assert property (txt7);
`endif


`ifdef COMPLETION
  // V-BIN-1 — when main_sm is in IDLE and rx_data equals 0x00 with new_rx_data high, the parser enters binary mode and captures the next four bytes received with new_rx_data high in sequence: Byte 2 as the command byte, Byte 3 into the upper byte of addr_param, Byte 4 into the lower byte of addr_param, and Byte 5 into bin_byte_count, with each register updated from the next clock edge after its byte is sampled.
  P_B2_19: assert property (binp1);
`endif


`ifdef COMPLETION
  // V-BIN-10 — during a multi-byte Binary READ or Binary WRITE with address auto-increment enabled (Byte 2 bit [1] equal to 0, reflected by addr_auto_inc), addr_param and int_address start at the received {Byte 3, Byte 4} address for the first granted bus transfer (int_read or int_write), and after each granted transfer addr_param increments so each subsequent granted transfer in the command uses the incremented int_address.
  P_B2_21: assert property ((binp10) and (transfer && (bin_read_op || bin_write_op) && issued<frame_length |-> addr_param==burst_addr));
`endif

`ifdef COMPLETION
  // V-BIN-11 — during a multi-byte Binary READ or Binary WRITE with address auto-increment disabled (Byte 2 bit [1] equal to 1, reflected by addr_auto_inc), addr_param and int_address remain unchanged at the received {Byte 3, Byte 4} address across every granted bus transfer (int_read or int_write) in the command.
  P_B2_22: assert property ((binp11) and (transfer && (bin_read_op || bin_write_op) && issued<frame_length |-> addr_param==burst_addr));
`endif

`ifdef COMPLETION
  // V-BIN-13 — after entering binary mode from IDLE on 0x00, main_sm sequences in order through the command byte, address bytes, length, and optional data stream phases while updating addr_param, data_param, and bin_byte_count as bytes are received with new_rx_data high, and returns to IDLE upon command completion.
  P_B2_23: assert property (binp13);
`endif

`ifdef COMPLETION
  // V-BIN-16 (open) — in binary mode with address auto-increment enabled (addr_auto_inc), addr_param and int_address increment after each granted bus transfer across a multi-byte Binary READ or Binary WRITE.
  P_B2_24: assert property ((binp16) and (transfer && (bin_read_op || bin_write_op) && issued<frame_length |-> addr_param==burst_addr));
`endif


`ifndef COMPLETION
  // none — a valid Text Read or Text Write command received on rx_data with new_rx_data high updates addr_param and completes with a granted int_read or int_write strobe where int_address equals addr_param
  P_B2_26: cover property (upper_read);
`endif





`ifdef COMPLETION
  // V-TXT-6 — whenever new_rx_data is low, data_param retains its value on the next clock edge regardless of changes on rx_data, and rx_data activity while new_rx_data is low does not advance main_sm from text-mode parsing states or alter addr_param or write_req.
  P_B2_31: assert property (!rx |=> $stable(data_param) && (!$rose(write_req)));
`endif


`ifdef COMPLETION
  // V-TXT-10 (open) — during a Text Write command, valid hexadecimal digits received on rx_data with new_rx_data in the data field are accumulated into 8-bit data_param before whitespace and the address field.
  P_B2_33: assert property (rx && digit && main_sm inside {WS_DATA,DATA} |=> data_param==frame_data);
`endif

`ifdef COMPLETION
  // V-BIN-7 — for a Binary WRITE command (0x00 in IDLE, command byte bits [5:4] equal to 10, address high and low bytes, and non-zero length byte N from 1 to 255) received on rx_data with new_rx_data, no int_write is issued before the first payload byte arrives, and each of the N subsequent payload bytes loads data_param and generates one int_req leading to a single one-cycle int_write strobe upon int_gnt with int_wr_data equal to data_param.
  P_B2_34: assert property ((binp7) and (payload_rx && frame_length!=256 |=> data_param==$past(rx_data)));
`endif

`ifdef COMPLETION
  // V-BIN-13 — after receiving 0x00 on rx_data with new_rx_data while main_sm is in IDLE, main_sm sequences through command byte, address bytes, length, and optional data stream phases on subsequent new_rx_data pulses while updating addr_param, bin_byte_count, and during Binary WRITE payload reception data_param, before returning to IDLE upon command completion.
  P_B2_35: assert property ((binp13) and (payload_rx |=> data_param==$past(rx_data)));
`endif

`ifdef COMPLETION
  // none — for a Binary WRITE command (0x00 in IDLE, command byte bits [5:4] equal to 10, address high and low bytes, and length byte equal to 0x00 representing 256 bytes) received on rx_data with new_rx_data, each of the 256 payload bytes loads data_param and generates one int_req leading to a single one-cycle int_write strobe upon int_gnt with int_wr_data equal to data_param.
  P_B2_36: assert property ((binp8) and (payload_rx && frame_length==256 |=> data_param==$past(rx_data)));
`endif


`ifndef COMPLETION
  // none — starting from main_sm in IDLE, a Binary WRITE command is received on rx_data with new_rx_data, loading payload bytes into data_param and completing granted bus write transactions with int_write asserted and int_wr_data equal to data_param
  P_B2_38: cover property (binary_header(32,0,0,1) ##2 (payload_rx && rx_data!=data_param) ##1 (write_req && int_gnt && data_param==$past(rx_data)) ##1 (int_write && int_wr_data==data_param));
`endif




`ifndef COMPLETION
  // none — following a granted bus read for a Binary READ command (bin_read_op asserted and int_read asserted), once int_rd_data is sampled into read_data_s, tx_sm transmits the raw binary byte value of read_data_s on tx_data with new_tx_data synchronized to tx_end_p.
  P_B2_42: assert property (raw_return);
`endif

`ifndef COMPLETION
  // none — on any clock cycle where int_read was not asserted on the preceding clock cycle, read_data_s holds its previously sampled value unchanged from the next clock edge so that tx_sm formats and transmits the intact read data.
  P_B2_43: assert property (!read_done |=> $stable(read_data_s));
`endif




`ifndef COMPLETION
  // none — a pending bus read request (read_req and int_req) is granted by int_gnt, asserting int_read for one cycle, followed on the next cycle by sampling int_rd_data into read_data_s and asserting read_done and read_done_s to trigger tx_sm,
  P_B2_47: cover property ((read_req && int_gnt) ##1 int_read ##1 read_done ##1 (read_done_s && read_data_s==$past(int_rd_data)));
`endif

`ifndef COMPLETION
  // none — a Binary READ command (bin_read_op) completes a granted bus read, samples int_rd_data into read_data_s, and transmits the raw byte on tx_data with new_tx_data synchronized to tx_end_p,
  P_B2_48: cover property (bin_read_op && int_read ##0 raw_byte);
`endif




`ifdef COMPLETION
  // none — during a text-mode read with read_op active, when read_done is asserted after int_read samples int_rd_data into read_data_s, tx_sm subsequently drives new_tx_data and tx_data synchronized to tx_end_p to transmit in order the high nibble of read_data_s as an uppercase hexadecimal ASCII character (0x30-0x39 or 0x41-0x46), the low nibble as an uppercase hexadecimal ASCII character (0x30-0x39 or 0x41-0x46), CR (0x0D), and LF (0x0A).
  P_B2_52: assert property (formatted_read);
`endif

`ifndef COMPLETION
  // none — during a binary-mode read with bin_read_op active, when read_done is asserted after int_read samples int_rd_data into read_data_s, tx_sm subsequently drives new_tx_data and tx_data to transmit the raw read_data_s byte and, if send_stat_flag is active on the final byte of bin_byte_count, transmits 0x5A after tx_end_p of that final data byte.
  P_B2_53: assert property ((raw_return) and (read_ack));
`endif

`ifndef COMPLETION
  // none — read_done is never newly asserted without a preceding int_read strobe, and a bus write strobe on int_write without int_read does not cause read_done to assert on the next clock edge.
  P_B2_54: assert property (!int_read |=> !read_done);
`endif

`ifndef COMPLETION
  // none (open) — after int_read is asserted, read_done and read_done_s indicate read completion to tx_sm starting on the following clock edge.
  P_B2_55: assert property (int_read |=> read_done ##1 read_done_s);
`endif


`ifndef COMPLETION
  // V-BUS-10 — a text-mode read with read_op active completes bus arbitration with int_req and int_gnt, asserts int_read, asserts read_done with sampled read_data_s, and drives tx_sm to transmit the four-byte ASCII hexadecimal and CR/LF response on tx_data with new_tx_data
  P_B2_57: cover property (upper_read ##[1:$] response);
`endif







`ifndef COMPLETION
  // none — read_done_s is only asserted following an int_read strobe, and is not asserted following an int_write strobe when no int_read strobe has occurred.
  P_B2_64: assert property (past_valid |=> read_done_s==$past(read_done));
`endif




`ifndef COMPLETION
  // none — read_done_s is asserted following an int_read strobe while tx_busy is high.
  P_B2_68: cover property (int_read ##2 (read_done_s && tx_busy));
`endif


`ifndef COMPLETION
  // V-BUS-1 — whenever read_req is high, int_req is high in the same cycle and remains high until int_gnt is sampled high.
  P_B2_70: assert property (read_req |-> int_req until_with int_gnt);
`endif


`ifndef COMPLETION
  // V-BUS-6 — whenever read_req is low or int_gnt is low, int_read is low in the same cycle.
  P_B2_72: assert property (int_read |-> read_req && int_gnt);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — main_sm sequences text-mode and binary-mode parsing to assert read_req for read commands and then, after read_done and read_done_s indicate captured read_data_s, triggers tx_sm response formatting.
  P_B2_73: assert property ((txt1) and (binp3) and (bus10));
`endif

`ifndef COMPLETION
  // none — when read_req is high and int_gnt is low, read_req remains high on the next clock edge.
  P_B2_74: assert property (read_req && !int_gnt |=> read_req);
`endif

`ifndef COMPLETION
  // none — when read_req is high and int_gnt is high, read_req deasserts low on the next clock edge.
  P_B2_75: assert property (read_req && int_gnt |=> !read_req);
`endif


`ifdef COMPLETION
  // none — during a Binary READ command (entered from main_sm in IDLE on rx_data equal to 0x00 with command byte bits [5:4] equal to 01), read_req is first asserted after the length byte is received on new_rx_data, and for multi-byte transfers each subsequent read_req is asserted only after tx_end_p indicates completion of the previous read byte transmission.
  P_B2_77: assert property ((binp3) and (more_reads));
`endif

`ifndef COMPLETION
  // none — during a Binary NOP command (command byte bits [5:4] equal to 00) or whenever write_req is high, read_req is low in the same cycle.
  P_B2_78: assert property (nop || write_req |-> !read_req);
`endif

`ifndef COMPLETION
  // none — read_req is asserted while int_gnt is low, stays high for at least one clock cycle, and is then granted when int_gnt becomes high and pulses int_read.
  P_B2_79: cover property ((read_req && !int_gnt) ##1 (read_req && int_gnt) ##1 int_read);
`endif

`ifndef COMPLETION
  // none — read_req is asserted while int_gnt is already high, immediately granting the read and pulsing int_read.
  P_B2_80: cover property (($rose(read_req) && int_gnt) ##1 int_read);
`endif




`ifdef COMPLETION
  // V-BIN-17 (open) — during a Binary WRITE command with command byte bit [0] equal to 1 (send_stat_flag enabled), the parser asserts new_tx_data with tx_data equal to 0x5A after the final payload byte is received on rx_data with new_rx_data.
  P_B2_84: assert property (last_write && want_ack |=> ack_byte);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — send_stat_flag is updated from command byte bit [0] on rx_data when new_rx_data is asserted while main_sm is in the binary command byte phase, and governs optional 0x5A transmission in tx_sm at binary command completion alongside read_req, write_req, bin_byte_count, read_done, read_done_s, read_data_s, and addr_auto_inc.
  P_B2_85: assert property ((decode) and (nop_ack) and (read_ack) and (write_ack));
`endif


`ifndef COMPLETION
  // none — after asynchronous active-high reset is asserted and then deasserted, send_stat_flag, main_sm, and tx_sm are initialized so that new_tx_data remains low and no 0x5A status byte is transmitted until a binary command with command byte bit [0] equal to 1 is received on rx_data with new_rx_data.
  P_B2_87: assert property ((rst2) and (nop && !rx_data[0] |=> !new_tx_data));
`endif

`ifdef COMPLETION
  // none — during a Text Write command (write_op active while main_sm is in text mode), no 0x5A status byte is transmitted on tx_data and new_tx_data remains low regardless of any prior send_stat_flag state, and during a Text Read command (read_op active while main_sm is in text mode), tx_sm transmits only the two uppercase hexadecimal ASCII characters followed by CR (0x0D) and LF (0x0A) with no trailing 0x5A byte.
  P_B2_88: assert property ((txt5) and (formatted_read));
`endif




`ifndef COMPLETION
  // V-TX-1 — whenever tx_busy transitions from high to low between consecutive clock edges, tx_end_p asserts high for one clock cycle and remains low when no high-to-low transition occurs on tx_busy.
  P_B2_92: assert property (txp1);
`endif















`ifdef COMPLETION
  // V-BIN-18 (open) — write_req is asserted after main_sm completes a valid text write command or receives a binary write payload byte, and is deasserted after the write request is granted by int_gnt.
  P_B2_107: assert property ((txt4) and (payload_write) and (bus4));
`endif

`ifndef COMPLETION
  // none — when write_req is high and int_gnt is low, write_req remains high on the next clock edge so that int_req stays asserted until int_gnt is observed.
  P_B2_108: assert property (write_req && !int_gnt |=> write_req);
`endif


`ifdef COMPLETION
  // none — during a Binary WRITE command (entered from IDLE with 0x00 followed by command byte bits [5:4] equal to 10, two address bytes, and a length byte on rx_data with new_rx_data high), each received payload byte subsequently asserts write_req to generate a bus write transaction.
  P_B2_110: assert property (payload_write);
`endif


`ifndef COMPLETION
  // none — write_req is asserted high while int_gnt is low for at least one clock cycle with int_req high, and then int_gnt asserts high causing a one-cycle int_write strobe
  P_B2_112: cover property ((write_req && !int_gnt) ##1 (write_req && int_gnt) ##1 int_write);
`endif












`ifdef COMPLETION
  // none — during a Binary READ or Binary WRITE transfer whose length is tracked by bin_byte_count with ACK enabled (command byte bit [0] equal to 1), tx_data equal to 0x5A is transmitted with new_tx_data only after the final transfer byte completes and not before.
  P_B3_10: assert property ((binp17) and (read_ack));
`endif























`ifdef COMPLETION
  // V-BIN-2 — when main_sm is not in IDLE and rx_data equals 0x00 with new_rx_data high, main_sm does not restart a new binary command frame on the next clock edge.
  P_B3_33: assert property (binp2);
`endif



























`ifdef COMPLETION
  // V-E2E-6 (open) — if new_rx_data asserts while int_req is waiting for int_gnt or while tx_sm is actively transmitting a response or ACK with tx_busy high, the parser handles the incoming byte without corrupting the ongoing bus handshake or TX sequence.
  P_B3_60: assert property ((bus3) and (txp2));
`endif


`ifndef COMPLETION
  // none — when a binary-mode command completes with ACK enabled (send_stat_flag asserted after the final Binary READ data byte, final Binary WRITE payload byte, or Binary NOP command), tx_sm transmits the fixed byte 0x5A on tx_data with new_tx_data asserted after any preceding TX byte completes via tx_end_p.
  P_B3_62: assert property ((read_ack) and (write_ack) and (nop && rx_data[0] |=> ack_byte));
`endif



`else
  // This pass starts in reset and lets reset toggle in the formal model.
  // Explicitly override default disable so asserted reset is observable.
  ResetClearsState: assert property (disable iff (1'b0) reset |=> reset_state);
  ResetRelease: assert property (disable iff (1'b0) $fell(reset) |-> reset_state);
  ResetDuringCommand: cover property (disable iff (1'b0)
    (!reset && main_sm!=IDLE) ##1 reset ##1 (reset && reset_state) ##1 (!reset && reset_state));
`endif
endmodule
