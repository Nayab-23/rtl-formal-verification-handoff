// Constants and parameters of apb_to_i2c: DECLARATIONS ONLY (comments removed). No logic.
// Use them to translate state/mode names in the plans into values. The spec decides expected behaviour.
// ---- from fifo.v (declarations only) ----
parameter integer DWIDTH = 32, parameter integer AWIDTH = 4;
// ---- from module_i2c.v (declarations only) ----
parameter integer DWIDTH = 32, parameter integer AWIDTH = 14;
localparam [5:0] IDLE = 6'd0, START = 6'd1, CONTROLIN_1 = 6'd2, CONTROLIN_2 = 6'd3, CONTROLIN_3 = 6'd4, CONTROLIN_4 = 6'd5, CONTROLIN_5 = 6'd6, CONTROLIN_6 = 6'd7, CONTROLIN_7 = 6'd8, CONTROLIN_8 = 6'd9, RESPONSE_CIN =6'd10, ADDRESS_1 = 6'd11, ADDRESS_2 = 6'd12, ADDRESS_3 = 6'd13, ADDRESS_4 = 6'd14, ADDRESS_5 = 6'd15, ADDRESS_6 = 6'd16, ADDRESS_7 = 6'd17, ADDRESS_8 = 6'd18, RESPONSE_ADDRESS =6'd19, DATA0_1 = 6'd20, DATA0_2 = 6'd21, DATA0_3 = 6'd22, DATA0_4 = 6'd23, DATA0_5 = 6'd24, DATA0_6 = 6'd25, DATA0_7 = 6'd26, DATA0_8 = 6'd27, RESPONSE_DATA0_1 = 6'd28, DATA1_1 = 6'd29, DATA1_2 = 6'd30, DATA1_3 = 6'd31, DATA1_4 = 6'd32, DATA1_5 = 6'd33, DATA1_6 = 6'd34, DATA1_7 = 6'd35, DATA1_8 = 6'd36, RESPONSE_DATA1_1 = 6'd37, DELAY_BYTES = 6'd38, NACK = 6'd39, STOP = 6'd40;
