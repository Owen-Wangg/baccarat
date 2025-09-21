//Seven segment hex display module;
module card7seg (
    input  logic [3:0] card,
    output logic [6:0] seg7
);

  `define ACE 4'b0001

  `define KING 4'b1101

  `define QUEEN 4'b1100

  `define JACK 4'b1011




  //Hex output logic
  always_comb begin
    case (card)
      `ACE: seg7 = 7'b0001000;  //Ace
      4'd2: seg7 = 7'b0100100;  //2
      4'd3: seg7 = 7'b0110000;  //3
      4'd4: seg7 = 7'b0011001;  //4
      4'd5: seg7 = 7'b0010010;  //5
      4'd6: seg7 = 7'b0000010;  //6
      4'd7: seg7 = 7'b1111000;  //7
      4'd8: seg7 = 7'b0000000;  //8
      4'd9: seg7 = 7'b0010000;  //9
      4'd10: seg7 = 7'b1000000;  //0
      `JACK: seg7 = 7'b1100001;  //Jack
      `QUEEN: seg7 = 7'b0011000;  //Queen
      `KING: seg7 = 7'b0001001;  //King
      default: seg7 = 7'b1111111;
    endcase
  end

endmodule
