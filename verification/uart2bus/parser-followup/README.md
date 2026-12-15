# UART parser-followup

This follow-up uses the [same parser bind](../parser-baseline/props/uart_parser_bind.sv), a revised checker and causal/rate-matched environments. The rate safety and write-witness reports already live in [shared evidence](../../../evidence/).

All formal profiles target `uart_parser` at `AW=16`. See the [evidence index](../../README.md) for reused artifacts and [existing rate-matched waveforms](../../../evidence/waveforms/).
