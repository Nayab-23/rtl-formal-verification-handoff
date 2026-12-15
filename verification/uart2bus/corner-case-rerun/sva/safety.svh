  // Plan V-BUS-1. Corner cases none.
  // Referenced plan signals: int_req, read_req, write_req.
  // Intent: While reset is deasserted, int_req is asserted if and only if at least one of the pending internal request flags (read_req or write_req) is asserted.
  a_V_BUS_1_1: assert property (@(posedge clock) disable iff (reset)
    int_req == (read_req || write_req));
