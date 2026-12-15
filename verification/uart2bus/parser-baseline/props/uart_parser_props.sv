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
  // launch_pending qualifies clean cover starts. Busy can also be high independently.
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
  wire invalid_text = rx && ((main_sm==IDLE && !(r_char||w_char||eol||rx_data==0)) ||
       (text_phase && !digit && !eol && !(space_char && main_sm!=ADDR)));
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

  property e2e5;
    (text_decode) and
    (header_fields);
  endproperty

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
  // V-RST-2 (open) — when asynchronous active-high reset is asserted, int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, tx_data, main_sm, tx_sm, and bin_byte_count are initialized immediately.
  P_B1_25: assert property (rst2);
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

`ifndef COMPLETION
  // V-BUS-9 — on every clock cycle in which int_read or int_write is asserted, int_address equals addr_param, and on every clock cycle in which int_write is asserted, int_wr_data equals data_param.
  P_B1_32: assert property (bus9);
`endif

`ifdef COMPLETION
  // V-BUS-10 — following an int_read strobe assertion, int_rd_data is sampled into read_data_s on the next clock edge and read_done and read_done_s are asserted in order to trigger tx_sm to transmit the read response.
  P_B1_33: assert property (bus10);
`endif

`ifndef COMPLETION
  // V-BUS-11 (open) — when int_req is asserted for a pending read_req or write_req and int_gnt is asserted, a one-cycle int_read or int_write pulse is issued and int_req subsequently deasserts.
  P_B1_34: assert property (bus11);
`endif

`ifndef COMPLETION
  // V-BUS-12 (open) — when a pending bus operation is granted by int_gnt, the core issues a one-cycle int_read or int_write strobe with valid int_address and int_wr_data.
  P_B1_35: assert property (bus12);
`endif

`ifdef COMPLETION
  // V-TXT-1 — starting from main_sm in IDLE, when a valid Text Read command is received on rx_data with new_rx_data (0x52 or 0x72, one or more 0x20 or 0x09 bytes, ASCII hex digits 0-9, A-F, or a-f, terminated by 0x0D or 0x0A), read_op is set and after EOL is received int_req asserts and upon int_gnt produces exactly one int_read strobe with int_address equal to the parsed hexadecimal address.
  P_B1_36: assert property (txt1);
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
  // V-BIN-3 — when a Binary READ command (0x00 in IDLE, then command byte with bits [5:4] equal to 01, address high byte, address low byte, and length byte) is received on rx_data with new_rx_data, int_req and int_read remain deasserted during the first four bytes, and after the length byte is received bin_read_op is active and the first int_req asserts leading to int_read upon int_gnt with int_address equal to the received 16-bit address.
  P_B1_41: assert property (binp3);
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
  // V-BIN-10 — during a multi-byte Binary READ or Binary WRITE (bin_read_op or bin_write_op active) with address auto-increment enabled via addr_auto_inc (command byte bit [1] = 0), int_address starts at the received 16-bit address on the first int_read or int_write strobe and increments after each granted int_read or int_write transfer.
  P_B1_44: assert property (binp10);
`endif

`ifdef COMPLETION
  // V-BIN-11 — during a multi-byte Binary READ or Binary WRITE (bin_read_op or bin_write_op active) with address auto-increment disabled via addr_auto_inc (command byte bit [1] = 1), int_address remains equal to the received 16-bit address on every granted int_read or int_write strobe in the transfer.
  P_B1_45: assert property (binp11);
`endif

`ifdef COMPLETION
  // V-BIN-12 — for a Binary NOP command (0x00 in IDLE followed by command byte with bits [5:4] equal to 00) received on rx_data with new_rx_data, int_req, int_read, and int_write remain deasserted throughout the command; if send_stat_flag is set (command byte bit [0] = 1), exactly one 0x5A byte is transmitted on tx_data with new_tx_data, and if send_stat_flag is clear (bit [0] = 0), new_tx_data remains deasserted.
  P_B1_46: assert property (binp12);
`endif

`ifdef COMPLETION
  // V-BIN-16 (open) — during a multi-byte Binary READ or Binary WRITE with auto-increment enabled via addr_auto_inc, int_address increments after each granted int_read or int_write transfer.
  P_B1_47: assert property (binp16);
`endif

`ifdef COMPLETION
  // V-BIN-19 (open) — during a multi-byte Binary READ (bin_read_op active), additional bus read requests leading to int_read are issued after each transmitted read byte and TX progression is synchronized to tx_end_p.
  P_B1_48: assert property (binp19);
`endif

`ifdef COMPLETION
  // V-E2E-1 — every valid Text Read command received on rx_data with new_rx_data from main_sm in IDLE produces exactly one granted int_read strobe at the parsed 16-bit int_address, transmits the sampled int_rd_data as two uppercase hex ASCII characters followed by CR (0x0D) and LF (0x0A) in exact order on tx_data with new_tx_data, and returns main_sm to IDLE.
  P_B1_49: assert property (e2e1);
`endif

`ifdef COMPLETION
  // V-E2E-3 — every valid Binary READ command of length N (1 to 256) received on rx_data with new_rx_data from main_sm in IDLE performs exactly N ordered granted int_read strobes at the configured incrementing or fixed int_address, transmits all N sampled int_rd_data bytes unchanged and in order on tx_data with new_tx_data, appends 0x5A if and only if send_stat_flag is set (command byte bit [0] = 1), and returns main_sm to IDLE.
  P_B1_50: assert property (e2e3);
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
  // COV-2 — a Text Read command using uppercase R (0x52), space (0x20) delimiter, uppercase hex digits 0-9 and A-F, and CR (0x0D) terminator is received on rx_data with new_rx_data, completing a granted int_read strobe and 4-byte uppercase ASCII TX response on tx_data with new_tx_data
  P_B1_54: cover property (upper_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-3 — a Text Read command using lowercase r (0x72), multiple tab (0x09) delimiters, lowercase hex digits a-f, and LF (0x0A) terminator is received on rx_data with new_rx_data, completing a granted int_read strobe and 4-byte uppercase ASCII TX response on tx_data with new_tx_data
  P_B1_55: cover property (lower_read ##1 (!rx throughout (1 ##[1:$] response)));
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
  // COV-11 — a Binary READ multi-byte transfer (length > 1) with auto-increment enabled via addr_auto_inc (bit [1] = 0) and ACK enabled via send_stat_flag (bit [0] = 1) performs multiple granted int_read strobes with incrementing int_address and transmits raw bytes followed by 0x5A on tx_data with new_tx_data
  P_B1_59: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-12 — a Binary READ multi-byte transfer (length > 1) with auto-increment disabled via addr_auto_inc (bit [1] = 1) performs multiple granted int_read strobes from the same int_address
  P_B1_60: cover property (binary_header(18,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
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
  // COV-20 — int_address takes boundary values 0x0000 and 0xFFFF during granted int_read or int_write transfers, including a multi-byte auto-incrementing binary transfer starting at 0xFFFF
  P_B1_64: cover property (binary_header(16,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-23 — back-to-back mode switching occurs with a text mode command completing and immediately followed by a binary mode command, and a binary mode command completing and immediately followed by a text mode command, exercising int_read
  P_B1_65: cover property (upper_read ##[1:$] response ##[1:$] (tx_end_p && tx_sm==LF_SENT) ##1 binary_header(16,0,0,1) ##1 read_beat ##1 lower_read);
`endif

`ifndef COMPLETION
  // V-RST-1 — while asynchronous active-high reset is asserted, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and handshake control outputs int_req, int_read, int_write, and new_tx_data are held inactive in the same cycle.
  P_B1_66: assert property (rst1);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — while reset is asserted, int_req, int_read, int_write, new_tx_data, and parser registers are initialized in the same cycle.
  P_B1_67: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-RST-3 (open) — when reset is inactive, synchronous updates to int_req and parser state registers occur only on active edges of clock.
  P_B1_68: assert property (rst3);
`endif

`ifndef COMPLETION
  // V-RST-4 — when reset is inactive, all synchronous parser state registers main_sm, tx_sm, addr_param, data_param, bin_byte_count, and registered handshake outputs including int_req update only on active edges of clock.
  P_B1_69: assert property (rst4);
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
  // V-BUS-5 — when int_req and read_req are asserted and int_gnt is observed high, uart_parser issues exactly one single-cycle pulse on int_read and does not assert int_read on the following clock cycle for that same request.
  P_B1_74: assert property (bus5);
`endif

`ifndef COMPLETION
  // V-BUS-6 — in every clock cycle, neither int_read nor int_write is asserted when int_gnt is low, when int_req is low, or when the corresponding read_req or write_req flag is not pending.
  P_B1_75: assert property (bus6);
`endif

`ifdef COMPLETION
  // V-BUS-8 — when int_gnt is continuously high and a read or write request asserts int_req, the request is granted without arbitration stall and produces its one-cycle int_read or int_write strobe.
  P_B1_76: assert property (bus8);
`endif

`ifndef COMPLETION
  // V-BUS-11 (open) — when int_req is high and int_gnt is observed high, the pending request converts to a one-cycle int_read or int_write strobe and int_req deasserts when no further request is pending.
  P_B1_77: assert property (bus11);
`endif

`ifndef COMPLETION
  // V-BUS-12 (open) — when int_req is asserted and granted by int_gnt, uart_parser issues a bus read or bus write strobe using int_address and int_wr_data.
  P_B1_78: assert property (bus12);
`endif

`ifdef COMPLETION
  // V-TXT-1 — starting with main_sm in IDLE, receiving a valid Text Read command on rx_data with new_rx_data (0x52 or 0x72, one or more 0x20 or 0x09 bytes, ASCII hex address digits 0x30-0x39, 0x41-0x46, or 0x61-0x66, terminated by 0x0D or 0x0A) asserts int_req after the terminating byte and, once int_gnt is observed, issues exactly one int_read strobe with int_address equal to the parsed hexadecimal address.
  P_B1_79: assert property (txt1);
`endif

`ifdef COMPLETION
  // V-TXT-2 — while parsing a command in text mode before the terminating CR (0x0D) or LF (0x0A) byte is received on rx_data with new_rx_data, int_req, int_read, and int_write remain deasserted in every cycle.
  P_B1_80: assert property (txt2);
`endif

`ifdef COMPLETION
  // V-TXT-4 — starting with main_sm in IDLE, receiving a valid Text Write command on rx_data with new_rx_data (0x57 or 0x77, whitespace 0x20 or 0x09, ASCII hex data byte, whitespace 0x20 or 0x09, ASCII hex address, terminated by 0x0D or 0x0A) asserts int_req after the terminating byte and, once int_gnt is observed, issues exactly one int_write strobe with int_wr_data equal to the parsed data byte and int_address equal to the parsed address.
  P_B1_81: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-6 — whenever new_rx_data is low on a clock edge, changes on rx_data do not advance main_sm, do not modify addr_param or data_param, and do not cause int_req to assert from the next clock edge.
  P_B1_82: assert property (txt6);
`endif

`ifdef COMPLETION
  // V-TXT-8 — when an illegal character or invalid token sequence is received on rx_data with new_rx_data in text mode, main_sm transitions to the end-of-line wait state, ignores all subsequent non-EOL bytes without asserting int_req, and returns to IDLE after receiving CR (0x0D) or LF (0x0A) so subsequent valid commands are accepted.
  P_B1_83: assert property (txt8);
`endif

`ifdef COMPLETION
  // V-TXT-9 — from detection of a malformed text mode command on rx_data with new_rx_data until main_sm returns to IDLE after EOL, int_req, int_read, int_write, and new_tx_data remain deasserted in every cycle.
  P_B1_84: assert property (txt9);
`endif

`ifdef COMPLETION
  // V-TXT-11 (open) — in text mode valid commands delimited by space (0x20) or tab (0x09) and terminated by CR (0x0D) or LF (0x0A) assert int_req after EOL, while invalid sequences enter the end-of-line wait state without asserting int_req.
  P_B1_85: assert property (txt11);
`endif

`ifdef COMPLETION
  // V-BIN-3 — during a Binary READ command (0x00 in IDLE followed by command byte with bits [5:4] equal to 01 on rx_data with new_rx_data), int_req remains deasserted during Bytes 1 through 4, and after Byte 5 is received int_req asserts to issue the first int_read strobe on int_gnt with int_address equal to the concatenation of Byte 3 and Byte 4.
  P_B1_86: assert property (binp3);
`endif

`ifdef COMPLETION
  // V-BIN-4 — for a Binary READ command with non-zero length byte N (1 to 255), uart_parser executes exactly N bus read transactions via int_req, int_gnt, and int_read, asserting int_req for each subsequent read only after the previous read byte has been transmitted on tx_data with new_tx_data, and transmits each sampled int_rd_data byte unchanged as a raw binary byte.
  P_B1_87: assert property (binp4);
`endif

`ifdef COMPLETION
  // V-BIN-5 — for a Binary READ command with length byte equal to 0x00, uart_parser executes exactly 256 bus read transactions via int_req, int_gnt, and int_read and transmits all 256 sampled int_rd_data bytes unchanged as raw binary bytes on tx_data with new_tx_data.
  P_B1_88: assert property (binp5);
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
  // V-BIN-12 — for a Binary NOP command (0x00 in IDLE followed by command byte with bits [5:4] equal to 00), int_req, int_read, and int_write remain deasserted throughout the command; if command byte bit [0] is 1, uart_parser transmits exactly one 0x5A byte on tx_data with new_tx_data, and if bit [0] is 0, new_tx_data remains deasserted.
  P_B1_91: assert property (binp12);
`endif

`ifdef COMPLETION
  // V-BIN-15 (open) — in binary mode, command byte bits [5:4] select NOP (00) with no int_req, READ (01) with read int_req, or WRITE (10) with write int_req.
  P_B1_92: assert property (binp15);
`endif

`ifdef COMPLETION
  // V-BIN-19 (open) — in a multi-byte Binary READ command, each subsequent int_req for a bus read is issued only after the previous read byte has been transmitted over UART.
  P_B1_93: assert property (binp19);
`endif

`ifdef COMPLETION
  // V-E2E-1 — for every valid Text Read command received on rx_data with new_rx_data starting from IDLE, uart_parser asserts int_req to perform exactly one int_read at the parsed 16-bit int_address on int_gnt, transmits the sampled int_rd_data as two uppercase hexadecimal ASCII characters followed by 0x0D and 0x0A on tx_data with new_tx_data in exact order, and returns main_sm to IDLE.
  P_B1_94: assert property (e2e1);
`endif

`ifdef COMPLETION
  // V-E2E-2 — for every valid Text Write command received on rx_data with new_rx_data starting from IDLE, uart_parser asserts int_req to perform exactly one int_write on int_gnt with the parsed 16-bit int_address and 8-bit int_wr_data, keeps new_tx_data deasserted throughout, and returns main_sm to IDLE.
  P_B1_95: assert property (e2e2);
`endif

`ifdef COMPLETION
  // V-E2E-3 — for every valid Binary READ command of length N (1 to 256, where 0x00 encodes 256), uart_parser asserts int_req to perform exactly N ordered int_read transactions on int_gnt at incrementing (bit [1] = 0) or fixed (bit [1] = 1) int_address, transmits all N sampled int_rd_data bytes unchanged in order on tx_data with new_tx_data, appends 0x5A if and only if ACK bit [0] = 1, and returns main_sm to IDLE.
  P_B1_96: assert property (e2e3);
`endif

`ifdef COMPLETION
  // V-E2E-4 — for every valid Binary WRITE command of length N (1 to 256, where 0x00 encodes 256), uart_parser asserts int_req to perform exactly N ordered int_write transactions on int_gnt with the N payload bytes unchanged on int_wr_data at incrementing (bit [1] = 0) or fixed (bit [1] = 1) int_address, transmits 0x5A on tx_data with new_tx_data if and only if ACK bit [0] = 1, and returns main_sm to IDLE.
  P_B1_97: assert property (e2e4);
`endif

`ifdef COMPLETION
  // V-E2E-5 — after completing any text mode command or end-of-line wait state recovery with main_sm in IDLE, receiving 0x00 on rx_data with new_rx_data enters binary mode and executes a binary command with its expected int_req behavior, and after completing any binary mode command with main_sm in IDLE, receiving R (0x52), r (0x72), W (0x57), or w (0x77) enters text mode and executes a text command with its expected int_req behavior.
  P_B1_98: assert property (e2e5);
`endif

`ifdef COMPLETION
  // V-E2E-6 (open) — while int_req is asserted waiting for int_gnt, int_req remains asserted until int_gnt is observed.
  P_B1_99: assert property (e2e6);
`endif

`ifndef COMPLETION
  // COV-1 — reset is asserted asynchronously and then deasserted, leaving main_sm in IDLE and handshake outputs int_req, int_read, int_write, and new_tx_data inactive
  P_B1_100: cover property (reset_exit && reset_state);
`endif

`ifndef COMPLETION
  // COV-2 — a Text Read command using uppercase R (0x52), space (0x20) delimiter, uppercase hex digits 0-9 and A-F, and CR (0x0D) asserts int_req, completes an int_read on int_gnt, and transmits a 4-byte ASCII response on tx_data with new_tx_data
  P_B1_101: cover property (upper_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-3 — a Text Read command using lowercase r (0x72), multiple tab (0x09) delimiters, lowercase hex digits a-f, and LF (0x0A) asserts int_req, completes an int_read on int_gnt, and transmits a 4-byte uppercase ASCII response on tx_data with new_tx_data
  P_B1_102: cover property (lower_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-5 — a Text Write command using uppercase W (0x57), space (0x20) delimiters, uppercase hex data and address, and CR (0x0D) asserts int_req, completes an int_write on int_gnt, and keeps new_tx_data inactive
  P_B1_103: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // COV-6 — a Text Write command using lowercase w (0x77), tab (0x09) delimiters, lowercase hex data and address, and LF (0x0A) asserts int_req, completes an int_write on int_gnt, and keeps new_tx_data inactive
  P_B1_104: cover property (!new_tx_data throughout text_write("w",9,"a","f",10));
`endif

`ifndef COMPLETION
  // COV-7 — an illegal character in text mode sends main_sm to the end-of-line wait state, ignores intermediate bytes until CR (0x0D) or LF (0x0A) without asserting int_req, returns to IDLE, and then executes a subsequent valid command that asserts int_req
  P_B1_105: cover property (invalid_text ##1 main_sm==ERROR_EOL ##1 (main_sm==ERROR_EOL && bus_quiet && byte_at("!")) ##2 byte_at(13) ##2 upper_read);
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
  // COV-10 — a Binary READ single-byte transfer (length = 1) with ACK disabled (bit [0] = 0) asserts int_req once, completes one int_read on int_gnt, and transmits one raw binary byte on tx_data with new_tx_data
  P_B1_108: cover property (binary_header(16,255,255,1) ##1 read_beat[*1] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-11 — a Binary READ multi-byte transfer (length > 1) with auto-increment enabled (bit [1] = 0) and ACK enabled (bit [0] = 1) asserts int_req for each byte, increments int_address across int_read strobes on int_gnt, and transmits raw bytes followed by 0x5A on tx_data with new_tx_data
  P_B1_109: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-12 — a Binary READ multi-byte transfer (length > 1) with auto-increment disabled (bit [1] = 1) asserts int_req and performs multiple int_read strobes on int_gnt from the same int_address
  P_B1_110: cover property (binary_header(18,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-14 — a Binary WRITE single-byte transfer (length = 1) with ACK disabled (bit [0] = 0) asserts int_req once, completes one int_write on int_gnt, and keeps new_tx_data deasserted
  P_B1_111: cover property (!new_tx_data throughout (binary_header(32,255,255,1) ##2 write_beat[*1]));
`endif

`ifndef COMPLETION
  // COV-15 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment enabled (bit [1] = 0) and ACK enabled (bit [0] = 1) asserts int_req for each payload byte, increments int_address per granted int_write, and transmits 0x5A on tx_data with new_tx_data
  P_B1_112: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-16 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment disabled (bit [1] = 1) asserts int_req and issues multiple int_write strobes on int_gnt to the same int_address
  P_B1_113: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // COV-18 — int_req stays high across multiple clock cycles while int_gnt is low before int_gnt asserts high and triggers int_read or int_write
  P_B1_114: cover property ((int_req && !int_gnt)[*3] ##1 (int_req && int_gnt) ##1 transfer);
`endif

`ifndef COMPLETION
  // COV-19 — int_gnt is continuously high while int_req asserts and immediately completes both an int_read transaction and an int_write transaction
  P_B1_115: cover property (int_gnt throughout (upper_read ##[1:$] text_write("W",32,"A","F",13)));
`endif

`ifndef COMPLETION
  // COV-24 — new_rx_data asserts while tx_busy is high or while int_req is high waiting for int_gnt
  P_B1_116: cover property (rx && ((int_req && !int_gnt) || tx_busy));
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted high, parser state, counters, and handshake control outputs including int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, and tx_data are initialized immediately and held initialized while reset remains high.
  P_B1_117: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-BUS-9 — on every clock cycle in which int_write is high, int_wr_data equals data_param and int_address equals addr_param in the same cycle, and on every clock cycle in which int_read is high, int_address equals addr_param in the same cycle.
  P_B1_118: assert property (bus9);
`endif

`ifndef COMPLETION
  // V-BUS-12 (open) — whenever int_req is asserted and int_gnt is low, int_req remains asserted from the next clock edge until int_gnt is observed, and upon grant a one-cycle int_write or int_read strobe is issued with valid int_wr_data and int_address in the strobe cycle.
  P_B1_119: assert property (bus12);
`endif

`ifdef COMPLETION
  // V-TXT-4 — starting with main_sm in IDLE, when a valid Text Write command (W 0x57 or w 0x77, whitespace 0x20 or 0x09, ASCII hex data byte, whitespace 0x20 or 0x09, ASCII hex address, terminated by CR 0x0D or LF 0x0A) is received on rx_data with new_rx_data, no bus write request is issued before EOL is received, and after EOL is received int_req asserts and upon int_gnt produces exactly one one-cycle int_write strobe with int_wr_data equal to the parsed data byte and int_address equal to the parsed address in the same cycle.
  P_B1_120: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-10 (open) — during a Text Write command received on rx_data with new_rx_data, valid hex digits (0-9, A-F, a-f) accumulate the parsed data byte for int_wr_data and parsed address for int_address before EOL, whereas an illegal character transitions main_sm to the end-of-line wait state without issuing int_write.
  P_B1_121: assert property (txt10);
`endif

`ifdef COMPLETION
  // V-BIN-7 — starting with main_sm in IDLE, when a Binary WRITE command (0x00, command byte with bits [5:4] = 10, address high, address low, and non-zero length byte N from 1 to 255) is received on rx_data with new_rx_data, no int_write occurs before the first payload byte is received, and each of the N subsequent payload bytes generates an int_req that upon int_gnt produces exactly one one-cycle int_write strobe with int_wr_data equal to that payload byte in the strobe cycle.
  P_B1_122: assert property (binp7);
`endif

`ifdef COMPLETION
  // V-BIN-8 — starting with main_sm in IDLE, when a Binary WRITE command (0x00, command byte with bits [5:4] = 10, address high, address low, and length byte 0x00) is received on rx_data with new_rx_data, the parser consumes 256 payload bytes and issues in order 256 bus write transactions (int_req followed by one-cycle int_write upon int_gnt), each with int_wr_data equal to the corresponding payload byte in the strobe cycle.
  P_B1_123: assert property (binp8);
`endif

`ifdef COMPLETION
  // V-E2E-2 — starting with main_sm in IDLE, every valid Text Write command received on rx_data with new_rx_data produces after EOL and upon int_gnt exactly one one-cycle int_write strobe with int_address equal to the parsed 16-bit address and int_wr_data equal to the parsed 8-bit data in the strobe cycle, keeps new_tx_data low throughout the command, and returns main_sm to IDLE.
  P_B1_124: assert property (e2e2);
`endif

`ifdef COMPLETION
  // V-E2E-4 — starting with main_sm in IDLE, every valid Binary WRITE command of length N (1 to 256, with length byte 0x00 meaning 256) received on rx_data with new_rx_data performs in order N one-cycle int_write strobes upon int_gnt with int_wr_data equal to the N payload bytes in order and int_address incrementing after each write when bit [1] = 0 or unchanged when bit [1] = 1, transmits 0x5A on tx_data with new_tx_data after the final payload byte if and only if bit [0] = 1, and returns main_sm to IDLE.
  P_B1_125: assert property (e2e4);
`endif

`ifndef COMPLETION
  // COV-5 — a Text Write command using uppercase W (0x57), space (0x20) delimiters, uppercase hex data and address, and CR (0x0D) termination is received on rx_data with new_rx_data and completes a granted bus write with int_write high, int_wr_data and int_address matching the parsed values, and new_tx_data remaining low
  P_B1_126: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // COV-6 — a Text Write command using lowercase w (0x77), tab (0x09) delimiters, lowercase hex data and address, and LF (0x0A) termination is received on rx_data with new_rx_data and completes a granted bus write with int_write high, int_wr_data and int_address matching the parsed values, and new_tx_data remaining low
  P_B1_127: cover property (!new_tx_data throughout text_write("w",9,"a","f",10));
`endif

`ifndef COMPLETION
  // COV-14 — a Binary WRITE single-byte transfer (length byte = 0x01) with ACK disabled (bit [0] = 0) completes one granted bus write on int_write with int_wr_data equal to the payload byte and keeps new_tx_data low
  P_B1_128: cover property (!new_tx_data throughout (binary_header(32,255,255,1) ##2 write_beat[*1]));
`endif

`ifndef COMPLETION
  // COV-15 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment enabled (bit [1] = 0) and ACK enabled (bit [0] = 1) completes granted bus writes on int_write with int_wr_data matching each payload byte, increments int_address after each granted write, and transmits 0x5A on tx_data with new_tx_data
  P_B1_129: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-16 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment disabled (bit [1] = 1) completes granted bus writes on int_write with int_wr_data matching each payload byte to the same int_address
  P_B1_130: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // COV-17 — a Binary WRITE transfer with length byte equal to 0x00 consumes 256 payload bytes on rx_data with new_rx_data and completes 256 granted bus writes on int_write with matching int_wr_data
  P_B1_131: cover property (!new_tx_data throughout (binary_header(32,255,255,0) ##2 write_beat[*256]));
`endif

`ifndef COMPLETION
  // COV-21 — data boundary values 0x00 and 0xFF occur on int_wr_data during int_write, on int_rd_data during binary reads, and on binary tx_data with new_tx_data, including receiving 0x00 on rx_data as binary address or write payload data without restarting binary mode
  P_B1_132: cover property (binary_header(32,0,0,2) ##2 byte_at(0) ##1 int_gnt ##1 (int_write && int_wr_data==0) ##2 byte_at(255) ##1 int_gnt ##1 (int_write && int_wr_data==255) ##[1:$] binary_header(16,0,0,2) ##1 (read_beat intersect (1 ##2 int_rd_data==0 ##4 1)) ##1 (read_beat intersect (1 ##2 int_rd_data==255 ##4 1)));
`endif

`ifndef COMPLETION
  // V-RST-1 — while reset is asserted, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and int_req, int_read, int_write, and new_tx_data remain deasserted on the same cycle and across reset assertion.
  P_B1_133: assert property (rst1);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted, int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, tx_data, main_sm, tx_sm, and bin_byte_count are initialized immediately while reset is active.
  P_B1_134: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-RST-3 (open) — while reset is deasserted, synchronous logic driving main_sm, tx_sm, int_req, int_read, int_write, int_address, int_wr_data, and new_tx_data updates on active edges of clock.
  P_B1_135: assert property (rst3);
`endif

`ifndef COMPLETION
  // V-RST-4 — while reset is deasserted, main_sm, tx_sm, bin_byte_count, addr_param, data_param, int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, and tx_data change value only on active edges of clock.
  P_B1_136: assert property (rst4);
`endif

`ifdef COMPLETION
  // V-BUS-4 — when write_req is pending with int_req asserted and int_gnt is observed high, int_write pulses high for exactly one clock cycle and is deasserted on the following clock cycle for that write request.
  P_B1_137: assert property (bus4);
`endif

`ifndef COMPLETION
  // V-BUS-6 — on any clock cycle where int_gnt is low or read_req is deasserted, int_read is deasserted, and on any clock cycle where int_gnt is low or write_req is deasserted, int_write is deasserted.
  P_B1_138: assert property (bus6);
`endif

`ifdef COMPLETION
  // V-BUS-8 — when int_gnt is held continuously high, any pending read_req or write_req raising int_req is granted without waiting additional arbitration cycles and produces its single-cycle int_read or int_write strobe.
  P_B1_139: assert property (bus8);
`endif

`ifndef COMPLETION
  // V-BUS-9 — on every clock cycle where int_read or int_write is asserted, int_address equals addr_param, and on every clock cycle where int_write is asserted, int_wr_data equals data_param.
  P_B1_140: assert property (bus9);
`endif

`ifndef COMPLETION
  // V-BUS-11 (open) — when int_req is high and int_gnt is observed high, a single-cycle int_read or int_write strobe is issued and int_req subsequently deasserts once the pending request is satisfied.
  P_B1_141: assert property (bus11);
`endif

`ifndef COMPLETION
  // V-BUS-12 (open) — during a pending bus transaction, int_address and int_wr_data carry the transaction address and write data when int_read or int_write is strobed.
  P_B1_142: assert property (bus12);
`endif

`ifdef COMPLETION
  // V-TXT-2 — while parsing a text mode command in main_sm before a terminating EOL byte (0x0D or 0x0A) is received on rx_data with new_rx_data asserted, int_req, int_read, and int_write remain deasserted on every cycle.
  P_B1_143: assert property (txt2);
`endif

`ifdef COMPLETION
  // V-TXT-4 — starting from main_sm in IDLE, receiving a valid Text Write command on rx_data with new_rx_data (0x57 or 0x77, one or more whitespace bytes 0x20 or 0x09, ASCII hexadecimal data byte, one or more whitespace bytes 0x20 or 0x09, ASCII hexadecimal address, terminated by 0x0D or 0x0A) asserts int_req only after the terminating EOL byte is received and, upon int_gnt, issues exactly one single-cycle int_write strobe with int_wr_data equal to the parsed data byte and int_address equal to the parsed address.
  P_B1_144: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-5 — when a valid Text Write command is executed and issues int_write, new_tx_data remains deasserted throughout the command and after int_write completes.
  P_B1_145: assert property (txt5);
`endif

`ifdef COMPLETION
  // V-TXT-8 — while parsing a text mode command in main_sm, when an illegal character or invalid token sequence is received on rx_data with new_rx_data, main_sm transitions on the next clock edge to the end-of-line wait state, keeps int_req, int_read, and int_write deasserted across all subsequent non-EOL bytes, and returns to IDLE upon receiving 0x0D or 0x0A so that a following valid command is accepted.
  P_B1_146: assert property (txt8);
`endif

`ifdef COMPLETION
  // V-TXT-9 — from the reception of an illegal character or invalid sequence in text mode until main_sm returns to IDLE after receiving 0x0D or 0x0A on rx_data with new_rx_data, int_req, int_read, int_write, and new_tx_data remain deasserted on every cycle.
  P_B1_147: assert property (txt9);
`endif

`ifdef COMPLETION
  // V-BIN-7 — starting from main_sm in IDLE, when a Binary WRITE command (0x00, command byte with bits [5:4] equal to 10, address high byte, address low byte, and non-zero length byte N from 1 to 255) is received on rx_data with new_rx_data, int_write remains deasserted before the first payload byte arrives, and each of the N payload bytes subsequently received asserts int_req and upon int_gnt issues one single-cycle int_write strobe with int_wr_data equal to that payload byte.
  P_B1_148: assert property (binp7);
`endif

`ifdef COMPLETION
  // V-BIN-8 — starting from main_sm in IDLE, when a Binary WRITE command (0x00, command byte with bits [5:4] equal to 10, address high byte, address low byte, and length byte equal to 0x00) is received on rx_data with new_rx_data, the parser consumes 256 payload bytes and issues 256 granted single-cycle int_write strobes with int_wr_data matching each respective payload byte in order.
  P_B1_149: assert property (binp8);
`endif

`ifdef COMPLETION
  // V-BIN-9 — for a Binary WRITE command issuing int_write transactions, when command byte bit [0] is 1 (enabling send_stat_flag), new_tx_data asserts once after the final payload byte with tx_data equal to 0x5A, and when command byte bit [0] is 0, new_tx_data remains deasserted throughout and after the command.
  P_B1_150: assert property (binp9);
`endif

`ifdef COMPLETION
  // V-BIN-10 — in a multi-byte Binary READ or Binary WRITE command with address auto-increment enabled (command byte bit [1] equal to 0, tracked by addr_auto_inc), int_address equals the 16-bit command address on the first granted int_read or int_write strobe and increments after each granted int_read or int_write transfer.
  P_B1_151: assert property (binp10);
`endif

`ifdef COMPLETION
  // V-BIN-11 — in a multi-byte Binary READ or Binary WRITE command with address auto-increment disabled (command byte bit [1] equal to 1, tracked by addr_auto_inc), int_address remains equal to the initial 16-bit command address on every granted int_read or int_write strobe across the entire transfer.
  P_B1_152: assert property (binp11);
`endif

`ifdef COMPLETION
  // V-BIN-12 — starting from main_sm in IDLE, when a Binary NOP command (0x00 followed by command byte with bits [5:4] equal to 00, address high byte, address low byte, and length byte) is received on rx_data with new_rx_data, int_req, int_read, and int_write remain deasserted throughout the command; if command byte bit [0] is 1, new_tx_data asserts once with tx_data equal to 0x5A, and if bit [0] is 0, new_tx_data remains deasserted.
  P_B1_153: assert property (binp12);
`endif

`ifdef COMPLETION
  // V-BIN-16 (open) — in binary mode with address auto-increment enabled (command byte bit [1] equal to 0), int_address updates after each granted int_read or int_write transfer during a multi-byte command.
  P_B1_154: assert property (binp16);
`endif

`ifdef COMPLETION
  // V-BIN-17 (open) — for a Binary WRITE command with ACK enabled (command byte bit [0] equal to 1), tx_data transmits 0x5A with new_tx_data asserted after the final payload byte and its write transfer.
  P_B1_155: assert property (binp17);
`endif

`ifdef COMPLETION
  // V-E2E-2 — every valid Text Write command received on rx_data with new_rx_data starting from main_sm in IDLE issues exactly one granted int_write strobe with int_address equal to the parsed 16-bit address and int_wr_data equal to the parsed 8-bit data, keeps new_tx_data deasserted, and returns main_sm to IDLE afterward.
  P_B1_156: assert property (e2e2);
`endif

`ifdef COMPLETION
  // V-E2E-4 — every valid Binary WRITE command of length N (1 to 255, or 256 when length byte is 0x00) received on rx_data with new_rx_data starting from main_sm in IDLE performs N ordered granted int_write strobes with int_wr_data matching the N payload bytes in order at the configured incrementing or fixed int_address values, transmits 0x5A on tx_data with new_tx_data if and only if command byte bit [0] is 1, and returns main_sm to IDLE afterward.
  P_B1_157: assert property (e2e4);
`endif

`ifdef COMPLETION
  // V-E2E-5 — after completing any text mode command or EOL error recovery and returning main_sm to IDLE, receiving 0x00 on rx_data with new_rx_data enters binary mode (allowing subsequent binary transactions such as int_write or int_read), and after completing any binary mode command and returning main_sm to IDLE, receiving 0x52, 0x72, 0x57, or 0x77 on rx_data with new_rx_data enters text mode (allowing subsequent text int_read or int_write transactions).
  P_B1_158: assert property (e2e5);
`endif

`ifndef COMPLETION
  // none — during a valid Text Read or Binary READ command, int_write remains deasserted on every cycle while int_read is issued for the read transaction.
  P_B1_159: assert property (read_op || bin_read_op |-> !int_write);
`endif

`ifndef COMPLETION
  // COV-1 — reset is asserted asynchronously and then deasserted, leaving main_sm in IDLE with int_req, int_read, int_write, and new_tx_data deasserted
  P_B1_160: cover property (reset_exit && reset_state);
`endif

`ifndef COMPLETION
  // COV-5 — a Text Write command using uppercase W (0x57), space delimiters (0x20), uppercase hexadecimal data and address on rx_data with new_rx_data, terminated by CR (0x0D), asserts int_write on int_gnt with new_tx_data remaining deasserted
  P_B1_161: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // COV-6 — a Text Write command using lowercase w (0x77), tab delimiters (0x09), lowercase hexadecimal data and address on rx_data with new_rx_data, terminated by LF (0x0A), asserts int_write on int_gnt with new_tx_data remaining deasserted
  P_B1_162: cover property (!new_tx_data throughout text_write("w",9,"a","f",10));
`endif

`ifndef COMPLETION
  // COV-7 — in text mode an illegal character on rx_data with new_rx_data causes main_sm to enter the end-of-line wait state, ignore intermediate bytes until 0x0D or 0x0A with int_req, int_read, and int_write deasserted, return to IDLE, and then execute a valid command issuing int_write or int_read
  P_B1_163: cover property (invalid_text ##1 main_sm==ERROR_EOL ##1 (main_sm==ERROR_EOL && bus_quiet && byte_at("!")) ##2 byte_at(13) ##2 upper_read);
`endif

`ifndef COMPLETION
  // COV-14 — a single-byte Binary WRITE command (length byte equal to 0x01) with ACK disabled (command byte bit [0] equal to 0) issues one granted int_write strobe and keeps new_tx_data deasserted
  P_B1_164: cover property (!new_tx_data throughout (binary_header(32,255,255,1) ##2 write_beat[*1]));
`endif

`ifndef COMPLETION
  // COV-15 — a multi-byte Binary WRITE command (length byte greater than 1) with auto-increment enabled (command byte bit [1] equal to 0) and ACK enabled (command byte bit [0] equal to 1) issues multiple granted int_write strobes with incrementing int_address and transmits 0x5A on tx_data with new_tx_data
  P_B1_165: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-16 — a multi-byte Binary WRITE command (length byte greater than 1) with auto-increment disabled (command byte bit [1] equal to 1) issues multiple granted int_write strobes with int_address unchanged across all writes
  P_B1_166: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // COV-17 — a maximum-length Binary WRITE command with length byte equal to 0x00 consumes 256 payload bytes on rx_data with new_rx_data and issues 256 granted int_write strobes
  P_B1_167: cover property (!new_tx_data throughout (binary_header(32,255,255,0) ##2 write_beat[*256]));
`endif

`ifndef COMPLETION
  // COV-18 — int_req remains asserted across multiple clock cycles while int_gnt is low before int_gnt asserts and triggers int_read or int_write
  P_B1_168: cover property ((int_req && !int_gnt)[*3] ##1 (int_req && int_gnt) ##1 transfer);
`endif

`ifndef COMPLETION
  // COV-19 — with int_gnt tied continuously high, uart_parser completes both a bus read asserting int_read and a bus write asserting int_write without arbitration stall
  P_B1_169: cover property (int_gnt throughout (upper_read ##[1:$] text_write("W",32,"A","F",13)));
`endif

`ifndef COMPLETION
  // COV-20 — int_address takes boundary values 0x0000 and 0xFFFF during granted int_write or int_read transfers, including a multi-byte auto-incrementing binary transfer starting at 0xFFFF
  P_B1_170: cover property (binary_header(16,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-23 — uart_parser performs back-to-back mode switching with a text mode command followed by a binary mode command and a binary mode command followed by a text mode command, exercising int_write and int_read across both modes
  P_B1_171: cover property (upper_read ##[1:$] response ##[1:$] (tx_end_p && tx_sm==LF_SENT) ##1 binary_header(16,0,0,1) ##1 read_beat ##1 lower_read);
`endif

`ifndef COMPLETION
  // V-RST-1 — while asynchronous active-high reset is asserted, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and handshake control outputs int_req, int_read, int_write, and new_tx_data are held inactive in the same cycle.
  P_B1_172: assert property (rst1);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted, int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, tx_data, main_sm, and tx_sm are initialized on reset assertion.
  P_B1_173: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-RST-3 (open) — when reset is deasserted, all synchronous state registers including main_sm and tx_sm and registered outputs including new_tx_data update synchronously to clock.
  P_B1_174: assert property (rst3);
`endif

`ifndef COMPLETION
  // V-RST-4 — while reset is deasserted, main_sm, tx_sm, and registered outputs including new_tx_data, tx_data, int_req, int_read, and int_write change only on active edges of clock and remain stable between active clock edges.
  P_B1_175: assert property (rst4);
`endif

`ifdef COMPLETION
  // V-TXT-3 — following a granted bus read (int_read asserted when int_gnt is high) for a Text Read command, new_tx_data asserts for exactly four byte transmissions in order with tx_data equal to the uppercase ASCII hex character for the high nibble of sampled int_rd_data (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), then the uppercase ASCII hex character for the low nibble, then CR (0x0D), and finally LF (0x0A) on the same cycle as each corresponding new_tx_data assertion.
  P_B1_176: assert property (txt3);
`endif

`ifdef COMPLETION
  // V-TXT-5 — when a valid Text Write command is received on rx_data with new_rx_data and executed via int_write, new_tx_data remains deasserted throughout the command and after the write completes until a subsequent read or ACK-enabled binary command occurs.
  P_B1_177: assert property (txt5);
`endif

`ifdef COMPLETION
  // V-TXT-9 — when an illegal character or invalid sequence is received on rx_data with new_rx_data in text mode causing main_sm to enter the end-of-line wait state, int_req, int_read, int_write, and new_tx_data remain deasserted from the invalid byte until CR (0x0D) or LF (0x0A) returns main_sm to IDLE.
  P_B1_178: assert property (txt9);
`endif

`ifdef COMPLETION
  // V-BIN-4 — for a Binary READ command (Byte 2 bits [5:4] equal to 01) with non-zero length byte N (1 to 255) received on rx_data with new_rx_data, the parser issues exactly N bus read transactions on int_read after int_gnt, issuing each subsequent read request on int_req only after the previous read byte has been transmitted, and transmits each sampled int_rd_data byte unchanged on tx_data on the same cycle new_tx_data is asserted.
  P_B1_179: assert property (binp4);
`endif

`ifdef COMPLETION
  // V-BIN-5 — for a Binary READ command (Byte 2 bits [5:4] equal to 01) with length byte equal to 0x00 received on rx_data with new_rx_data, the parser executes exactly 256 bus read transactions on int_read and transmits all 256 sampled int_rd_data bytes unchanged in order on tx_data on the same cycle as each corresponding new_tx_data assertion.
  P_B1_180: assert property (binp5);
`endif

`ifdef COMPLETION
  // V-BIN-6 — for a Binary READ command, when Byte 2 bit [0] is 1 (send_stat_flag enabled), new_tx_data asserts once with tx_data equal to 0x5A on the same cycle after the final read data byte transmission completes; when Byte 2 bit [0] is 0, no 0x5A ACK byte is transmitted on new_tx_data after the final read data byte.
  P_B1_181: assert property (binp6);
`endif

`ifdef COMPLETION
  // V-BIN-9 — for a Binary WRITE command (Byte 2 bits [5:4] equal to 10), when Byte 2 bit [0] is 1 (send_stat_flag enabled), new_tx_data asserts once with tx_data equal to 0x5A on the same cycle after the final payload byte; when Byte 2 bit [0] is 0, new_tx_data remains deasserted throughout the command.
  P_B1_182: assert property (binp9);
`endif

`ifdef COMPLETION
  // V-BIN-12 — for a Binary NOP command (Byte 2 bits [5:4] equal to 00) received on rx_data with new_rx_data, int_req, int_read, and int_write remain deasserted throughout the command; if Byte 2 bit [0] is 1 (send_stat_flag enabled), new_tx_data asserts once with tx_data equal to 0x5A on the same cycle after command completion, and if Byte 2 bit [0] is 0, new_tx_data remains deasserted.
  P_B1_183: assert property (binp12);
`endif

`ifdef COMPLETION
  // V-BIN-14 (open) — for a Binary NOP command (Byte 2 bits [5:4] equal to 00), no bus transaction is issued and when Byte 2 bit [0] is 1, 0x5A is transmitted on tx_data with new_tx_data after the command completes.
  P_B1_184: assert property (binp14);
`endif

`ifdef COMPLETION
  // V-BIN-15 (open) — in binary mode when Byte 2 bits [5:4] are 00, 01, or 10, the parser executes Binary NOP, Binary READ, or Binary WRITE and drives new_tx_data accordingly.
  P_B1_185: assert property (binp15);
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
  // V-E2E-1 — for every valid Text Read command received on rx_data with new_rx_data and terminated by CR (0x0D) or LF (0x0A), the parser issues exactly one int_read strobe at the parsed 16-bit int_address once int_gnt is observed, subsequently transmits the sampled int_rd_data on tx_data with new_tx_data as two uppercase hex ASCII characters followed by CR (0x0D) and LF (0x0A) in exact order with no lost or duplicated bytes, and returns main_sm to IDLE.
  P_B1_191: assert property (e2e1);
`endif

`ifdef COMPLETION
  // V-E2E-2 — for every valid Text Write command received on rx_data with new_rx_data and terminated by CR (0x0D) or LF (0x0A), the parser issues exactly one int_write strobe once int_gnt is observed with the parsed 16-bit address on int_address and parsed 8-bit data on int_wr_data, keeps new_tx_data deasserted for the entire command, and returns main_sm to IDLE.
  P_B1_192: assert property (e2e2);
`endif

`ifdef COMPLETION
  // V-E2E-3 — for every valid Binary READ command of length N (1 to 256, with length byte 0x00 representing 256), the parser performs exactly N ordered bus reads on int_read after int_gnt at incrementing or fixed int_address according to addr_auto_inc, transmits all N sampled int_rd_data bytes unchanged in order on tx_data with new_tx_data, appends one 0x5A byte on tx_data with new_tx_data if and only if ACK bit [0] (send_stat_flag) is 1, and returns main_sm to IDLE.
  P_B1_193: assert property (e2e3);
`endif

`ifdef COMPLETION
  // V-E2E-4 — for every valid Binary WRITE command of length N (1 to 256, with length byte 0x00 representing 256), the parser performs exactly N ordered bus writes on int_write after int_gnt with the N payload bytes on int_wr_data at incrementing or fixed int_address according to addr_auto_inc, transmits one 0x5A byte on tx_data with new_tx_data if and only if ACK bit [0] (send_stat_flag) is 1, and returns main_sm to IDLE.
  P_B1_194: assert property (e2e4);
`endif

`ifdef COMPLETION
  // V-E2E-6 (open) — when a command is in progress with int_req pending or TX bytes being sent on new_tx_data and tx_busy, valid command framing is maintained by main_sm and tx_sm.
  P_B1_195: assert property ((bus3) and (txp2) and (text_decode));
`endif

`ifndef COMPLETION
  // COV-1 — asynchronous active-high reset is asserted and then deasserted, leaving main_sm in IDLE and handshake outputs int_req, int_read, int_write, and new_tx_data inactive
  P_B1_196: cover property (reset_exit && reset_state);
`endif

`ifndef COMPLETION
  // COV-2 — a Text Read command using uppercase R (0x52), space (0x20) delimiter, uppercase hex digits 0-9 and A-F, and CR (0x0D) terminator on rx_data with new_rx_data completes a granted int_read and transmits the 4-byte uppercase ASCII response on tx_data with new_tx_data
  P_B1_197: cover property (upper_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-3 — a Text Read command using lowercase r (0x72), multiple tab (0x09) delimiters, lowercase hex digits a-f, and LF (0x0A) terminator on rx_data with new_rx_data completes a granted int_read and transmits the 4-byte uppercase ASCII response on tx_data with new_tx_data
  P_B1_198: cover property (lower_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-4 — a Text Read response transmitted on tx_data with new_tx_data formats both numeric nibbles (0-9) and alphabetic nibbles (A-F) in high and low nibble positions, including boundary int_rd_data values 0x00 and 0xFF
  P_B1_199: cover property ((upper_read ##1 int_rd_data==0 ##[1:$] response) ##[1:$] (lower_read ##1 int_rd_data==255 ##[1:$] response));
`endif

`ifndef COMPLETION
  // COV-5 — a Text Write command using uppercase W (0x57), space (0x20) delimiters, uppercase hex data and address, and CR (0x0D) terminator on rx_data with new_rx_data completes a granted int_write while new_tx_data remains deasserted
  P_B1_200: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // COV-6 — a Text Write command using lowercase w (0x77), tab (0x09) delimiters, lowercase hex data and address, and LF (0x0A) terminator on rx_data with new_rx_data completes a granted int_write while new_tx_data remains deasserted
  P_B1_201: cover property (!new_tx_data throughout text_write("w",9,"a","f",10));
`endif

`ifndef COMPLETION
  // COV-8 — a Binary NOP command with ACK disabled (Byte 2 bits [5:4] equal to 00, bit [0] equal to 0) completes on rx_data with new_rx_data with int_req, int_read, int_write, and new_tx_data remaining deasserted
  P_B1_202: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(0) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && !new_tx_data));
`endif

`ifndef COMPLETION
  // COV-9 — a Binary NOP command with ACK enabled (Byte 2 bits [5:4] equal to 00, bit [0] equal to 1) completes on rx_data with new_rx_data with no bus transaction on int_req and transmits 0x5A on tx_data with new_tx_data
  P_B1_203: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(1) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && ack_byte));
`endif

`ifndef COMPLETION
  // COV-10 — a Binary READ single-byte transfer (length equal to 1) with ACK disabled (bit [0] equal to 0) completes one granted int_read and transmits one raw binary byte on tx_data with new_tx_data
  P_B1_204: cover property (binary_header(16,255,255,1) ##1 read_beat[*1] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-11 — a Binary READ multi-byte transfer (length greater than 1) with auto-increment enabled (bit [1] equal to 0) and ACK enabled (bit [0] equal to 1) increments int_address across reads and transmits raw binary bytes followed by 0x5A on tx_data with new_tx_data
  P_B1_205: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-13 — a Binary READ maximum-length boundary transfer with length byte equal to 0x00 (256 bytes) completes all 256 bus reads on int_read and transmits all 256 raw binary bytes on tx_data with new_tx_data
  P_B1_206: cover property (binary_header(16,255,255,0) ##1 read_beat[*256] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-14 — a Binary WRITE single-byte transfer (length equal to 1) with ACK disabled (bit [0] equal to 0) issues one bus write on int_write while new_tx_data remains deasserted
  P_B1_207: cover property (!new_tx_data throughout (binary_header(32,255,255,1) ##2 write_beat[*1]));
`endif

`ifndef COMPLETION
  // COV-15 — a Binary WRITE multi-byte transfer (length greater than 1) with auto-increment enabled (bit [1] equal to 0) and ACK enabled (bit [0] equal to 1) increments int_address per granted int_write and transmits 0x5A on tx_data with new_tx_data
  P_B1_208: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-22 — new_tx_data asserts to launch a byte transmission followed by multi-cycle tx_busy assertion and falling-edge detection on tx_end_p advancing tx_sm to assert new_tx_data for the next byte
  P_B1_209: cover property ((new_tx_data && tx_sm==HIGH_DIGIT) ##1 tx_busy[*3] ##1 tx_end_p ##1 (new_tx_data && tx_sm==LOW_DIGIT));
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted high, tx_data, new_tx_data, int_req, int_read, int_write, int_address, int_wr_data, main_sm, and tx_sm are initialized asynchronously.
  P_B1_210: assert property (rst2);
`endif

`ifdef COMPLETION
  // V-TXT-3 — after int_read is asserted for a Text Read command (read_op active) and int_rd_data is sampled on the following clock cycle, new_tx_data is asserted four times in order with tx_data driven on each new_tx_data cycle to the uppercase ASCII hex code of the high nibble of sampled int_rd_data (0x30 to 0x39 for 0 to 9, 0x41 to 0x46 for 10 to 15), the uppercase ASCII hex code of the low nibble of sampled int_rd_data, 0x0D (CR), and 0x0A (LF).
  P_B1_211: assert property (txt3);
`endif

`ifdef COMPLETION
  // V-TXT-5 — throughout a valid Text Write command (write_op active) from EOL reception through int_write completion and return of main_sm to IDLE, new_tx_data remains low so no response byte is transmitted on tx_data.
  P_B1_212: assert property (txt5);
`endif

`ifdef COMPLETION
  // V-BIN-4 — when a Binary READ command (bin_read_op active) is received with a non-zero length byte N (1 to 255) in bin_byte_count, the parser issues exactly N one-cycle int_read strobes, requesting each subsequent bus read on int_req only after the previous read byte transmission completes via tx_end_p, and transmits each sampled int_rd_data byte unchanged on tx_data on the cycle new_tx_data is asserted.
  P_B1_213: assert property (binp4);
`endif

`ifdef COMPLETION
  // V-BIN-5 — when a Binary READ command (bin_read_op active) is received with length byte equal to 0x00, the parser executes exactly 256 int_read transactions and transmits all 256 sampled int_rd_data bytes unchanged as raw binary bytes on tx_data with new_tx_data asserted for each byte in order.
  P_B1_214: assert property (binp5);
`endif

`ifdef COMPLETION
  // V-BIN-6 — following the final read data byte transmission of a Binary READ command (bin_read_op active), if send_stat_flag is enabled (Byte 2 bit [0] = 1) then new_tx_data is asserted exactly once more with tx_data equal to 0x5A after tx_end_p of the final data byte, whereas if send_stat_flag is disabled (Byte 2 bit [0] = 0) then new_tx_data remains low and no trailing 0x5A byte is transmitted on tx_data.
  P_B1_215: assert property (binp6);
`endif

`ifdef COMPLETION
  // V-BIN-9 — upon completion of the final payload byte of a Binary WRITE command (bin_write_op active), if send_stat_flag is enabled (Byte 2 bit [0] = 1) then new_tx_data is asserted exactly once with tx_data equal to 0x5A, whereas if send_stat_flag is disabled (Byte 2 bit [0] = 0) then new_tx_data remains low and no byte is transmitted on tx_data.
  P_B1_216: assert property (binp9);
`endif

`ifdef COMPLETION
  // V-BIN-12 — when a Binary NOP command (Byte 2 bits [5:4] = 00) is received, int_req, int_read, and int_write remain deasserted throughout the command, and at command completion new_tx_data is asserted exactly once with tx_data equal to 0x5A when send_stat_flag is enabled (Byte 2 bit [0] = 1), or new_tx_data remains deasserted with no transmission on tx_data when send_stat_flag is disabled (Byte 2 bit [0] = 0).
  P_B1_217: assert property (binp12);
`endif

`ifdef COMPLETION
  // V-BIN-14 (open) — a Binary NOP command (Byte 2 bits [5:4] = 00) returns main_sm to IDLE without issuing any bus transaction and transmits 0x5A on tx_data with new_tx_data if send_stat_flag is enabled.
  P_B1_218: assert property (binp14);
`endif

`ifdef COMPLETION
  // V-BIN-17 (open) — in a Binary WRITE command with send_stat_flag enabled (Byte 2 bit [0] = 1), 0x5A is transmitted on tx_data with new_tx_data after the final payload byte.
  P_B1_219: assert property (write_ack);
`endif

`ifndef COMPLETION
  // V-TX-2 — during any multi-byte UART transmission (4-byte Text Read response, multi-byte Binary READ stream, or Binary READ followed by 0x5A ACK), after new_tx_data is asserted for a byte on tx_data, tx_sm advances to the next byte only after tx_end_p detects the falling edge of tx_busy, and new_tx_data is never asserted for the next byte while tx_busy is high.
  P_B1_220: assert property (txp2);
`endif

`ifndef COMPLETION
  // V-TX-3 — whenever a binary-mode ACK byte is transmitted with send_stat_flag enabled (after a Binary NOP, Binary WRITE, or final Binary READ data byte), tx_data equals 0x5A on the same clock cycle that new_tx_data is asserted.
  P_B1_221: assert property (txp3);
`endif

`ifndef COMPLETION
  // V-TX-4 — when no text-mode read response, binary-mode read byte, or enabled binary ACK byte (send_stat_flag) is pending transmission, new_tx_data remains low so no spurious byte is launched on tx_data.
  P_B1_222: assert property (txp4);
`endif

`ifndef COMPLETION
  // V-TX-5 (open) — each outgoing byte is presented on tx_data with new_tx_data asserted and subsequent bytes are synchronized to tx_end_p from tx_busy.
  P_B1_223: assert property (txp5);
`endif

`ifdef COMPLETION
  // V-E2E-1 — when a valid Text Read command (R or r, whitespace, hex address, CR or LF) is received on rx_data with new_rx_data while main_sm is in IDLE, the parser issues exactly one int_read at the parsed 16-bit int_address once int_gnt is asserted, samples int_rd_data on the next cycle, transmits on tx_data with new_tx_data the exact 4-byte sequence of high-nibble uppercase ASCII hex, low-nibble uppercase ASCII hex, 0x0D (CR), and 0x0A (LF) with no lost or duplicated bytes, and returns main_sm to IDLE.
  P_B1_224: assert property (e2e1);
`endif

`ifdef COMPLETION
  // V-E2E-3 — when a valid Binary READ command (0x00, command byte with bits [5:4] = 01, address high, address low, length byte encoding N in 1 to 256) is received on rx_data with new_rx_data while main_sm is in IDLE, the parser performs exactly N ordered int_read transactions with int_address incrementing by 1 after each granted read if addr_auto_inc is enabled (bit [1] = 0) or held fixed if disabled (bit [1] = 1), transmits all N sampled int_rd_data bytes unchanged and in order on tx_data with new_tx_data, appends exactly one 0x5A byte on tx_data if and only if send_stat_flag is enabled (bit [0] = 1), and returns main_sm to IDLE.
  P_B1_225: assert property (e2e3);
`endif

`ifdef COMPLETION
  // V-E2E-4 — when a valid Binary WRITE command (0x00, command byte with bits [5:4] = 10, address high, address low, length byte encoding N in 1 to 256, and N payload bytes) is received on rx_data with new_rx_data while main_sm is in IDLE, the parser performs exactly N ordered int_write transactions driving each payload byte unchanged on int_wr_data with int_address incrementing by 1 after each granted write if addr_auto_inc is enabled (bit [1] = 0) or held fixed if disabled (bit [1] = 1), transmits exactly one 0x5A byte on tx_data with new_tx_data if and only if send_stat_flag is enabled (bit [0] = 1), and returns main_sm to IDLE.
  P_B1_226: assert property (e2e4);
`endif

`ifndef COMPLETION
  // none — when an illegal character or invalid sequence is received in text mode and main_sm transitions to the end-of-line wait state until CR (0x0D) or LF (0x0A) returns main_sm to IDLE, new_tx_data remains deasserted and no response byte is transmitted on tx_data.
  P_B1_227: assert property (txt9);
`endif

`ifndef COMPLETION
  // COV-2 — a Text Read command using uppercase R (0x52), space (0x20) delimiter, uppercase hex digits 0-9 and A-F, and CR (0x0D) terminator on rx_data with new_rx_data completes a granted int_read and transmits the 4-byte ASCII response on tx_data with new_tx_data
  P_B1_228: cover property (upper_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-3 — a Text Read command using lowercase r (0x72), multiple tab (0x09) delimiters, lowercase hex digits a-f, and LF (0x0A) terminator on rx_data with new_rx_data completes a granted int_read and transmits the 4-byte uppercase ASCII response on tx_data with new_tx_data
  P_B1_229: cover property (lower_read ##1 (!rx throughout (1 ##[1:$] response)));
`endif

`ifndef COMPLETION
  // COV-4 — Text Read response formatting transmits both numeric nibbles (0-9 as 0x30-0x39) and alphabetic nibbles (A-F as 0x41-0x46) in high and low nibble positions on tx_data with new_tx_data, including boundary int_rd_data values 0x00 and 0xFF
  P_B1_230: cover property ((upper_read ##1 int_rd_data==0 ##[1:$] response) ##[1:$] (lower_read ##1 int_rd_data==255 ##[1:$] response));
`endif

`ifndef COMPLETION
  // COV-9 — a Binary NOP command with ACK enabled (Byte 2 bits [5:4] = 00, bit [0] = 1) completes with int_req, int_read, and int_write remaining deasserted and transmits 0x5A on tx_data with new_tx_data
  P_B1_231: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(1) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && ack_byte));
`endif

`ifndef COMPLETION
  // COV-10 — a Binary READ single-byte transfer (length byte = 0x01) with ACK disabled (bit [0] = 0) completes one granted int_read and transmits one raw binary byte on tx_data with new_tx_data
  P_B1_232: cover property (binary_header(16,255,255,1) ##1 read_beat[*1] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-11 — a Binary READ multi-byte transfer (length > 1) with auto-increment enabled (bit [1] = 0) and ACK enabled (bit [0] = 1) increments int_address across granted int_read transfers and transmits the raw binary bytes followed by 0x5A on tx_data with new_tx_data
  P_B1_233: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-13 — a Binary READ maximum-length boundary transfer with length byte equal to 0x00 (256 bytes) completes all 256 granted int_read transactions and transmits all 256 raw binary bytes on tx_data with new_tx_data
  P_B1_234: cover property (binary_header(16,255,255,0) ##1 read_beat[*256] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-15 — a Binary WRITE multi-byte transfer (length > 1) with auto-increment enabled (bit [1] = 0) and ACK enabled (bit [0] = 1) increments int_address per granted int_write and transmits 0x5A on tx_data with new_tx_data
  P_B1_235: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-21 — boundary data values 0x00 and 0xFF appear on int_wr_data, int_rd_data, and binary-mode tx_data with new_tx_data, including receiving 0x00 on rx_data as binary address or write payload data without restarting binary mode
  P_B1_236: cover property (binary_header(32,0,0,2) ##2 byte_at(0) ##1 int_gnt ##1 (int_write && int_wr_data==0) ##2 byte_at(255) ##1 int_gnt ##1 (int_write && int_wr_data==255) ##[1:$] binary_header(16,0,0,2) ##1 (read_beat intersect (1 ##2 int_rd_data==0 ##4 1)) ##1 (read_beat intersect (1 ##2 int_rd_data==255 ##4 1)));
`endif

`ifndef COMPLETION
  // COV-22 — a TX handshake flow-control sequence occurs where new_tx_data is asserted with a byte on tx_data, followed by multi-cycle tx_busy assertion and falling-edge detection on tx_end_p advancing tx_sm to transmit the next byte
  P_B1_237: cover property ((new_tx_data && tx_sm==HIGH_DIGIT) ##1 tx_busy[*3] ##1 tx_end_p ##1 (new_tx_data && tx_sm==LOW_DIGIT));
`endif

`ifdef COMPLETION
  // V-BIN-10 — in binary mode when Byte 2 is received on rx_data with new_rx_data high and rx_data bit [1] equal to 0 (auto-increment enabled, recorded in addr_auto_inc) for a multi-byte Binary READ (bin_read_op active) or Binary WRITE (bin_write_op active), int_address equals the initial 16-bit address formed from Byte 3 and Byte 4 on the first granted bus transfer (int_req and int_gnt high with int_read or int_write pulsed) and increments after each granted bus transfer for every subsequent transfer of the command.
  P_B2_1: assert property (binp10);
`endif

`ifdef COMPLETION
  // V-BIN-11 — in binary mode when Byte 2 is received on rx_data with new_rx_data high and rx_data bit [1] equal to 1 (auto-increment disabled, recorded in addr_auto_inc) for a multi-byte Binary READ (bin_read_op active) or Binary WRITE (bin_write_op active), int_address equals the initial 16-bit address formed from Byte 3 and Byte 4 on the first granted bus transfer and remains unchanged on every subsequent granted bus transfer (int_req and int_gnt high with int_read or int_write pulsed) of that command.
  P_B2_2: assert property (binp11);
`endif

`ifdef COMPLETION
  // V-BIN-16 (open) — in binary mode with auto-increment enabled (rx_data bit [1] equal to 0 on Byte 2, recorded in addr_auto_inc), int_address is initialized from Byte 3 and Byte 4 and incremented after each granted bus transfer during a multi-byte Binary READ (bin_read_op active) or Binary WRITE (bin_write_op active).
  P_B2_3: assert property (binp16);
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

`ifndef COMPLETION
  // COV-11 — a multi-byte Binary READ transfer (bin_read_op active, length greater than 1 in bin_byte_count) with auto-increment enabled (Byte 2 bit [1] equal to 0, captured in addr_auto_inc) and ACK enabled (Byte 2 bit [0] equal to 1, captured in send_stat_flag) increments int_address across granted int_read pulses and transmits raw int_rd_data bytes on tx_data followed by 0x5A
  P_B2_7: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-12 — a multi-byte Binary READ transfer (bin_read_op active, length greater than 1 in bin_byte_count) with auto-increment disabled (Byte 2 bit [1] equal to 1, captured in addr_auto_inc) issues multiple granted int_read pulses to the same int_address
  P_B2_8: cover property (binary_header(18,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-15 — a multi-byte Binary WRITE transfer (bin_write_op active, length greater than 1 in bin_byte_count) with auto-increment enabled (Byte 2 bit [1] equal to 0, captured in addr_auto_inc) and ACK enabled (Byte 2 bit [0] equal to 1, captured in send_stat_flag) increments int_address after each granted int_write pulse and transmits 0x5A on tx_data after the final payload byte
  P_B2_9: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-16 — a multi-byte Binary WRITE transfer (bin_write_op active, length greater than 1 in bin_byte_count) with auto-increment disabled (Byte 2 bit [1] equal to 1, captured in addr_auto_inc) writes all payload bytes via granted int_write pulses to the same int_address
  P_B2_10: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // COV-20 — int_address takes boundary values 0x0000 and 0xFFFF, including a multi-byte auto-incrementing binary transfer (Byte 2 bit [1] equal to 0, captured in addr_auto_inc) starting at int_address equal to 0xFFFF
  P_B2_11: cover property (binary_header(16,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when asynchronous active-high reset is asserted, addr_param and int_address along with parser state main_sm, counters, and handshake outputs int_req, int_read, and int_write are initialized immediately upon reset assertion and remain initialized while reset is high.
  P_B2_12: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-BUS-9 — on the same cycle whenever a granted bus read or write strobe (int_read or int_write) is asserted, 16-bit int_address equals addr_param, and whenever int_write is asserted, 8-bit int_wr_data equals data_param.
  P_B2_13: assert property (bus9);
`endif

`ifdef COMPLETION
  // V-TXT-1 — starting from main_sm in IDLE, receiving a valid Text Read command on rx_data with new_rx_data asserted (ASCII R 0x52 or r 0x72, one or more space 0x20 or tab 0x09 bytes, ASCII hex address digits 0-9, A-F, or a-f, terminated by CR 0x0D or LF 0x0A) parses the hexadecimal address into addr_param and only after the EOL byte is received asserts int_req and issues a single one-cycle int_read strobe on int_gnt with int_address equal to addr_param.
  P_B2_14: assert property (txt1);
`endif

`ifdef COMPLETION
  // V-TXT-4 — starting from main_sm in IDLE, receiving a valid Text Write command on rx_data with new_rx_data asserted (ASCII W 0x57 or w 0x77, whitespace 0x20 or 0x09, ASCII hex data byte, whitespace 0x20 or 0x09, ASCII hex address, terminated by CR 0x0D or LF 0x0A) parses the data byte into data_param and the address into addr_param and only after the EOL byte is received asserts int_req and issues a single one-cycle int_write strobe on int_gnt with int_wr_data equal to data_param and int_address equal to addr_param.
  P_B2_15: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-6 — while new_rx_data is low and no granted binary bus transfer is updating the address, changes on rx_data do not advance main_sm, do not alter addr_param or data_param on the next clock edge, and do not assert read_req or write_req.
  P_B2_16: assert property (txt6);
`endif

`ifdef COMPLETION
  // V-TXT-7 — during valid text mode command reception starting from main_sm in IDLE, main_sm progresses through the whitespace/data/address parsing phases as bytes arrive on rx_data with new_rx_data high, updating data_param with each parsed hexadecimal data digit and updating addr_param with each parsed hexadecimal address digit on the clock edge following each digit's reception.
  P_B2_17: assert property (txt7);
`endif

`ifdef COMPLETION
  // V-TXT-10 (open) — during text mode command reception, valid ASCII hexadecimal digits received on rx_data with new_rx_data high are accumulated into addr_param and data_param before EOL is received.
  P_B2_18: assert property (txt10);
`endif

`ifdef COMPLETION
  // V-BIN-1 — when main_sm is in IDLE and rx_data equals 0x00 with new_rx_data high, the parser enters binary mode and captures the next four bytes received with new_rx_data high in sequence: Byte 2 as the command byte, Byte 3 into the upper byte of addr_param, Byte 4 into the lower byte of addr_param, and Byte 5 into bin_byte_count, with each register updated from the next clock edge after its byte is sampled.
  P_B2_19: assert property (binp1);
`endif

`ifdef COMPLETION
  // V-BIN-3 — for a Binary READ command (Byte 2 bits [5:4] equal to 01) initiated by 0x00 in IDLE, no int_req or int_read is asserted while Bytes 1 through 4 are received, and after Byte 5 (length) is received on rx_data with new_rx_data high, the first bus read request int_req is asserted and on int_gnt issues int_read with int_address equal to addr_param holding the received high and low address bytes.
  P_B2_20: assert property (binp3);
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
  // COV-20 — addr_param and int_address reach boundary values 0x0000 and 0xFFFF during granted bus transfers (int_read or int_write), including a multi-byte auto-incrementing binary transfer (addr_auto_inc enabled) starting at 0xFFFF
  P_B2_25: cover property (binary_header(16,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // none — a valid Text Read or Text Write command received on rx_data with new_rx_data high updates addr_param and completes with a granted int_read or int_write strobe where int_address equals addr_param
  P_B2_26: cover property (upper_read);
`endif

`ifndef COMPLETION
  // none — a multi-byte binary transfer with address auto-increment disabled (addr_auto_inc disabled) executes multiple granted bus transfers (int_read or int_write) while holding addr_param and int_address constant
  P_B2_27: cover property (binary_header(18,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when asynchronous active-high reset is asserted, data_param is initialized to a defined reset state by the next clock edge.
  P_B2_28: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-BUS-9 — on every clock cycle where a bus write strobe int_write is asserted following int_req and int_gnt, int_wr_data equals data_param and int_address equals addr_param on the same cycle.
  P_B2_29: assert property (bus9);
`endif

`ifdef COMPLETION
  // V-TXT-4 — starting from main_sm in IDLE, when a valid Text Write command (W 0x57 or w 0x77, whitespace 0x20 or 0x09, ASCII hex data digits, whitespace 0x20 or 0x09, ASCII hex address digits, and EOL CR 0x0D or LF 0x0A) is received on rx_data with new_rx_data, write_req and int_req are not asserted before EOL, and after EOL is received int_req is asserted until int_gnt is observed and a single one-cycle int_write strobe is issued with int_wr_data equal to the parsed data_param and int_address equal to the parsed addr_param.
  P_B2_30: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-6 — whenever new_rx_data is low, data_param retains its value on the next clock edge regardless of changes on rx_data, and rx_data activity while new_rx_data is low does not advance main_sm from text-mode parsing states or alter addr_param or write_req.
  P_B2_31: assert property (!rx |=> $stable(data_param) && (!$rose(write_req)));
`endif

`ifdef COMPLETION
  // V-TXT-7 — during valid Text Write command reception on rx_data with new_rx_data, main_sm progresses from IDLE through whitespace/data/address parsing phases, updating data_param on the clock edge after each valid ASCII hexadecimal digit (0x30-0x39, 0x41-0x46, 0x61-0x66) in the data field and updating addr_param after each valid hexadecimal digit in the address field.
  P_B2_32: assert property (txt7);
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
  // none — starting from main_sm in IDLE, a valid Text Write command is received on rx_data with new_rx_data, accumulating data_param and addr_param and completing a granted bus write with int_write asserted and int_wr_data equal to data_param
  P_B2_37: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // none — starting from main_sm in IDLE, a Binary WRITE command is received on rx_data with new_rx_data, loading payload bytes into data_param and completing granted bus write transactions with int_write asserted and int_wr_data equal to data_param
  P_B2_38: cover property (binary_header(32,0,0,1) ##2 (payload_rx && rx_data!=data_param) ##1 (write_req && int_gnt && data_param==$past(rx_data)) ##1 (int_write && int_wr_data==data_param));
`endif

`ifdef COMPLETION
  // V-BUS-7 — when int_read is asserted on a clock cycle, on the immediately following clock cycle int_rd_data is sampled into read_data_s.
  P_B2_39: assert property (bus7);
`endif

`ifdef COMPLETION
  // V-BUS-10 — after int_read is asserted and int_rd_data is sampled into read_data_s on the following clock cycle, the read completion is marked done internally via read_done and read_done_s to trigger the TX state machine tx_sm to transmit the response.
  P_B2_40: assert property (bus10);
`endif

`ifdef COMPLETION
  // V-TXT-3 — following a granted bus read for a Text Read command (read_op asserted and int_read asserted), once int_rd_data is sampled into read_data_s, tx_sm transmits exactly four bytes on tx_data with new_tx_data synchronized to tx_end_p in order: uppercase ASCII hex for the high nibble of read_data_s (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), uppercase ASCII hex for the low nibble of read_data_s (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), CR (0x0D), and LF (0x0A).
  P_B2_41: assert property (txt3);
`endif

`ifndef COMPLETION
  // none — following a granted bus read for a Binary READ command (bin_read_op asserted and int_read asserted), once int_rd_data is sampled into read_data_s, tx_sm transmits the raw binary byte value of read_data_s on tx_data with new_tx_data synchronized to tx_end_p.
  P_B2_42: assert property (raw_return);
`endif

`ifndef COMPLETION
  // none — on any clock cycle where int_read was not asserted on the preceding clock cycle, read_data_s holds its previously sampled value unchanged from the next clock edge so that tx_sm formats and transmits the intact read data.
  P_B2_43: assert property (!read_done |=> $stable(read_data_s));
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — main_sm and tx_sm coordinate command parsing, bus read/write requests via read_req and write_req, binary transfer counting via bin_byte_count, address auto-increment via addr_auto_inc, ACK generation via send_stat_flag, and read data return via read_done, read_done_s, and read_data_s across text mode and binary mode operations.
  P_B2_44: assert property (binp18);
`endif

`ifndef COMPLETION
  // none (open) — asynchronous active-high reset initializes parser state, counters, and handshake control outputs before normal synchronous operation resumes after reset deassertion.
  P_B2_45: assert property (rst2);
`endif

`ifndef COMPLETION
  // COV-4 — Text Read response formatting from read_data_s onto tx_data with new_tx_data covers both numeric nibbles (0-9) and alphabetic nibbles (A-F) in both high and low nibble positions, including boundary values 0x00 and 0xFF in read_data_s,
  P_B2_46: cover property ((upper_read ##1 int_rd_data==0 ##[1:$] response) ##[1:$] (lower_read ##1 int_rd_data==255 ##[1:$] response));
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
  // V-BUS-10 — when int_read is asserted, on the next clock edge int_rd_data is sampled into read_data_s and read completion is marked internally via read_done and read_done_s to trigger tx_sm.
  P_B2_49: assert property (bus10);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — after an int_read strobe is issued in text mode or binary mode, read_done and read_done_s mark the sampled read_data_s complete and advance tx_sm according to the active command mode.
  P_B2_50: assert property (bus10);
`endif

`ifdef COMPLETION
  // V-BIN-19 (open) — during a multi-byte binary-mode read with bin_read_op active, after read_done marks a read complete and the byte is transmitted via new_tx_data, tx_busy, and tx_end_p, an additional bus read request is issued via read_req and int_req for each remaining byte in bin_byte_count.
  P_B2_51: assert property (binp19);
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
  // none — on the first clock edge after asynchronous active-high reset is deasserted and before any int_read strobe occurs, read_done is deasserted so no spurious read completion is signaled to tx_sm.
  P_B2_56: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-BUS-10 — a text-mode read with read_op active completes bus arbitration with int_req and int_gnt, asserts int_read, asserts read_done with sampled read_data_s, and drives tx_sm to transmit the four-byte ASCII hexadecimal and CR/LF response on tx_data with new_tx_data
  P_B2_57: cover property (upper_read ##[1:$] response);
`endif

`ifndef COMPLETION
  // none — a multi-byte binary-mode read with bin_read_op and send_stat_flag active asserts int_read, asserts read_done for each returned byte in read_data_s across bin_byte_count, transmits raw bytes on tx_data with new_tx_data synchronized to tx_end_p, and transmits the 0x5A completion byte
  P_B2_58: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifdef COMPLETION
  // V-BUS-10 — when int_read is asserted for one cycle, int_rd_data is sampled into read_data_s on the next clock edge and read completion is marked internally via read_done and read_done_s to trigger tx_sm to begin the read response.
  P_B2_59: assert property (bus10);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — after a granted int_read strobe in text mode or binary mode, returned data is sampled into read_data_s and marked done via read_done and read_done_s to advance tx_sm while main_sm, read_req, write_req, bin_byte_count, addr_auto_inc, and send_stat_flag coordinate command sequencing.
  P_B2_60: assert property (bus10);
`endif

`ifdef COMPLETION
  // V-BIN-19 (open) — during a multi-byte Binary READ when bin_read_op is active, after read_done_s triggers tx_sm to transmit a raw read byte on tx_data with new_tx_data, a subsequent bus read request via read_req and int_req is issued after the byte transmission completes with tx_end_p.
  P_B2_61: assert property (binp19);
`endif

`ifdef COMPLETION
  // none — during a Text Read when read_op is active and read_done_s triggers tx_sm, tx_sm transmits on tx_data with new_tx_data in order: the high nibble of read_data_s as an uppercase hexadecimal ASCII character (0x30-0x39 or 0x41-0x46), the low nibble as an uppercase hexadecimal ASCII character, CR (0x0D), and LF (0x0A), advancing each byte upon tx_end_p.
  P_B2_62: assert property (formatted_read);
`endif

`ifndef COMPLETION
  // none — during a Binary READ when bin_read_op is active and read_done_s triggers tx_sm, tx_sm transmits the raw sampled byte from read_data_s on tx_data with new_tx_data, and when send_stat_flag indicates ACK is enabled, transmits 0x5A after the final data byte completes with tx_end_p.
  P_B2_63: assert property ((raw_return) and (read_ack));
`endif

`ifndef COMPLETION
  // none — read_done_s is only asserted following an int_read strobe, and is not asserted following an int_write strobe when no int_read strobe has occurred.
  P_B2_64: assert property (past_valid |=> read_done_s==$past(read_done));
`endif

`ifndef COMPLETION
  // none (open) — after asynchronous active-high reset is asserted and released, read_done_s is initialized so that no read completion is signaled to tx_sm before an int_read strobe occurs.
  P_B2_65: assert property (rst2);
`endif

`ifndef COMPLETION
  // none — during a Text Read (read_op), int_req and int_gnt produce an int_read strobe, int_rd_data is sampled into read_data_s, read_done and read_done_s assert, and tx_sm transmits the formatted response on tx_data with new_tx_data.
  P_B2_66: cover property (upper_read ##[1:$] response);
`endif

`ifndef COMPLETION
  // none — during a multi-byte Binary READ (bin_read_op) with ACK enabled (send_stat_flag), int_read asserts and read_done_s triggers tx_sm to transmit raw bytes on tx_data with new_tx_data synchronized to tx_end_p, followed by another read_req and final 0x5A ACK transmission.
  P_B2_67: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // none — read_done_s is asserted following an int_read strobe while tx_busy is high.
  P_B2_68: cover property (int_read ##2 (read_done_s && tx_busy));
`endif

`ifndef COMPLETION
  // V-BUS-2 — in every clock cycle, int_req is high if and only if read_req or write_req is high in the same cycle.
  P_B2_69: assert property (bus2);
`endif

`ifndef COMPLETION
  // V-BUS-1 — whenever read_req is high, int_req is high in the same cycle and remains high until int_gnt is sampled high.
  P_B2_70: assert property (read_req |-> int_req until_with int_gnt);
`endif

`ifdef COMPLETION
  // V-BUS-5 — when read_req is high and int_gnt is high, int_read pulses high for one clock cycle and is low on the clock cycle after the pulse.
  P_B2_71: assert property (bus5);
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
  // none — after main_sm receives a valid Text Read command (starting with rx_data equal to 0x52 or 0x72, whitespace 0x20 or 0x09, hexadecimal address digits, and terminating with 0x0D or 0x0A on new_rx_data), read_req is asserted to request one bus read.
  P_B2_76: assert property (txt1);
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
  // V-BIN-6 — during a Binary READ command entered when main_sm is in IDLE with rx_data equal to 0x00 and command byte bits [5:4] equal to 01 on new_rx_data, when command byte bit [0] is 1 so send_stat_flag is enabled, after the final read data byte transmission completes on tx_end_p the parser asserts new_tx_data once with tx_data equal to 0x5A, whereas when command byte bit [0] is 0 so send_stat_flag is disabled, no 0x5A byte is transmitted after the final read data byte.
  P_B2_81: assert property (binp6);
`endif

`ifdef COMPLETION
  // V-BIN-9 — during a Binary WRITE command entered when main_sm is in IDLE with rx_data equal to 0x00 and command byte bits [5:4] equal to 10 on new_rx_data, when command byte bit [0] is 1 so send_stat_flag is enabled, after the final payload byte the parser asserts new_tx_data once with tx_data equal to 0x5A, whereas when command byte bit [0] is 0 so send_stat_flag is disabled, new_tx_data remains low throughout the command and no byte is transmitted.
  P_B2_82: assert property (binp9);
`endif

`ifdef COMPLETION
  // V-BIN-12 — during a Binary NOP command entered when main_sm is in IDLE with rx_data equal to 0x00 and command byte bits [5:4] equal to 00 on new_rx_data, int_req, int_read, and int_write remain low throughout the command, and after command completion the parser asserts new_tx_data once with tx_data equal to 0x5A when command byte bit [0] is 1 (send_stat_flag enabled), while new_tx_data remains low when command byte bit [0] is 0 (send_stat_flag disabled).
  P_B2_83: assert property (binp12);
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
  // V-TX-3 — whenever tx_sm transmits a binary-mode status byte with send_stat_flag enabled, tx_data equals 0x5A on the same cycle that new_tx_data is asserted.
  P_B2_86: assert property (txp3);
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
  // COV-9 — a Binary NOP command with command byte bits [5:4] equal to 00 and bit [0] equal to 1 (send_stat_flag enabled) completes without asserting int_req, int_read, or int_write and asserts new_tx_data with tx_data equal to 0x5A
  P_B2_89: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(1) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && ack_byte));
`endif

`ifndef COMPLETION
  // COV-11 — a multi-byte Binary READ transfer (length greater than 1) with auto-increment enabled (command byte bit [1] equal to 0, addr_auto_inc active) and ACK enabled (command byte bit [0] equal to 1, send_stat_flag enabled) increments int_address across granted reads and transmits the raw read bytes on tx_data followed by 0x5A on new_tx_data synchronized to tx_end_p
  P_B2_90: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-15 — a multi-byte Binary WRITE transfer (length greater than 1) with auto-increment enabled (command byte bit [1] equal to 0, addr_auto_inc active) and ACK enabled (command byte bit [0] equal to 1, send_stat_flag enabled) increments int_address on each granted write (int_gnt and int_write) and transmits 0x5A on tx_data with new_tx_data
  P_B2_91: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // V-TX-1 — whenever tx_busy transitions from high to low between consecutive clock edges, tx_end_p asserts high for one clock cycle and remains low when no high-to-low transition occurs on tx_busy.
  P_B2_92: assert property (txp1);
`endif

`ifndef COMPLETION
  // V-TX-2 — during multi-byte UART transmissions (Text Read response, multi-byte Binary READ stream, or trailing 0x5A ACK after Binary READ), tx_sm advances to the next byte only after tx_end_p is asserted for the previous byte, and new_tx_data is never asserted for the next byte while tx_busy remains high for the previous byte.
  P_B2_93: assert property (txp2);
`endif

`ifdef COMPLETION
  // V-TXT-3 — following a granted bus read (int_read asserted with int_gnt high) for a Text Read command (read_op active), the parser transmits in order, advancing each subsequent byte after tx_end_p, exactly four bytes on tx_data with new_tx_data: uppercase ASCII hex for the high nibble of sampled int_rd_data (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), uppercase ASCII hex for the low nibble of sampled int_rd_data (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), CR (0x0D), and LF (0x0A).
  P_B2_94: assert property (txt3);
`endif

`ifdef COMPLETION
  // V-BIN-4 — for a Binary READ command (bin_read_op active) with non-zero length N (1 to 255), assuming int_gnt is eventually asserted for each int_req and tx_busy eventually deasserts after each new_tx_data, the parser executes exactly N bus read transactions (int_read), issues each subsequent read_req only after the previous read byte transmission completes with tx_end_p, and transmits each sampled int_rd_data byte unchanged on tx_data with new_tx_data.
  P_B2_95: assert property (binp4);
`endif

`ifdef COMPLETION
  // V-BIN-6 — for a Binary READ command (bin_read_op active), after the final read data byte transmission completes with tx_end_p, the parser transmits exactly one 0x5A byte on tx_data with new_tx_data when send_stat_flag is high (command byte bit [0] = 1), and transmits no 0x5A byte when send_stat_flag is low (command byte bit [0] = 0).
  P_B2_96: assert property (binp6);
`endif

`ifdef COMPLETION
  // V-BIN-19 (open) — during a multi-byte Binary READ (bin_read_op active), each subsequent bus read request (read_req and int_req) is issued only after the previous read byte has been transmitted with tx_end_p asserted.
  P_B2_97: assert property (binp19);
`endif

`ifndef COMPLETION
  // V-TX-5 (open) — when tx_sm transmits a response or ACK byte, tx_data carries the byte value and new_tx_data pulses to start transmission while subsequent bytes wait for tx_end_p.
  P_B2_98: assert property (txp5);
`endif

`ifndef COMPLETION
  // COV-11 — a multi-byte Binary READ transfer (bin_read_op active with length > 1) with auto-increment enabled (addr_auto_inc active, command byte bit [1] = 0) and ACK enabled (send_stat_flag high, command byte bit [0] = 1) increments int_address across reads, transmits the raw read bytes on tx_data with new_tx_data advancing on tx_end_p, and transmits a trailing 0x5A ACK byte
  P_B2_99: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-22 — TX handshake flow control with new_tx_data assertion followed by multi-cycle tx_busy assertion and a falling edge on tx_busy asserting tx_end_p to advance tx_sm to the next byte
  P_B2_100: cover property ((new_tx_data && tx_sm==HIGH_DIGIT) ##1 tx_busy[*3] ##1 tx_end_p ##1 (new_tx_data && tx_sm==LOW_DIGIT));
`endif

`ifndef COMPLETION
  // none — a Text Read command (read_op active) completes a granted bus read (int_read with int_gnt high) and transmits all four response bytes (high nibble uppercase ASCII hex, low nibble uppercase ASCII hex, CR 0x0D, LF 0x0A) on tx_data with new_tx_data advancing on tx_end_p
  P_B2_101: cover property (upper_read ##[1:$] response);
`endif

`ifndef COMPLETION
  // none — a Binary READ command (bin_read_op active) with ACK disabled (send_stat_flag low, command byte bit [0] = 0) transmits the final raw read byte on tx_data with new_tx_data and completes on tx_end_p without transmitting a 0x5A byte
  P_B2_102: cover property (binary_header(16,255,255,1) ##1 read_beat[*1] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // V-BUS-1 — whenever write_req is high due to a pending bus write operation from a completed command or binary write transfer step, int_req is asserted high in the same cycle.
  P_B2_103: assert property (bus1);
`endif

`ifndef COMPLETION
  // V-BUS-2 — in every clock cycle, int_req equals the logical OR of read_req and write_req in the same cycle.
  P_B2_104: assert property (bus2);
`endif

`ifdef COMPLETION
  // V-BUS-4 — when write_req is high and int_gnt is asserted high, a single-cycle pulse is issued on int_write and int_write is low on the following clock cycle for that granted write request when no new write request arrives on new_rx_data.
  P_B2_105: assert property (bus4);
`endif

`ifndef COMPLETION
  // V-BUS-6 — in the same cycle, int_write is never asserted high when int_gnt is low or write_req is low, and int_read is never asserted high when int_gnt is low or read_req is low.
  P_B2_106: assert property (bus6);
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
  // none — after a valid Text Write command starting with ASCII W (0x57) or w (0x77), whitespace (0x20 or 0x09), hexadecimal data byte, whitespace, hexadecimal address, and EOL (CR 0x0D or LF 0x0A) is received on rx_data with new_rx_data high while main_sm starts from IDLE, write_req is subsequently asserted to request a bus write using the parsed data_param and addr_param.
  P_B2_109: assert property (txt4);
`endif

`ifdef COMPLETION
  // none — during a Binary WRITE command (entered from IDLE with 0x00 followed by command byte bits [5:4] equal to 10, two address bytes, and a length byte on rx_data with new_rx_data high), each received payload byte subsequently asserts write_req to generate a bus write transaction.
  P_B2_110: assert property (payload_write);
`endif

`ifndef COMPLETION
  // none — on the first clock edge after asynchronous active-high reset is deasserted, write_req is low so no spurious bus write request is pending on int_req.
  P_B2_111: assert property (rst2);
`endif

`ifndef COMPLETION
  // none — write_req is asserted high while int_gnt is low for at least one clock cycle with int_req high, and then int_gnt asserts high causing a one-cycle int_write strobe
  P_B2_112: cover property ((write_req && !int_gnt) ##1 (write_req && int_gnt) ##1 int_write);
`endif

`ifndef COMPLETION
  // none — a Text Write command received on rx_data with new_rx_data asserts write_req while int_gnt is high, immediately issuing int_write with int_wr_data and int_address matching data_param and addr_param
  P_B2_113: cover property (!new_tx_data throughout text_write("W",32,"A","F",13));
`endif

`ifndef COMPLETION
  // none — a Binary WRITE command with length greater than 1 received on rx_data with new_rx_data asserts write_req and completes multiple granted int_write transactions
  P_B2_114: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // V-RST-1 — while reset is asserted high, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and int_req, int_read, int_write, and new_tx_data are held low on the same cycle and until reset is deasserted.
  P_B3_1: assert property (rst1);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted high, main_sm, tx_sm, bin_byte_count, and handshake control outputs int_req, int_read, int_write, and new_tx_data are initialized immediately while reset is active.
  P_B3_2: assert property (rst2);
`endif

`ifdef COMPLETION
  // V-BIN-1 — when main_sm is in IDLE and rx_data equals 0x00 with new_rx_data asserted, main_sm enters binary mode from the next clock edge and on the four subsequent new_rx_data pulses captures Byte 2 as the command/options byte, Byte 3 into addr_param[15:8], Byte 4 into addr_param[7:0], and Byte 5 into bin_byte_count from the next clock edge after each byte.
  P_B3_3: assert property (binp1);
`endif

`ifdef COMPLETION
  // V-BIN-4 — after a Binary READ header (Byte 2 bits [5:4] equal to 01) with non-zero length byte N (1 to 255) captured into bin_byte_count, the parser issues a first read request on int_req after the length byte is received and executes exactly N bus read transactions (int_read on int_gnt), issuing each subsequent bus read request only after tx_end_p indicates the previous read byte finished transmitting, and transmits each sampled int_rd_data byte unchanged as a raw binary byte on tx_data with new_tx_data.
  P_B3_4: assert property (binp4);
`endif

`ifdef COMPLETION
  // V-BIN-5 — after a Binary READ header (Byte 2 bits [5:4] equal to 01) with length byte equal to 0x00 captured into bin_byte_count, the parser executes exactly 256 bus read transactions (int_req granted by int_gnt producing one-cycle int_read strobes), issuing each subsequent read request after tx_end_p indicates the previous byte finished transmitting, and transmits all 256 sampled int_rd_data bytes unchanged as raw binary bytes on tx_data with new_tx_data.
  P_B3_5: assert property (binp5);
`endif

`ifdef COMPLETION
  // V-BIN-7 — after a Binary WRITE header (Byte 2 bits [5:4] equal to 10) with non-zero length byte N (1 to 255) captured into bin_byte_count, int_req and int_write remain low until the first payload byte arrives on rx_data with new_rx_data, and each of the N payload bytes received generates in order exactly one bus write request on int_req leading to a one-cycle int_write strobe upon int_gnt with int_wr_data equal to that payload byte.
  P_B3_6: assert property (binp7);
`endif

`ifdef COMPLETION
  // V-BIN-8 — after a Binary WRITE header (Byte 2 bits [5:4] equal to 10) with length byte equal to 0x00 captured into bin_byte_count, the parser consumes 256 payload bytes on rx_data with new_rx_data and generates in order exactly 256 bus write transactions (int_req leading to one-cycle int_write on int_gnt) with int_wr_data matching each corresponding payload byte.
  P_B3_7: assert property (binp8);
`endif

`ifdef COMPLETION
  // V-BIN-13 — upon entering binary mode from IDLE on rx_data equal to 0x00 with new_rx_data, main_sm sequences in order through command byte, address bytes, length, and optional data stream phases while updating addr_param, data_param, and bin_byte_count, and returns to IDLE after command completion.
  P_B3_8: assert property (binp13);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — main_sm sequences binary mode phases (command byte, address bytes, length, optional data stream) and coordinates with tx_sm, read_req, write_req, bin_byte_count, read_done, read_done_s, read_data_s, addr_auto_inc, and send_stat_flag in order to complete binary transfers.
  P_B3_9: assert property (binp18);
`endif

`ifdef COMPLETION
  // none — during a Binary READ or Binary WRITE transfer whose length is tracked by bin_byte_count with ACK enabled (command byte bit [0] equal to 1), tx_data equal to 0x5A is transmitted with new_tx_data only after the final transfer byte completes and not before.
  P_B3_10: assert property ((binp17) and (read_ack));
`endif

`ifndef COMPLETION
  // COV-10 — a Binary READ single-byte transfer with length byte equal to 1 in bin_byte_count and ACK disabled (command byte bit [0] equal to 0) completes one bus read (int_read) and transmits one raw binary byte on tx_data with new_tx_data
  P_B3_11: cover property (binary_header(16,255,255,1) ##1 read_beat[*1] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-11 — a Binary READ multi-byte transfer with length greater than 1 in bin_byte_count, auto-increment enabled (command byte bit [1] equal to 0), and ACK enabled (command byte bit [0] equal to 1) increments int_address across reads and transmits raw binary bytes on tx_data followed by 0x5A
  P_B3_12: cover property (binary_header(17,255,255,2) ##1 read_beat[*2] ##1 ack_byte);
`endif

`ifndef COMPLETION
  // COV-12 — a Binary READ multi-byte transfer with length greater than 1 in bin_byte_count and auto-increment disabled (command byte bit [1] equal to 1) performs multiple bus reads from the same int_address
  P_B3_13: cover property (binary_header(18,255,255,2) ##1 read_beat[*2] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-13 — a Binary READ maximum-length boundary transfer with length byte equal to 0x00 in bin_byte_count completes all 256 bus reads (int_read) and transmits all 256 raw binary bytes on tx_data with new_tx_data
  P_B3_14: cover property (binary_header(16,255,255,0) ##1 read_beat[*256] ##1 !new_tx_data);
`endif

`ifndef COMPLETION
  // COV-14 — a Binary WRITE single-byte transfer with length byte equal to 1 in bin_byte_count and ACK disabled (command byte bit [0] equal to 0) issues one bus write (int_write) and asserts new_tx_data zero times
  P_B3_15: cover property (!new_tx_data throughout (binary_header(32,255,255,1) ##2 write_beat[*1]));
`endif

`ifndef COMPLETION
  // COV-15 — a Binary WRITE multi-byte transfer with length greater than 1 in bin_byte_count, auto-increment enabled (command byte bit [1] equal to 0), and ACK enabled (command byte bit [0] equal to 1) increments int_address after each granted write and transmits 0x5A on tx_data with new_tx_data after the final payload byte
  P_B3_16: cover property (binary_header(33,255,255,2) ##2 write_beat ##1 (write_beat intersect (1 ##1 ack_byte ##2 1)));
`endif

`ifndef COMPLETION
  // COV-16 — a Binary WRITE multi-byte transfer with length greater than 1 in bin_byte_count and auto-increment disabled (command byte bit [1] equal to 1) writes all payload bytes to the same int_address
  P_B3_17: cover property (!new_tx_data throughout (binary_header(34,255,255,2) ##2 write_beat[*2]));
`endif

`ifndef COMPLETION
  // COV-17 — a Binary WRITE maximum-length boundary transfer with length byte equal to 0x00 in bin_byte_count consumes 256 payload bytes on rx_data with new_rx_data and issues 256 bus writes (int_write)
  P_B3_18: cover property (!new_tx_data throughout (binary_header(32,255,255,0) ##2 write_beat[*256]));
`endif

`ifndef COMPLETION
  // V-RST-1 — while reset is asserted high, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and int_req, int_read, int_write, and new_tx_data are held inactive.
  P_B3_19: assert property (rst1);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted high, main_sm, int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, and tx_data are initialized.
  P_B3_20: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-RST-3 (open) — when reset is deasserted, main_sm and all synchronous parser logic update synchronously to clock.
  P_B3_21: assert property (rst3);
`endif

`ifndef COMPLETION
  // V-RST-4 — while reset is low, main_sm, tx_sm, addr_param, data_param, bin_byte_count, and registered handshake outputs int_req, int_read, int_write, and new_tx_data change value only on active edges of clock and remain stable between active edges of clock.
  P_B3_22: assert property (rst4);
`endif

`ifdef COMPLETION
  // V-TXT-1 — when main_sm is in IDLE and a valid Text Read command is received on rx_data with new_rx_data high (0x52 or 0x72, one or more 0x20 or 0x09 whitespace bytes, ASCII hexadecimal address digits 0x30-0x39, 0x41-0x46, or 0x61-0x66, terminated by 0x0D or 0x0A), int_req is asserted only after the terminating EOL byte is received and, once int_gnt is observed, exactly one one-cycle int_read strobe is issued with int_address equal to the parsed hexadecimal address.
  P_B3_23: assert property (txt1);
`endif

`ifdef COMPLETION
  // V-TXT-2 — while main_sm is in text mode parsing a command prior to receiving a terminating CR (0x0D) or LF (0x0A) on rx_data with new_rx_data high, int_req, int_read, and int_write remain low on every cycle.
  P_B3_24: assert property (txt2);
`endif

`ifdef COMPLETION
  // V-TXT-4 — when main_sm is in IDLE and a valid Text Write command is received on rx_data with new_rx_data high (0x57 or 0x77, whitespace 0x20 or 0x09, ASCII hexadecimal data byte, whitespace 0x20 or 0x09, ASCII hexadecimal address, terminated by 0x0D or 0x0A), int_req is asserted only after the terminating EOL byte is received and, once int_gnt is observed, exactly one one-cycle int_write strobe is issued with int_wr_data equal to the parsed data byte and int_address equal to the parsed address.
  P_B3_25: assert property (txt4);
`endif

`ifdef COMPLETION
  // V-TXT-6 — while new_rx_data is low, changes on rx_data do not cause main_sm to advance from the next clock edge, do not alter addr_param or data_param, and do not initiate new bus requests on int_req.
  P_B3_26: assert property (txt6);
`endif

`ifdef COMPLETION
  // V-TXT-7 — during reception of a valid text mode command on rx_data with new_rx_data high starting from IDLE, main_sm progresses from IDLE through whitespace/data/address parsing states on subsequent clock edges while accumulating parsed hexadecimal data into data_param and parsed hexadecimal address into addr_param.
  P_B3_27: assert property (txt7);
`endif

`ifdef COMPLETION
  // V-TXT-8 — when main_sm is in text mode and an illegal character or invalid token sequence is received on rx_data with new_rx_data high, main_sm transitions to the end-of-line wait state from the next clock edge, ignores all subsequent non-EOL bytes without asserting int_req, int_read, or int_write, and returns to IDLE after receiving CR (0x0D) or LF (0x0A) with new_rx_data high so that subsequent valid commands are accepted.
  P_B3_28: assert property (txt8);
`endif

`ifdef COMPLETION
  // V-TXT-9 — whenever a malformed text mode command is received while main_sm is in text mode, int_req, int_read, int_write, and new_tx_data remain low from the illegal byte through EOL recovery back to IDLE.
  P_B3_29: assert property (txt9);
`endif

`ifdef COMPLETION
  // V-TXT-10 (open) — when main_sm parses a Text Read or Text Write command, hexadecimal ASCII digits on rx_data with new_rx_data high are accumulated into data_param and addr_param.
  P_B3_30: assert property (txt10);
`endif

`ifdef COMPLETION
  // V-TXT-11 (open) — when main_sm is in IDLE or parsing a text mode command, whitespace (0x20 or 0x09) delimits fields and CR (0x0D) or LF (0x0A) terminates the line.
  P_B3_31: assert property (txt11);
`endif

`ifdef COMPLETION
  // V-BIN-1 — when main_sm is in IDLE and rx_data equals 0x00 with new_rx_data high, main_sm enters binary mode from the next clock edge and parses the subsequent four bytes received with new_rx_data high as command/options byte, address high byte into addr_param, address low byte into addr_param, and length byte into bin_byte_count in that order.
  P_B3_32: assert property (binp1);
`endif

`ifdef COMPLETION
  // V-BIN-2 — when main_sm is not in IDLE and rx_data equals 0x00 with new_rx_data high, main_sm does not restart a new binary command frame on the next clock edge.
  P_B3_33: assert property (binp2);
`endif

`ifdef COMPLETION
  // V-BIN-13 — after entering binary mode on 0x00 in IDLE, main_sm sequences in order through command byte, address bytes, length, and optional data stream phases as bytes arrive on rx_data with new_rx_data high while updating addr_param, data_param, and bin_byte_count, and returns to IDLE upon command completion.
  P_B3_34: assert property (binp13);
`endif

`ifdef COMPLETION
  // V-BIN-14 (open) — when main_sm receives a Binary NOP command (command byte bits [5:4] equal to 00), no bus transaction is issued on int_req, int_read, or int_write, and 0x5A is transmitted on tx_data with new_tx_data if command byte bit [0] is 1 before returning main_sm to IDLE.
  P_B3_35: assert property (binp14);
`endif

`ifdef COMPLETION
  // V-BIN-15 (open) — in binary mode main_sm decodes command byte bits [5:4] as 00 for NOP, 01 for READ, and 10 for WRITE, bit [1] for address auto-increment, and bit [0] for ACK enable.
  P_B3_36: assert property (binp15);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — main_sm and tx_sm coordinate command parsing, bus request flags read_req and write_req, read return tracking read_done, read_done_s, and read_data_s, binary transfer count bin_byte_count, auto-increment control addr_auto_inc, and ACK flag send_stat_flag across text and binary modes.
  P_B3_37: assert property (binp18);
`endif

`ifdef COMPLETION
  // V-E2E-1 — for every valid Text Read command received on rx_data with new_rx_data starting when main_sm is in IDLE, exactly one bus read is executed via int_req, int_gnt, and a one-cycle int_read at the parsed 16-bit int_address, the int_rd_data sampled on the cycle following int_read is transmitted on tx_data with new_tx_data as two uppercase hexadecimal ASCII characters followed by 0x0D and 0x0A in exact order synchronized to tx_end_p, and main_sm returns to IDLE.
  P_B3_38: assert property (e2e1);
`endif

`ifdef COMPLETION
  // V-E2E-2 — for every valid Text Write command received on rx_data with new_rx_data starting when main_sm is in IDLE, exactly one bus write is executed via int_req, int_gnt, and a one-cycle int_write with the parsed 16-bit int_address and 8-bit int_wr_data, new_tx_data remains low throughout the command, and main_sm returns to IDLE.
  P_B3_39: assert property (e2e2);
`endif

`ifdef COMPLETION
  // V-E2E-3 — for every valid Binary READ command (0x00 in IDLE, Byte 2 bits [5:4] equal to 01, length N where 0 denotes 256) received on rx_data with new_rx_data, exactly N ordered bus reads are executed via int_req, int_gnt, and one-cycle int_read pulses at incrementing addresses when bit [1] is 0 or fixed int_address when bit [1] is 1, all N sampled int_rd_data bytes are transmitted unchanged and in order on tx_data with new_tx_data synchronized to tx_end_p, 0x5A is transmitted after the final data byte if and only if bit [0] is 1, and main_sm returns to IDLE.
  P_B3_40: assert property (e2e3);
`endif

`ifdef COMPLETION
  // V-E2E-4 — for every valid Binary WRITE command (0x00 in IDLE, Byte 2 bits [5:4] equal to 10, length N where 0 denotes 256) received on rx_data with new_rx_data, exactly N ordered bus writes are executed via int_req, int_gnt, and one-cycle int_write pulses with the N payload bytes unchanged and in order on int_wr_data at incrementing addresses when bit [1] is 0 or fixed int_address when bit [1] is 1, 0x5A is transmitted on tx_data with new_tx_data after the final payload byte if and only if bit [0] is 1, and main_sm returns to IDLE.
  P_B3_41: assert property (e2e4);
`endif

`ifdef COMPLETION
  // V-E2E-5 — once main_sm returns to IDLE after completing any text mode command or EOL error recovery, receiving 0x00 on rx_data with new_rx_data enters binary mode on the next clock edge, and once main_sm returns to IDLE after completing any binary mode command, receiving 0x52, 0x72, 0x57, or 0x77 on rx_data with new_rx_data enters text mode on the next clock edge.
  P_B3_42: assert property (e2e5);
`endif

`ifndef COMPLETION
  // V-E2E-6 (open) — new_rx_data can assert while int_req is waiting for int_gnt or while tx_busy is high during a TX response or ACK transmission.
  P_B3_43: cover property (rx && ((int_req && !int_gnt) || tx_busy));
`endif

`ifndef COMPLETION
  // COV-1 — reset is asserted asynchronously and then deasserted, leaving main_sm in IDLE with int_req, int_read, int_write, and new_tx_data inactive
  P_B3_44: cover property (reset_exit && reset_state);
`endif

`ifndef COMPLETION
  // COV-7 — in text mode an illegal character on rx_data with new_rx_data causes main_sm to enter the end-of-line wait state, ignore intermediate bytes until CR (0x0D) or LF (0x0A), return to IDLE with int_req, int_read, and int_write remaining low, and then execute a valid command
  P_B3_45: cover property (invalid_text ##1 main_sm==ERROR_EOL ##1 (main_sm==ERROR_EOL && bus_quiet && byte_at("!")) ##2 byte_at(13) ##2 upper_read);
`endif

`ifndef COMPLETION
  // COV-8 — starting from main_sm in IDLE, a Binary NOP command with ACK disabled (0x00 followed by Byte 2 with bits [5:4] equal to 00 and bit [0] equal to 0) completes and returns main_sm to IDLE with int_req, int_read, int_write, and new_tx_data remaining low
  P_B3_46: cover property ((command_ready && byte_at(0) && bus_quiet) ##2 (byte_at(0) && bus_quiet) ##1 (main_sm==IDLE && bus_quiet && !new_tx_data));
`endif

`ifndef COMPLETION
  // COV-21 — boundary values 0x00 and 0xFF occur on int_wr_data, int_rd_data, and binary tx_data, including receiving 0x00 on rx_data with new_rx_data as binary address or write payload data while main_sm is not in IDLE without restarting binary mode
  P_B3_47: cover property (binary_header(32,0,0,2) ##2 byte_at(0) ##1 int_gnt ##1 (int_write && int_wr_data==0) ##2 byte_at(255) ##1 int_gnt ##1 (int_write && int_wr_data==255) ##[1:$] binary_header(16,0,0,2) ##1 (read_beat intersect (1 ##2 int_rd_data==0 ##4 1)) ##1 (read_beat intersect (1 ##2 int_rd_data==255 ##4 1)));
`endif

`ifndef COMPLETION
  // COV-23 — back-to-back mode switching occurs with main_sm completing a text mode command and immediately entering a binary mode command, and completing a binary mode command and immediately entering a text mode command
  P_B3_48: cover property (upper_read ##[1:$] response ##[1:$] (tx_end_p && tx_sm==LF_SENT) ##1 binary_header(16,0,0,1) ##1 read_beat ##1 lower_read);
`endif

`ifndef COMPLETION
  // COV-24 — new_rx_data asserts while tx_busy is high or while int_req is asserted waiting for int_gnt during main_sm operation
  P_B3_49: cover property (rx && ((int_req && !int_gnt) || tx_busy));
`endif

`ifndef COMPLETION
  // V-RST-1 — while asynchronous active-high reset is asserted, main_sm is initialized to IDLE, tx_sm and bin_byte_count are initialized, and handshake control outputs int_req, int_read, int_write, and new_tx_data are held inactive in the same cycle.
  P_B3_50: assert property (rst1);
`endif

`ifndef COMPLETION
  // V-RST-2 (open) — when reset is asserted, tx_sm and parser state, counters, and handshake control outputs int_req, int_read, int_write, int_address, int_wr_data, new_tx_data, and tx_data are initialized immediately upon reset assertion.
  P_B3_51: assert property (rst2);
`endif

`ifndef COMPLETION
  // V-RST-3 (open) — when reset is inactive, tx_sm and all synchronous parser logic update synchronously to clock on each active clock edge.
  P_B3_52: assert property (rst3);
`endif

`ifndef COMPLETION
  // V-RST-4 — when reset is deasserted, tx_sm, main_sm, bin_byte_count, and registered handshake outputs int_req, int_read, int_write, and new_tx_data remain stable between active edges of clock and update only on active edges of clock.
  P_B3_53: assert property (rst4);
`endif

`ifdef COMPLETION
  // V-BUS-10 — when int_read is asserted for a read transaction, int_rd_data is sampled into read_data_s on the following clock cycle and marked done via read_done and read_done_s, subsequently triggering tx_sm to leave its idle phase and begin transmitting the read response.
  P_B3_54: assert property (bus10);
`endif

`ifdef COMPLETION
  // V-TXT-3 — after a granted bus read for a Text Read command (read_op active and read_done_s asserted with sampled read_data_s), tx_sm drives exactly four sequential transmissions on tx_data qualified by new_tx_data in order: uppercase ASCII hex of the high nibble of read_data_s (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), uppercase ASCII hex of the low nibble of read_data_s (0x30-0x39 for 0-9, 0x41-0x46 for 10-15), 0x0D (CR), and 0x0A (LF).
  P_B3_55: assert property (txt3);
`endif

`ifdef COMPLETION
  // V-BIN-18 (open) — main_sm and tx_sm transition through text-mode and binary-mode parsing and TX formatting phases in order with read_req, write_req, bin_byte_count, read_done, read_done_s, read_data_s, addr_auto_inc, and send_stat_flag coordinating bus requests and responses across clock cycles.
  P_B3_56: assert property (binp18);
`endif

`ifndef COMPLETION
  // V-TX-2 — during multi-byte UART transmissions (Text Read four-byte response, multi-byte Binary READ stream, or trailing 0x5A ACK after Binary READ), tx_sm advances to each subsequent byte only after tx_end_p detects a falling edge of tx_busy, and never asserts new_tx_data for the next byte while tx_busy remains high from the previous byte.
  P_B3_57: assert property (txp2);
`endif

`ifndef COMPLETION
  // V-TX-4 — whenever tx_sm has no pending read response from read_done_s (in text mode or binary mode) and no enabled binary ACK from send_stat_flag, including after Text Write commands or Binary NOP commands with ACK disabled, new_tx_data remains deasserted on every clock cycle.
  P_B3_58: assert property (txp4);
`endif

`ifndef COMPLETION
  // V-TX-5 (open) — when tx_sm transmits a response or ACK byte, new_tx_data is asserted with valid tx_data and subsequent bytes wait for tx_end_p from tx_busy falling-edge detection.
  P_B3_59: assert property (txp5);
`endif

`ifdef COMPLETION
  // V-E2E-6 (open) — if new_rx_data asserts while int_req is waiting for int_gnt or while tx_sm is actively transmitting a response or ACK with tx_busy high, the parser handles the incoming byte without corrupting the ongoing bus handshake or TX sequence.
  P_B3_60: assert property ((bus3) and (txp2));
`endif

`ifndef COMPLETION
  // none — after a granted bus read for a Binary READ command (bin_read_op active and read_done_s asserted with sampled read_data_s), tx_sm drives the raw sampled read_data_s byte directly onto tx_data with new_tx_data asserted in the transmission sequence without ASCII hex conversion.
  P_B3_61: assert property (raw_return);
`endif

`ifndef COMPLETION
  // none — when a binary-mode command completes with ACK enabled (send_stat_flag asserted after the final Binary READ data byte, final Binary WRITE payload byte, or Binary NOP command), tx_sm transmits the fixed byte 0x5A on tx_data with new_tx_data asserted after any preceding TX byte completes via tx_end_p.
  P_B3_62: assert property ((read_ack) and (write_ack) and (nop && rx_data[0] |=> ack_byte));
`endif

`ifndef COMPLETION
  // COV-22 — new_tx_data is asserted followed by a multi-cycle tx_busy assertion and falling-edge detection on tx_end_p that advances tx_sm to transmit the next byte
  P_B3_63: cover property ((new_tx_data && tx_sm==HIGH_DIGIT) ##1 tx_busy[*3] ##1 tx_end_p ##1 (new_tx_data && tx_sm==LOW_DIGIT));
`endif

`ifndef COMPLETION
  // COV-24 — new_rx_data arrives while tx_sm is transmitting with tx_busy high or while int_req is high waiting for int_gnt
  P_B3_64: cover property (rx && ((int_req && !int_gnt) || tx_busy));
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
