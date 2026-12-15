# APB-to-I2C spec-and-RTL suite

This suite maps 921 source rows to directly encoded or shared properties. Variant equivalence remains open for shared rows. It covers 105 canonical checks, 49 cover IDs and 33 corner cases. The peer driver model and some I2C/APB policy choices remain open.

- [Canonical property map](canonical_index.csv), [full plan traceability](traceability.csv), [assumptions](assumptions.md) and [RTL-bound SVA](sva/).
- [Normalized results](formal_results.csv), [native reports](reports/), [superseded property forms](superseded_results.csv) and [mismatch crosswalk](MISMATCH_CROSSWALK.md).
- The reported current suite combines the APB-agent run with the focused refined rerun. The earlier mismatch-first run confirms a depth-4099 timeout wrap that was inconclusive in the broader jobs. See [coverage and limits](../../../COVERAGE.md).
- PCLK is the rising-edge clock. PRESETn is active low and reset is applied before the proof. The APB-agent and refined profiles enable legal APB phase and control stability rules. Unsupported access directions remain reachable. No independent resolved I2C peer is modeled.
- To replay VC Formal, stage the benchmark Verilog as `rtl/{apb,fifo,module_i2c,i2c}.v` next to `sva/` and run `vcf -f run_vcf.tcl -batch` from this directory. `APB_PROFILE=apb_agent` enables the APB rules. The `refined` profile additionally restricts the run to `selection.lst`.
