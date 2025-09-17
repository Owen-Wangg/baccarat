module tb_scorehand ();
  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 10,000 ticks (equivalent to "initial #10000 $finish();").
  `define ACE 4'b0001
  `define KING 4'b1101
  `define QUEEN 4'b1100
  `define JACK 4'b1011

  //clk
  logic clk, resetb;
  initial begin : CLK
    clk = 0;
    forever #5 clk = ~clk;
  end

  // scorehand
  logic scorehandERR = 0;
  logic [3:0] card1, card2, card3, total;
  scorehand SCOREHAND (
      .card1(card1),
      .card2(card2),
      .card3(card3),
      .total(total)
  );
  task automatic check_scorehand(input logic [3:0] c1, input logic [3:0] c2, input logic [3:0] c3,
                                 input logic [3:0] expected);
    card1 = c1;
    card2 = c2;
    card3 = c3;
    @(posedge clk)
      assert (SCOREHAND.total == expected)
      else begin
        $error("FAIL: cards=%d,%d,%d, Expected %d, Actual %d", c1, c2, c3, expected, total);
        scorehandERR = 1;
      end
  endtask


  initial begin : SCOREHANDTESTS
    $display("SCOREHAND TESTS");

    check_scorehand(4'd1, 4'd2, 4'd3, 4'd6);  // 6
    check_scorehand(4'd3, 4'd4, 4'd0, 4'd7);  // 3+4=7
    check_scorehand(4'd6, 4'd7, 4'd0, 4'd3);  // 6+7=13 -> 3
    check_scorehand(4'd4, 4'd3, 4'd5, 4'd2);  // 12 -> 2
    check_scorehand(`ACE, `JACK, `QUEEN, 4'd1);  // face cards

    if (scorehandERR) $display("FAIL");
    else $display("PASS");
    $stop;
  end
endmodule
