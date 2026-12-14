// Directed reproduction at one RX/TX byte per 100 parser clocks.
module rate_repro;
  localparam BYTE_CLOCKS=100;
  logic clock=0, reset=0, new_rx_data=0, tx_busy=0, int_gnt=0;
  logic [7:0] rx_data=0;
  wire [7:0] tx_data, int_wr_data;
  wire [15:0] int_address;
  wire int_req, int_read, int_write, new_tx_data;
  int cycle=0, busy_left=0, reads=0, writes=0, sent=0;
  int ack_cycle=0, write_cycle=0, ack_count=0;
  logic [7:0] last_write_data=0;
  uart_parser #(.AW(16)) dut (
    .clock, .reset, .rx_data, .new_rx_data, .tx_busy, .tx_data, .new_tx_data,
    .int_req, .int_gnt, .int_read, .int_write, .int_address, .int_wr_data,
    .int_rd_data(8'hA7)
  );
  always #5 clock=~clock;
  always @(posedge clock) begin
    cycle++;
    if (reset) begin
      reads=0; writes=0; sent=0; ack_count=0;
      ack_cycle=0; write_cycle=0; last_write_data=0;
    end else begin
      if (int_read) reads++;
      if (int_write) begin
        writes++;
        last_write_data=int_wr_data;
        write_cycle=cycle;
      end
      if (new_tx_data && !tx_busy) begin
        sent++;
        if (tx_data==8'h5a) begin
          ack_cycle=cycle;
          ack_count++;
        end
      end
    end
  end
  // Accept a ready launch at the active clock and drive busy for the next 100 samples.
  always @(posedge clock) begin
    if (reset) busy_left=0;
    else if (new_tx_data && !tx_busy) busy_left=BYTE_CLOCKS;
    else if (busy_left>0) busy_left--;
    tx_busy <= busy_left!=0;
  end
  task automatic reset_dut(input bit grant);
    @(negedge clock);
    reset=1; int_gnt=grant;
    repeat (2) @(negedge clock);
    reset=0;
  endtask
  task automatic send_byte(input logic [7:0] value);
    rx_data=value;
    new_rx_data=1;
    @(negedge clock);
    new_rx_data=0;
    repeat (BYTE_CLOCKS-1) @(negedge clock);
  endtask
  task automatic write_header(input logic [7:0] command_byte, length);
    send_byte(0); send_byte(command_byte);
    send_byte(0); send_byte(0); send_byte(length);
  endtask
  initial begin
    reset_dut(1);
    send_byte(0); send_byte(0);
    if (ack_count!=1) $fatal(1,"Expected observed unsolicited ACK");
    $display("ACK-disabled NOP emitted 5A");

    reset_dut(1);
    send_byte("R"); send_byte("1"); send_byte(13);
    if (reads!=1) $fatal(1,"Expected observed read without whitespace");
    $display("R1 CR issued a read without the required separator");

    reset_dut(1);
    send_byte("R"); send_byte(" "); send_byte("1"); send_byte("!");
    if (reads!=1) $fatal(1,"Expected observed read before EOL");
    $display("R 1! issued a read before CR or LF");

    reset_dut(0);
    write_header(8'h20,2);
    send_byte(8'h11); send_byte(8'h22);
    int_gnt=1;
    repeat (8) @(negedge clock);
    if (writes!=1 || last_write_data!=8'h22)
      $fatal(1,"Expected observed lost first write payload");
    $display("Grant held across two payloads produced one write of 22");

    reset_dut(0);
    write_header(8'h21,1);
    send_byte(8'h11);
    if (ack_count!=1 || writes!=0) $fatal(1,"Expected ACK while last write is pending");
    int_gnt=1;
    repeat (8) @(negedge clock);
    if (writes!=1 || ack_cycle>=write_cycle) $fatal(1,"Expected ACK before write");
    $display("Binary WRITE ACK launched before write strobe by %0d cycles",write_cycle-ack_cycle);

    reset_dut(1);
    send_byte("R"); send_byte(" "); send_byte("1"); send_byte(13);
    send_byte(0); send_byte(1);
    repeat (500) @(negedge clock);
    if (reads!=1 || sent!=4 || ack_count!=0)
      $fatal(1,"Expected text response and dropped NOP ACK");
    $display("Enabled NOP ACK was dropped during the four-byte text response");
    $finish;
  end
endmodule
