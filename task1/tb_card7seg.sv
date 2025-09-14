module tb_card7seg();
// Your testbench goes here. Make sure your tests exercise the entire design
// in the .sv file.  Note that in our tests the simulator will exit after
// 10,000 ticks (equivalent to "initial #10000 $finish();").

`define ACE 4'b0001
`define `KING 4'b1101
`define `QUEEN 4'b1100
`define `JACK 4'b1011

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
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, `ACE);
      end
  #10;

  $display("TWO");
  SW = 4'd2;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, TWO);
      end
  #10;

  $display("4'd3");
  SW = 4'd3;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd3);
      end
  #10;

  $display("4'd4");
  SW = 4'd4;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd4);
      end
  #10;

  $display("4'd5");
  SW = 4'd5;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd5);
      end
  #10;

  $display("4'd6");
  SW = 4'd6;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd6);
      end
  #10;

  $display("4'd7");
  SW = 4'd7;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd7);
      end
  #10;

  $display("4'd8");
  SW = 4'd8;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd8);
      end
  #10;

  $display("4'd9");
  SW = 4'd9;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd9);
      end
  #10;

  $display("4'd10");
  SW = 4'd10;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, 4'd10);
      end
  #10;

  $display("JACK");
  SW = `JACK;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, `JACK);
      end
  #10;

  $display("QUEEN");
  SW = `QUEEN;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, `QUEEN);
      end
  #10;

  $display("KING");
  SW = `KING;
  assert (tb_card7seg.DUT.HEX0 == 7'b0001000) $display("PASS");
      else begin
          $display("FAIL. Actual %d. Expected: %d", tb_card7seg.DUT.HEX0, `KING);
      end
  #10;
end
endmodule

