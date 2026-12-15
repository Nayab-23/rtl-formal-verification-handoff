# apb_to_i2c SVA

Top module: i2c. Traceability covers all 447 plans. 187 SKIPPED, 76 UNDERSPECIFIED, 184 WRITTEN.

Use the default DUT parameters. FIFO memory ports use the 16-by-32 layout described in §5.3; verify the declaration at DUT elaboration. Scenario assumptions default off when they depend on a proof profile. Enable compatible profiles for the checks that cite them. Reset/open questions and weaker observations are explained in the property comments and traceability.

## Environment

- ENV-1 Declare PCLK as the proof clock.
- ENV-2 Encoded in the checker.
- ENV-3 Default single-reset profile. Set ONE_RESET=0 for a reset reassertion cover.
- ENV-4 Encoded in the checker.
- ENV-5 Encoded in the checker.
- ENV-6 Encoded in the checker.
- ENV-7 Needs a resolved pull-up model with separately observable DUT and peer drive intent.
- ENV-8 Encodes sampled ACK line stability. Independent peer release is unobservable.
- ENV-9 Needs a valid RX peer frame model and agreed external SCL timing.
- ENV-10 Needs peer-side ACK and SCL-release events independent of DUT progress.
- ENV-11 Optional APB drain fairness.
- ENV-12 Candidate covers mode programming and hold. Timeout validity is unresolved.
- ENV-13 Optional TX configuration profile.
- ENV-14 Optional RX configuration profile.
- ENV-15 Encoded in the checker.
- ENV-16 Encoded in the checker.
- ENV-17 Encoded in the checker.
- ENV-18 Needs independent detection of completed TX transfers on the serial bus.
- ENV-19 Encoded in the checker.
- ENV-20 Encoded in the checker.
- ENV-21 Q12 and Q22 leave the admissible timeout range open.

## Check limitations

- V-CFG-7 Q11. Comparable serial phase timing across divisor values is undefined.
- V-TX-1 Q11, Q12, Q13. Start eligibility, bit-phase step, and ACK sampling conditions are unresolved.
- V-TX-3 Q11. Exact timing-counter phase threshold and gating are unresolved.
- V-TX-4 Q12, Q22. The counter comparison operation and timeout range are unresolved.
- V-TX-9 Q13. NACK retry resume point and progression rules are unresolved.
- V-TX-10 Q11, Q13. Final ACK sample and pop timing are unresolved.
- V-TX-12 Q3, Q11. FIFO word bit order and sample timing are unresolved.
- V-TX-13 Q3, Q11. Per-byte mapping and bit order are unresolved.
- V-RX-1 Q3, Q15, Q20. Needs peer framing, sampling, and field ordering.
- V-RX-2 Q3, Q11, Q20. Exact sampled edge and destination bit mapping are unresolved.
- V-RX-3 Q13. RX ACK sampling and branch criteria are unresolved.
- V-E2E-1 Q3, Q12, Q13, Q19. Needs a serial peer and an independent TX serialization scoreboard.
- V-E2E-3 Q1, Q3, Q15, Q20. Needs a resolved RX peer and word assembly map.
- COV-8 Q11. Needs comparable phase measures at different divisor values.
- COV-15 Q3, Q15, Q20. Needs complete receive framing and sample mapping.

## Unresolved names

None in the plan signal lists.

## Proof setup and validation

- Use `TX_RUN` or `RX_RUN` for the corresponding configured serial scenario. Enable `OPERATING_TIMING` separately for ENV-15. `ACK_ONLY` suits TX progress checks and excludes NACK stimuli. Leave it off for retry checks.
- Use `LEGAL_APB`, `NO_EMPTY_READ`, `FIFO_ISOLATED`, `FAIR_RX_DRAIN`, and `FAIR_TX_MODE` only for checks that cite their environment rules. Leave `ONE_RESET` enabled for single-reset runs and disable it for the reset-reassertion cover.
- Traceability identifies shared-check variants and candidate checks. Several timing checks depend on Q11–Q14, and full serial progress still requires an independent peer model and defined timing.
- Slang elaborated `i2c` with the supplied implementation RTL and bind at default parameters. The checker uses the RTL time scale of 1 ns / 1 ps. The ten remaining warnings come from antecedents of disabled optional profiles.
- Local Yosys SAT checks of the APB submodule passed the nominal decode conditions from V-APB-1, V-APB-2, V-APB-4, and V-APB-6. The decode fragment of the open V-APB-9 check produced a counterexample with `PADDR=0x0000000c`, `PWRITE=0`, and `PREADY=1` during Access. This is an unsupported read of the write-only timeout address. V-APB-9 remains subject to Q6.
- See the [formal results](../../../evidence/i2c_formal_results.csv) for the actual RTL. The default run checked all generated assertions and covers. Focused runs select checks with the declared environment or reset profile. The CSV retains both the profile result and the default result. Vacuous assertions and uncoverable covers are reported explicitly.

## VC Formal disposition

VC Formal reported 100 proven, 9 falsified, and 18 vacuous assertions. It found 26 cover witnesses and proved 31 covers unreachable under their selected profiles. There are no unresolved tool results for generated assertions or covers.

The open V-APB-9 policy is falsified in the default profile. The RX and line results apply to the RTL connections and the encoded sampled assumptions. The independent I2C peer behaviors listed in the environment section remain unresolved.
