module tb_card7seg ();
  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 10,000 ticks (equivalent to "initial #10000 $finish();").

  //Testbnech for seven segment display
  `define ACE 4'b0001
  `define KING 4'b1101
  `define QUEEN 4'b1100
  `define JACK 4'b1011

  logic clk;
  initial begin : CLK
    clk = 0;
    forever #5 clk = ~clk;
  end

  logic card7segERR = 0;
  logic [3:0] SW;
  logic [6:0] HEX0;
  card7seg CARD7SEG (
      .SW  (SW),
      .HEX0(HEX0)
  );

  task automatic check_7_seg(input logic [3:0] data, input logic [6:0] expected);
    SW = data;
    @(posedge clk)
      assert (tb_card7seg.CARD7SEG.HEX0 == expected) begin
        $display("PASS");
      end else begin
        $error("Expected: %b, Actual %b", expected, CARD7SEG.HEX0);
        card7segERR = 1;
      end
  endtask

  initial begin
    SW = 4'd0;
    @(posedge clk)

    //CYCLE THROUGH DIGITS
    $display(
        "ACE"
    );
    check_7_seg(`ACE, 7'b0001000);
    $display("TWO");
    check_7_seg(4'd2, 7'b0100100);

    $display("THREE");
    check_7_seg(4'd3, 7'b0110000);

    $display("FOUR");
    check_7_seg(4'd4, 7'b0011001);

    $display("FIVE");
    check_7_seg(4'd5, 7'b0010010);

    $display("SIX");
    check_7_seg(4'd6, 7'b0000010);

    $display("SEVEN");
    check_7_seg(4'd7, 7'b1111000);

    $display("EIGHT");
    check_7_seg(4'd8, 7'b0000000);

    $display("NINE");
    check_7_seg(4'd9, 7'b0010000);

    $display("TEN");
    check_7_seg(4'd10, 7'b1000000);

    $display("JACK");
    check_7_seg(`JACK, 7'b1100001);

    $display("QUEEN");
    check_7_seg(`QUEEN, 7'b0011000);

    $display("KING");
    check_7_seg(`KING, 7'b0001001);

    $display("OTHER");
    check_7_seg(4'd0, 7'b1111111);

    if (card7segERR) $display("FAIL");
    else $display("ALL PASS");
  end
endmodule
