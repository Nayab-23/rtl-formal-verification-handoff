# Invoked in the mode-specific results directory by run_formal.sh.
set opts ""
if {$::env(FPV_MODE) in {completion rate_completion fields}} {set opts "+define+COMPLETION"}
if {$::env(FPV_MODE) in {rate_completion rate_safety}} {append opts " +define+UART_RATE"}
if {$::env(FPV_MODE) eq "reset"} {set opts "+define+RESET_TEST"}
set_fml_appmode FPV
set_fml_var fml_witness_on true
set props $::env(CHECKER_DIR)/props
read_file -top uart_parser -format sverilog -sva -vcs "$opts -pvalue+uart_parser.AW=16 $::env(UART2BUS_RTL)/uart_parser.v $props/uart_parser_props.sv $props/uart_parser_bind.sv"
create_clock clock -period 100
if {$::env(FPV_MODE) eq "reset"} {
  sim_force reset -apply 1
} else {
  create_reset reset -sense high
}
sim_run -stable
sim_save_reset
set_fml_var fml_max_time 3m
if {$::env(FPV_MODE) eq "rate_safety"} {
  # The original cover templates include concrete 2-clock RX gaps and short TX
  # busy intervals. The rate comparison runs assertions, plus its own witnesses.
  set selected {}
  set labels [open "$::env(CHECKER_DIR)/property_map.csv" r]
  gets $labels
  while {[gets $labels line] >= 0} {
    set columns [split $line ,]
    if {[lindex $columns 2] eq "safety" && [lindex $columns 3] eq "assert"} {
      lappend selected uart_parser.u_props.[lindex $columns 1]
    }
  }
  close $labels
  foreach label {MissingTextSeparator RateSilentNopSendsAck RateMissingSeparatorRead RateMalformedAddressRead RateOverwrittenWrite RateAckBeforeWriteGrant RateNopDuringTextTx} {
    lappend selected uart_parser.u_props.$label
  }
  check_fv -property [lsort -unique $selected] -block
} elseif {$::env(FPV_MODE) eq "fields"} {
  # An unbounded proof here holds under the completion environment as well.
  foreach name {ENV_3_accept ENV_3_finish ENV_4} {
    fvdisable uart_parser.u_props.$name
  }
  check_fv -property {
    uart_parser.u_props.P_B1_6 uart_parser.u_props.P_B2_17
    uart_parser.u_props.P_B2_19 uart_parser.u_props.P_B2_23 uart_parser.u_props.P_B2_33
  } -block
} else {
  check_fv -block
}
report_fv -list > fv_report.txt
set report [open fv_report.txt r]
set resolved [dict create]
while {[gets $report line] >= 0} {
  if {[regexp {^\s*\[\s*\d+\]\s+(covered|falsified)\M.* -\s+uart_parser\.u_props\.(\w+)\s*$} $line -> disposition name]} {
    dict set resolved $name $disposition
  }
}
close $report
file mkdir traces
set wanted {MissingTextSeparator P_B1_155 P_B2_84 P_B1_11 P_B1_39 P_B1_38 P_B1_33 P_B1_186
  MalformedAddressRead SilentNopSendsAck AckBeforeWriteGrant UnstrobedAddressChange OverwrittenWrite
  RateSilentNopSendsAck RateMissingSeparatorRead RateMalformedAddressRead RateOverwrittenWrite RateAckBeforeWriteGrant RateNopDuringTextTx}
foreach label $wanted {
  if {[dict exists $resolved $label]} {
    fvtrace -property uart_parser.u_props.$label -file traces/$label.fsdb
  }
}
exit
