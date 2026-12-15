// Constants and parameters of uart2bus: DECLARATIONS ONLY (comments removed). No logic.
// Use them to translate state/mode names in the plans into values. The spec decides expected behaviour.
// ---- from uart2bus_top.v (declarations only) ----
`define D_BAUD_FREQ 12'h90
`define D_BAUD_LIMIT 16'h0ba5
// ---- from uart_parser.v (declarations only) ----
`define CHAR_CR 8'h0d
`define CHAR_LF 8'h0a
`define CHAR_SPACE 8'h20
`define CHAR_TAB 8'h09
`define CHAR_COMMA 8'h2C
`define CHAR_R_UP 8'h52
`define CHAR_r_LO 8'h72
`define CHAR_W_UP 8'h57
`define CHAR_w_LO 8'h77
`define CHAR_0 8'h30
`define CHAR_1 8'h31
`define CHAR_2 8'h32
`define CHAR_3 8'h33
`define CHAR_4 8'h34
`define CHAR_5 8'h35
`define CHAR_6 8'h36
`define CHAR_7 8'h37
`define CHAR_8 8'h38
`define CHAR_9 8'h39
`define CHAR_A_UP 8'h41
`define CHAR_B_UP 8'h42
`define CHAR_C_UP 8'h43
`define CHAR_D_UP 8'h44
`define CHAR_E_UP 8'h45
`define CHAR_F_UP 8'h46
`define CHAR_a_LO 8'h61
`define CHAR_b_LO 8'h62
`define CHAR_c_LO 8'h63
`define CHAR_d_LO 8'h64
`define CHAR_e_LO 8'h65
`define CHAR_f_LO 8'h66
`define MAIN_IDLE 4'b0000
`define MAIN_WHITE1 4'b0001
`define MAIN_DATA 4'b0010
`define MAIN_WHITE2 4'b0011
`define MAIN_ADDR 4'b0100
`define MAIN_EOL 4'b0101
`define MAIN_BIN_CMD 4'b1000
`define MAIN_BIN_ADRH 4'b1001
`define MAIN_BIN_ADRL 4'b1010
`define MAIN_BIN_LEN 4'b1011
`define MAIN_BIN_DATA 4'b1100
`define TX_IDLE 3'b000
`define TX_HI_NIB 3'b001
`define TX_LO_NIB 3'b100
`define TX_CHAR_CR 3'b101
`define TX_CHAR_LF 3'b110
`define BIN_CMD_NOP 2'b00
`define BIN_CMD_READ 2'b01
`define BIN_CMD_WRITE 2'b10
parameter AW = 8;
