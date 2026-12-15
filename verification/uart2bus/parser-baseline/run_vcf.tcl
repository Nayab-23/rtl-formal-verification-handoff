# Invoked in the mode-specific results directory by run_formal.sh.
set opts ""
if {$::env(FPV_MODE) in {completion fields}} {set opts "+define+COMPLETION"}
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
set_fml_var fml_max_time 10m
if {$::env(FPV_MODE) eq "fields"} {
  # These finite parser checks also hold if grant and TX progress are entirely free.
  foreach name {ENV_3_accept ENV_3_finish ENV_4} {
    fvdisable uart_parser.u_props.$name
  }
  set selected {}
  foreach label {B3_30 B3_32 B3_34 B3_3 B3_8 B2_17 B2_18 B2_32 B2_19 B2_33 B1_158 B1_51 B3_27 B3_42 B1_98 B1_121 B1_6 B2_23} {
    lappend selected uart_parser.u_props.P_$label
  }
  check_fv -property $selected -block
} else {
  check_fv -block
}
report_fv -list > fv_report.txt
if {$::env(FPV_MODE) eq "safety"} {
  file mkdir traces
  foreach label {MalformedAddressRead SilentNopSendsAck AckBeforeWriteGrant UnstrobedAddressChange OverwrittenWrite} {
    fvtrace -property uart_parser.u_props.$label -file traces/$label.fsdb
  }
}
exit
