`timescale 1ns/1ps
module i2c_repro;
  reg PCLK = 0, PRESETn = 0;
  reg [31:0] PADDR = 0, PWDATA = 0;
  reg PWRITE = 0, PSELx = 0, PENABLE = 0;
  wire PREADY, PSLVERR, INT_RX, INT_TX, SDA_ENABLE, SCL_ENABLE;
  wire [31:0] PRDATA;
  tri SDA, SCL;

  i2c dut (.*);
  always #5 PCLK = !PCLK;

  task automatic reset_dut;
    @(negedge PCLK);
    PRESETn = 0;
    repeat (2) @(negedge PCLK);
    PRESETn = 1;
  endtask

  task automatic access_apb(input bit write_access, input [31:0] addr,
                            input [31:0] data);
    @(negedge PCLK);
    PSELx = 1;
    PENABLE = 0;
    PWRITE = write_access;
    PADDR = addr;
    PWDATA = data;
    @(negedge PCLK);
    PENABLE = 1;
    #1;
    if (PREADY !== 1'b1) $fatal(1, "Unexpected PREADY at address %h", addr);
    @(negedge PCLK);
    PENABLE = 0;
    PSELx = 0;
  endtask

  initial begin
    reset_dut();
    access_apb(0, 32'hc, 0);
    $display("Read of write-only timeout register at 0xC asserted PREADY");

    access_apb(1, 32'hc, 32'd100);
    access_apb(1, 32'h0, 32'h12345678);
    access_apb(1, 32'h8, 32'h41);
    repeat (2) @(negedge PCLK);
    if (dut.REGISTER_CONFIG[1:0] !== 2'b01 ||
        dut.DUT_I2C_INTERNAL_RX_TX.state_tx !== 6'd1)
      $fatal(1, "Expected TX START in RX mode, got state %d", dut.DUT_I2C_INTERNAL_RX_TX.state_tx);
    $display("RX mode 01 entered TX START with a queued TX word");

    reset_dut();
    access_apb(1, 32'h8, 32'h42);
    @(negedge PCLK);
    if (dut.REGISTER_CONFIG[1:0] !== 2'b10 ||
        dut.DUT_I2C_INTERNAL_RX_TX.state_rx !== 6'd1)
      $fatal(1, "Expected RX START in TX mode, got state %d", dut.DUT_I2C_INTERNAL_RX_TX.state_rx);
    $display("TX mode 10 entered RX START after reset");
    $finish;
  end
endmodule
