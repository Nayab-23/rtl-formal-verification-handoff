`timescale 1ns/1ps
module apb_spec_directed;
  logic PCLK = 0, PRESETn = 0;
  logic [31:0] PADDR = 0, PWDATA = 0;
  logic PSELx = 0, PENABLE = 0, PWRITE = 0;
  wire [31:0] PRDATA;
  wire PREADY, PSLVERR, INT_TX, INT_RX, SDA_ENABLE, SCL_ENABLE;
  tri SDA, SCL;
  pullup (SDA);
  pullup (SCL);
  logic peer_pull_sda = 0;
  assign SDA = peer_pull_sda ? 1'b0 : 1'bz;
  i2c dut (.*);

  logic reset_fifo = 1, wr_en = 0, rd_en = 0;
  wire f_full, f_empty;
  wire [31:0] data_out;
  fifo isolated (.clock(PCLK), .reset(reset_fifo), .wr_en, .rd_en,
                 .data_in(32'h99775533), .f_empty, .f_full, .data_out);

  always #5 PCLK = !PCLK;
  task automatic boot;
    PRESETn = 0; PSELx = 0; PENABLE = 0; peer_pull_sda = 0;
    repeat (2) @(negedge PCLK);
    PRESETn = 1;
  endtask
  task automatic transfer(input logic we, input logic [31:0] address, data);
    PSELx = 1; PENABLE = 0; PWRITE = we; PADDR = address; PWDATA = data;
    @(negedge PCLK);
    PENABLE = 1;
    #1;
    if (PREADY !== 1) $fatal(1, "Expected PREADY at %h", address);
    @(negedge PCLK);
    PSELx = 0; PENABLE = 0;
  endtask

  initial begin
    boot();
    if (SDA !== 0 || SCL !== 0) $fatal(1, "Undriven board pull-ups did not see idle-low drive");
    if (!$isunknown(dut.RX_DATA_IN)) $fatal(1, "Expected unresolved assembly data");
    $display("MM-18/29: even with pull-ups, post-reset lines are 0/0; RX_DATA_IN is %h", dut.RX_DATA_IN);

    transfer(0,32'h8,0);
    transfer(0,32'hc,0);
    if (PSLVERR !== 0 || dut.TIMEOUT_CONFIG !== 0 || dut.REGISTER_CONFIG !== 0)
      $fatal(1, "Unsupported access response");
    $display("MM-21: write-only register reads at 0x8 and 0xc completed with ready, no error and no register update");

    transfer(1,32'hc,100);
    transfer(1,32'h0,32'h12345678);
    transfer(1,32'h8,32'h42);
    @(negedge PCLK);
    if (dut.DUT_I2C_INTERNAL_RX_TX.state_tx !== 0 || dut.DUT_I2C_INTERNAL_RX_TX.state_rx !== 1)
      $fatal(1, "Expected swapped mode-10 transition");
    $display("MM-1/17: mode 10 with pending TX, timeout 100 and no external START gave TX=IDLE and RX=START");

    boot();
    transfer(1,32'h8,32'h41);
    if (SDA !== 1 || SCL !== 1) $fatal(1, "Expected driven high in mode 01");
    peer_pull_sda = 1;
    #1;
    if (SDA !== 1'bx) $fatal(1, "Expected contention on SDA");
    $display("MM-11: mode 01 controller drove SDA high while peer pulled low, resolving to X");
    @(negedge PCLK);
    peer_pull_sda = 0;
    transfer(1,32'h0,32'ha50000ff);
    repeat (2) @(negedge PCLK);
    if (dut.DUT_I2C_INTERNAL_RX_TX.state_tx !== 0 ||
        dut.DUT_I2C_INTERNAL_RX_TX.SDA_OUT !== 0 ||
        dut.DUT_I2C_INTERNAL_RX_TX.count_send_data == 0)
      $fatal(1, "Expected active TX datapath while blocked in IDLE");
    $display("MM-16: zero timeout held TX in IDLE but TX drove SDA_OUT=0 and incremented bit timing");

    boot();
    transfer(1,32'h8,32'h43);
    @(negedge PCLK);
    if (dut.DUT_I2C_INTERNAL_RX_TX.state_rx !== 0 || !PSLVERR ||
        dut.DUT_I2C_INTERNAL_RX_TX.count_receive_data == 0)
      $fatal(1, "Expected RX timer update in error mode");
    $display("MM-15: mode 11 asserted PSLVERR and left RX in IDLE while RX timing counter advanced");

    boot();
    transfer(1,32'hc,4096);
    while (dut.DUT_I2C_INTERNAL_RX_TX.count_timeout != 4095) @(negedge PCLK);
    @(negedge PCLK);
    if (dut.DUT_I2C_INTERNAL_RX_TX.count_timeout !== 0 || dut.TIMEOUT_CONFIG !== 4096)
      $fatal(1, "Expected 12-bit wrap below 14-bit threshold");
    $display("MM-14: with timeout register 4096, idle counter reached 4095 and wrapped to zero");

    reset_fifo = 0; wr_en = 1; rd_en = 1;
    @(negedge PCLK);
    if (isolated.wr_ptr !== 1 || isolated.rd_ptr !== 0 || isolated.counter !== 0 || !f_empty)
      $fatal(1, "Expected empty concurrent operation inconsistency");
    $display("MM-13: empty FIFO accepted the write pointer step but left occupancy 0");

    reset_fifo = 1; wr_en = 0; rd_en = 0;
    @(negedge PCLK);
    reset_fifo = 0; wr_en = 1;
    @(negedge PCLK);
    wr_en = 0;
    #1;
    if (isolated.w_counter === isolated.counter) $fatal(1, "Expected stale feedback value");
    $display("MM-12: after a write, idle next-count wire=%h while registered count=%h", isolated.w_counter, isolated.counter);
    @(negedge PCLK);
    wr_en = 1;
    repeat (14) @(negedge PCLK);
    if (!f_full) $fatal(1, "Expected full at 15; count=%d",isolated.counter);
    rd_en = 1;
    @(negedge PCLK);
    if (isolated.wr_ptr !== 15 || isolated.rd_ptr !== 1 || isolated.counter !== 15 || !f_full)
      $fatal(1, "Expected full concurrent operation inconsistency");
    $display("MM-13: full FIFO accepted the read pointer step but left occupancy 15");
    $finish;
  end
  initial begin
    #100000;
    $fatal(1, "Directed reproduction did not finish");
  end
endmodule
