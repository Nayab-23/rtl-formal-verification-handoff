# uart2bus SVA

Top module: uart_parser. Traceability covers all 381 plans. 226 SKIPPED, 48 UNDERSPECIFIED, 107 WRITTEN.

Elaborate the DUT with AW=16. The checker uses the rising edge provisionally (Q1). Scenario assumptions default off when they depend on a proof profile. Enable compatible profiles for the checks that cite them. Reset/open questions and weaker observations are explained in the property comments and traceability.

## Environment

- ENV-1 Encoded in the checker.
- ENV-2 Encoded in the checker.
- ENV-3 Set clock as the formal clock. Posedge is a Q1 candidate.
- ENV-4 Encoded in the checker.
- ENV-5 Encoded in the checker.
- ENV-6 Encoded in the checker.
- ENV-7 Encoded in the checker.
- ENV-8 Elaborate uart_parser with AW=16. The checker validates DUT_AW.
- ENV-9 Encoded in the checker.
- ENV-10 Encoded in the checker.
- ENV-11 Encoded in the checker.
- ENV-12 Encoded in the checker.

## Check limitations

- V-RST-1 Q1. Edge-sampled SVA alone cannot prove that every listed signal stays stable between active edges.
- V-RST-3 Q2. Reset values for data registers and all internal flags are unspecified.
- V-ERR-4 Q7. Expected behavior during overlapped bytes is unspecified. The nonoverlap profile is incompatible with this stimulus.
- V-INT-3 Q16, Q17. General internal tracking has no independent timing or value contract.
- V-INT-4 Q16, Q17, Q18. The full state transition schedule is unspecified.
- COV-20 No full boundary-data sequence across both command modes was encoded.

## Unresolved names

None in the plan signal lists.

## Proof setup and validation

- Use `SERIAL_COMMANDS` for checks that cite ENV-10. Leave it off for tests that intentionally overlap incoming bytes with bus or TX activity. Enable `VALID_TEXT` and `DEFINED_BINARY` only for scenarios that cite ENV-11 and ENV-12.
- Use `FAIR_GRANT` and `FAIR_TX` for relevant liveness checks. Use `IMMEDIATE_GRANT` for tied-high grant checks. `GRANT_STROBE_SAME_CYCLE` selects the Q3 candidate timing. Its default checks a registered strobe.
- The reference command model treats NOP as completing its receive frame at the options byte. Three unnumbered plans explicitly posit three additional bytes and have separate Q12 candidate properties. Text field widths and short/overflow policy remain subject to Q9.
- Slang elaborated the checker and bind with the supplied `uart_parser` implementation at AW=16. The nine warnings come from antecedents of disabled optional profiles.
- The RTL confirms positive-edge state sampling and registered grant strobes. Read-return checks now observe `read_done` one sampled edge after `int_read`, then check the captured byte at the following sampled edge against the data presented on the documented sampling edge.
- Local Yosys SAT found no counterexample through 18 time steps for request OR, request hold, and read-return sampling conditions from V-BUS-1, V-BUS-2, and V-BUS-9. The local check of V-BUS-9 exercised the sampling conditions.
- A local bounded V-ERR-1 case supplied the spaced bytes `R 1G` with grant held high. After the invalid `G`, the parser entered EOL recovery and asserted `int_req`, then pulsed `int_read` on the next cycle.
- See the [formal results](../../../evidence/uart_formal_results.csv) for the actual RTL. The default run checked all generated assertions and covers. Focused runs select checks with the declared environment or reset profile. The CSV retains both the profile result and the default result. Vacuous assertions and uncoverable covers are reported explicitly.

- Focused cover runs constrained legal held-address writes with immediate grant to obtain witnesses for 255 and 256 transfers. The 255-byte witness reached depth 1,041 and the 256-byte witness reached depth 1,045. These are cover traces.

## VC Formal disposition

VC Formal reported 15 proven, 59 falsified, and 0 vacuous assertions. It found 33 cover witnesses and proved 0 covers unreachable under their selected profiles. There are no unresolved tool results for generated assertions or covers.

V-BUS-9 read sampling is proven. V-ERR-1 is falsified. V-E2E-3 and V-E2E-4 are falsified under the serialized binary profile with eventual grant and TX completion. The focused long-write cover witnesses superseded the duplicate search for those two covers in the default run.
