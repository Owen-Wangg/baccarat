module tb_task4 ();
  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 100,000 ticks (equivalent to "initial @(posedge clk)0000 $finish();").

  `define ACE 4'b0001
  `define KING 4'b1101
  `define QUEEN 4'b1100
  `define JACK 4'b1011

  logic clk, resetb;
  initial begin : CLK
    clk = 0;
    forever #5 clk = ~clk;
  end


  //reg4
  logic reg4ERR = 0;
  logic enable = 0;
  logic [3:0] in, out;
  reg4 REG4 (
      .clk(clk),
      .resetb(resetb),
      .enable(enable),
      .in(in),
      .out(out)
  );

  task automatic check_reg4(input logic en, input logic [3:0] data, input logic [3:0] expected);
    enable = en;
    in = data;
    @(posedge clk);
    assert (out == expected)
    else begin
      $error("Expected %b, got %b", expected, REG4.out);
      reg4ERR = 1;
    end
  endtask

  // card7seg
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
      assert (CARD7SEG.HEX0 == expected)
      else begin
        $error("Expected: %b, Actual %b", expected, CARD7SEG.HEX0);
        card7segERR = 1;
      end
  endtask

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
                                 output logic [3:0] expected);
    card1 = c1;
    card2 = c2;
    card3 = c3;
    @(posedge clk)
      assert (SCOREHAND.total == expected)
      else begin
        $error("FAIL: cards=%d,%d,%d → got %d, expected %d", c1, c2, c3, total, expected);
        scorehandERR = 1;
      end
  endtask

  // statemachine tests

  initial begin : TEST_SUITE
    resetb = 0;
    @(posedge clk);
    resetb = 1;  // toggle reset
    @(posedge clk);

    begin : REG4TESTS
      $display("REG4 TESTS");

      in = 4'd0;
      @(posedge clk);
      resetb = 0;
      @(posedge clk);

      check_reg4(1, 4'b1010, 4'b1010);  // load val
      check_reg4(1, 4'b1111, 4'b1111);  // hold val
      check_reg4(1, 4'b0001, 4'b0001);  // load new val

      resetb = 0;
      @(posedge clk);
      assert (REG4.out == 4'b0000);
      else reg4ERR = 1;
      resetb = 1;

      if (reg4ERR) $display("FAIL");
      else $display("PASS");
    end

    begin : CARD7SEGTESTS
      $display("CARD7SEG TESTS");

      SW   = 4'd0;
      HEX0 = 7'b1111111;
      @(posedge clk)

      // check light cons for val of sw
      check_7_seg(
          `ACE, 7'b0001000);
      check_7_seg(4'd2, 7'b0100100);
      check_7_seg(4'd0, 7'b1111111);

      if (card7segERR) $display("FAIL");
      else $display("PASS");
    end

    begin : SCOREHANDTESTS
      $display("SCOREHAND TESTS");

      check_scorehand(4'd1, 4'd2, 4'd3, 4'd6);  // 6
      check_scorehand(4'd3, 4'd4, 4'd0, 4'd7);  // 3+4=7
      check_scorehand(4'd6, 4'd7, 4'd0, 4'd3);  // 6+7=13 -> 3
      check_scorehand(4'd4, 4'd3, 4'd5, 4'd5);  // 12 -> 2
      check_scorehand(`ACE, `JACK, `QUEEN, 4'd0);  // face cards

      $display("PASS");
    end
  end
endmodule
