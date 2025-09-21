//Register module for cards
module reg4 (
    input logic clock,
    input logic resetb,
    input logic enable,
    input logic [3:0] in,
    output logic [3:0] out
);
  //flip-flop description
  always_ff @(posedge clock) begin  //dont include "or negedge resetb" since synchronous reset
    if (!resetb) out <= 4'b0000;
    else if (enable) out <= in;
  end

endmodule
