# Run from the staged package root using vcf -f sva/run_vcf.tcl -batch.
set_fml_appmode FPV
set_fml_var fml_witness_on true
set opts "+incdir+sva"
if {[info exists ::env(APB_PROFILE)] && $::env(APB_PROFILE) in {apb_agent refined}} {
    append opts " +define+SPEC_APB_AGENT"
}
read_file -top i2c -format sverilog -sva {rtl/apb.v rtl/fifo.v rtl/module_i2c.v rtl/i2c.v sva/apb_to_i2c_sva.sv sva/bind.sv} -vcs $opts
create_clock PCLK -period 100
# Initialize under reset and allow later reset pulses for the reset cases.
sim_force PRESETn -apply 0
sim_run -stable
sim_save_reset
set_fml_var fml_max_time 5m
if {[info exists ::env(APB_PROFILE)] && $::env(APB_PROFILE) eq "refined"} {
    set f [open selection.lst r]
    set selection [split [string trim [read $f]]]
    close $f
    set_fml_var fml_max_time 3m
    check_fv -property $selection -block
} else {
    check_fv -block
}
report_fv -list > fv_report.txt
set report [open fv_report.txt r]
while {[gets $report line] >= 0} {
    if {[regexp {^\s*\[\s*\d+\]\s+falsified\M.* -\s+(\S+)\s*$} $line -> property]} {
        set short [lindex [split $property .] end]
        if {[catch {fvtrace -property $property -file $short.fsdb} error]} {
            puts stderr "Trace export for $property failed: $error"
        }
    }
}
close $report
quit
