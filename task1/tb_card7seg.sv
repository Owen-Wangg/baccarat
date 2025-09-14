module tb_card7seg();
// Your testbench goes here. Make sure your tests exercise the entire design
// in the .sv file.  Note that in our tests the simulator will exit after
// 10,000 ticks (equivalent to "initial #10000 $finish();").

`define ACE 4'b0001
`define KING 4'b1101
`define QUEEN 4'b1100
`define JACK 4'b1011

logic [3:0] SW;
logic [6:0] HEX0;

card7seg DUT (
  .SW(SW),
  .HEX0(HEX0)
);

initial begin
  SW = 4'd0;
  HEX0 = 7'b1111111;
  #10

  //CYCLE THROUGH DIGITS
  $display("ACE");
  SW = `ACE;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0001000);
      end
  #10;

  $display("TWO");
  SW = 4'd2;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0100100) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0100100);
      end
  #10;

  $display("THREE");
  SW = 4'd3;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0110000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0110000);
      end
  #10;

  $display("FOUR");
  SW = 4'd4;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0011001) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0011001);
      end
  #10;

  $display("FIVE");
  SW = 4'd5;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0010010) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0010010);
      end
  #10;

  $display("SIX");
  SW = 4'd6;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0000010) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0000010);
      end
  #10;

  $display("SEVEN");
  SW = 4'd7;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b1111000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b1111000);
      end
  #10;

  $display("EIGHT");
  SW = 4'd8;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0000000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0000000);
      end
  #10;

  $display("NINE");
  SW = 4'd9;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0010000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0010000);
      end
  #10;

  $display("TEN");
  SW = 4'd10;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b1000000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b1000000);
      end
  #10;

  $display("JACK");
  SW = `JACK;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b1100001) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b1100001);
      end
  #10;

  $display("QUEEN");
  SW = `QUEEN;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0011000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0011000);
      end
  #10;

  $display("KING");
  SW = `KING;
  #10
  assert (tb_card7seg.DUT.HEX0 == 7'b0001001) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 7'b0001001);
      end
  #10;
end
endmodule

