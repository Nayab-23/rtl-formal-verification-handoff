# Assertion suites and proof evidence

The issue register lives in the [handoff README](../README.md). These suites capture distinct checker versions and proof profiles. The archived counts and property IDs are scoped to their own Vplan and profile. They should not be added together as a defect count.

| Design | Suite | Scope |
| --- | --- | --- |
| APB-to-I2C | [Earlier generated plan](apb_to_i2c/legacy-plan/) | Original checker, plan traceability, and existing formal results |
| APB-to-I2C | [Corner-case rerun](apb_to_i2c/corner-case-rerun/) | Revised 78-check plan, 30 mapped corner cases, baseline and scoped runs |
| APB-to-I2C | [Spec-and-RTL suite](apb_to_i2c/spec-rtl/) | 105 canonical checks, 49 cover IDs, 33 corner cases, 921 source rows and 31 mismatch hypotheses |
| UART-to-bus | [Parser baseline](uart2bus/parser-baseline/) | Original completion, field, safety and reset runs at `AW=16` |
| UART-to-bus | [Parser follow-up](uart2bus/parser-followup/) | Revised TX causality, rate-matched runs and targeted grant witnesses |
| UART-to-bus | [Earlier generated plan](uart2bus/legacy-plan/) | Original generated checker, traceability, selected profile results |
| UART-to-bus | [Corner-case rerun](uart2bus/corner-case-rerun/) | Revised 74-check plan, 31 mapped corner cases, baseline, serialized and immediate-grant profiles |

[Reused artifact index](reused_artifacts.json) records byte-identical files referenced at their existing paths. The two copies of the original UART baseline were merged. The equivalent APB spec-and-RTL input packages were merged around the completed suite. Current normalized result CSVs retain sampled counterexample excerpts and link representative waveforms for distinct behaviors. Blank waveform links indicate that the underlying trace was kept in the original proof workspace. Tool databases and machine-specific runtime details are outside this handoff.

For each split SVA suite, compile its checker and bind with that suite's `sva/` include path and the upstream RTL listed in the handoff. For the UART parser archives, use the shared [parser bind](uart2bus/parser-baseline/props/uart_parser_bind.sv) with the checker for the selected version.
