module card7seg (
    input  logic [3:0] SW,
    output logic [6:0] HEX0
);
  //Seven segment hex display module;
  `define ACE 4'b0001
  `define KING 4'b1101
  `define QUEEN 4'b1100
  `define JACK 4'b1011

  //Hex output logic
  always_comb begin
    case (SW)
      `ACE: HEX0 = 7'b0001000;  //Ace
      4'd2: HEX0 = 7'b0100100;  //2
      4'd3: HEX0 = 7'b0110000;  //3
      4'd4: HEX0 = 7'b0011001;  //4
      4'd5: HEX0 = 7'b0010010;  //5
      4'd6: HEX0 = 7'b0000010;  //6
      4'd7: HEX0 = 7'b1111000;  //7
      4'd8: HEX0 = 7'b0000000;  //8
      4'd9: HEX0 = 7'b0010000;  //9
      4'd10: HEX0 = 7'b1000000;  //0
      `JACK: HEX0 = 7'b1100001;  //Jack
      `QUEEN: HEX0 = 7'b0011000;  //Queen
      `KING: HEX0 = 7'b0001001;  //King
      default: HEX0 = 7'b1111111;
    endcase
  end

endmodule
