//Scorehand score computing module
module scorehand (
    input  logic [3:0] card1,
    input  logic [3:0] card2,
    input  logic [3:0] card3,
    output logic [3:0] total
);

  // The code describing scorehand will go here.  Remember this is a combinational
  // block. The function is described in the handout. Be sure to review Verilog
  // notes on bitwidth mismatches and signed/unsigned numbers.

  //five bits to cover max score of 27
  logic [4:0] sum;

  //Logic for counting score
  always_comb begin
    sum = 5'b00000;

    //adding first card
    if (card1 <= 4'b1001 && card1 > 4'b0000) begin
      sum = sum + card1;
    end

    //adding second card
    if (card2 <= 4'b1001 && card2 > 4'b0000) begin
      sum = sum + card2;
    end

    //adding third card
    if (card3 <= 4'b1001 && card3 > 4'b0000) begin
      sum = sum + card3;
    end

    total = sum % 10;

  end
endmodule
