module tb_task4 ();
  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 100,000 ticks (equivalent to "initial #100000 $finish();").

  `define ACE 4'b0001
  `define KING 4'b1101
  `define QUEEN 4'b1100
  `define JACK 4'b1011

  `define WAIT 3'b000
  `define P1 3'b001
  `define P2 3'b010
  `define D1 3'b011
  `define D2 3'b100
  `define STOP 3'b101

  //clk
  logic clk, resetb;
  initial begin : CLK
    clk = 0;
    forever #10 clk = ~clk;
  end

  //fclk
  logic fclk;
  initial begin : FCLK
    fclk = 0;
    forever #2 fclk = ~fclk;
  end

  //reg4
  logic reg4ERR = 0;
  logic enable = 0;
  logic [3:0] in, out;
  reg4 REG4 (
      .clock(clk),
      .resetb(resetb),
      .enable(enable),
      .in(in),
      .out(out)
  );
  task automatic check_reg4(input logic en, input logic [3:0] data, input logic [3:0] expected);
    enable = en;
    in = data;
    @(posedge clk);
    @(posedge clk);
    assert (REG4.out == expected)
    else begin
      $error("Expected %b, got %b", expected, REG4.out);
      reg4ERR = 1;
    end
  endtask

  // card7seg
  logic card7segERR = 0;
  logic [3:0] SW;
  logic [6:0] HEX;
  card7seg CARD7SEG (
      .card(SW),
      .seg7(HEX)
  );
  task automatic check_7_seg(input logic [3:0] data, input logic [6:0] expected);
    SW = data;
    @(posedge clk)
      assert (CARD7SEG.seg7 == expected)
      else begin
        $error("Expected: %b, Actual %b", expected, CARD7SEG.seg7);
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

  // statemachine
  logic FSMERR = 0;
  logic [3:0] dscore, pscore, pcard3;
  logic load_pcard1, load_pcard2, load_pcard3;
  logic load_dcard1, load_dcard2, load_dcard3;
  logic player_win_light, dealer_win_light;
  statemachine FSM (
      .slow_clock(clk),
      .resetb(resetb),
      .dscore(dscore),
      .pscore(pscore),
      .pcard3(pcard3),
      .load_pcard1(load_pcard1),
      .load_pcard2(load_pcard2),
      .load_pcard3(load_pcard3),
      .load_dcard1(load_dcard1),
      .load_dcard2(load_dcard2),
      .load_dcard3(load_dcard3),
      .player_win_light(player_win_light),
      .dealer_win_light(dealer_win_light)
  );
  task automatic check_FSM_OUT(input logic p1, input logic p2, input logic p3, input logic d1,
                               input logic d2, input logic d3, input logic pl, input logic dl);
    @(posedge clk);
    $display("(p_state = %b)", FSM.p_state);

    assert (load_pcard1 == p1)
    else begin
      $error("Invalid out load_pcard1");
      FSMERR = 1;
    end

    assert (load_pcard2 == p2)
    else begin
      $error("Invalid out load_pcard2");
      FSMERR = 1;
    end

    assert (load_pcard3 == p3)
    else begin
      $error("Invalid out load_pcard3");
      FSMERR = 1;
    end

    assert (load_dcard1 == d1)
    else begin
      $error("Invalid out load_dcard1");
      FSMERR = 1;
    end

    assert (load_dcard2 == d2)
    else begin
      $error("Invalid out load_dcard2");
      FSMERR = 1;
    end

    assert (load_dcard3 == d3)
    else begin
      $error("Invalid out load_dcard3");
      FSMERR = 1;
    end

    assert (player_win_light == pl)
    else begin
      $error("Invalid player_win_light state");
      FSMERR = 1;
    end

    assert (dealer_win_light == dl)
    else begin
      $error("Invalid dealer_win_light state");
      FSMERR = 1;
    end
  endtask

  // task 4 top
  logic [3:0] key;
  logic [9:0] ledr;
  logic [6:0] HEX5, HEX4, HEX3, HEX2, HEX1, HEX0;
  assign key = {resetb, 2'b00, clk};
  task4 DUT (
      .CLOCK_50(fclk),
      .KEY(key),
      .LEDR(ledr),
      .HEX5(HEX5),
      .HEX4(HEX4),
      .HEX3(HEX3),
      .HEX2(HEX2),
      .HEX1(HEX1),
      .HEX0(HEX0)
  );

  initial begin : TEST_SUITE
    resetb = 0;
    @(posedge clk);
    resetb = 1;  // toggle reset
    @(posedge clk);

    begin : REG4TESTS
      $display("REG4 TESTS");
      check_reg4(1, 4'b1010, 4'b1010);  // load val
      check_reg4(0, 4'b1111, 4'b1010);  // hold val
      check_reg4(1, 4'b0001, 4'b0001);  // load new val

      resetb = 0;
      @(posedge clk);  //need to let signal settle before clk
      @(posedge clk);
      assert (REG4.out == 4'b0000)
      else begin
        reg4ERR = 1;
        $display("RESET FAIL");
      end
      resetb = 1;

      if (reg4ERR) $display("FAIL");
      else $display("PASS");
    end

    begin : CARD7SEGTESTS
      $display("CARD7SEG TESTS");

      SW = 4'd0;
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
      check_scorehand(4'd4, 4'd3, 4'd5, 4'd2);  // 12 -> 2
      check_scorehand(`ACE, `JACK, `QUEEN, 4'd1);  // face cards

      if (scorehandERR) $display("FAIL");
      else $display("PASS");
    end

    begin : FSMTESTS
      resetb = 0;
      dscore = 4'd0;
      pscore = 4'd0;
      pcard3 = 4'd0;

      @(posedge clk);
      resetb = 1;
      @(posedge clk);
      assert (FSM.p_state == `WAIT)
      else $error("invalid state, expected: %b, actual: %b", `WAIT, FSM.p_state);
      assert (FSM.player_win_light == 0 && FSM.dealer_win_light == 0)
      else $error("LED ERROR");

      check_FSM_OUT(1, 0, 0, 0, 0, 0, 0, 0);
      assert (FSM.p_state == `P1)
      else $error("invalid state, expected: %b, actual: %b", `P1, FSM.p_state);
      check_FSM_OUT(0, 0, 0, 1, 0, 0, 0, 0);

      assert (FSM.p_state == `D1)
      else $error("invalid state, expected: %b, actual: %b", `D1, FSM.p_state);
      check_FSM_OUT(0, 1, 0, 0, 0, 0, 0, 0);

      assert (FSM.p_state == `P2)
      else $error("invalid state, expected: %b, actual: %b", `P2, FSM.p_state);
      check_FSM_OUT(0, 0, 0, 0, 1, 0, 0, 0);

      assert (FSM.p_state == `D2)
      else $error("invalid state, expected: %b, actual: %b", `D2, FSM.p_state);

      pscore = 9;
      dscore = 1;  // player win
      check_FSM_OUT(0, 0, 0, 0, 0, 0, 1, 0);

      pscore = 1;
      dscore = 9;  // dealer win
      check_FSM_OUT(0, 0, 0, 0, 0, 0, 0, 1);

      pscore = 8;
      dscore = 9;  // dealer win
      check_FSM_OUT(0, 0, 0, 0, 0, 0, 0, 1);

      pscore = 9;
      dscore = 9;  // tie
      check_FSM_OUT(0, 0, 0, 0, 0, 0, 1, 1);

      if (FSMERR) $display("FAIL");
      else $display("PASS");
    end

    resetb = 0;
    @(posedge clk);
    resetb = 1;  // toggle reset
    @(posedge clk);

    begin : SMOKE
      @(posedge clk)  //draw cards;
      @(posedge clk)  //update reg;
      assert (DUT.dp.pcard1 != 0)
      else $error("FAILED P1");

      @(posedge clk)  //draw cards;
      @(posedge clk)  //update reg;
      assert (DUT.dp.dcard1 != 0)
      else $error("FAILED D1");

      @(posedge clk)  //draw cards;
      @(posedge clk)  //update reg;
      assert (DUT.dp.pcard2 != 0)
      else $error("FAILED P2");

      @(posedge clk)  //draw cards;
      @(posedge clk)  //update reg;
      assert (DUT.dp.dcard2 != 0)
      else $error("FAILED D2");

      assert (DUT.LEDR != 0)  //check if LED toggles ie score is displayed
      else $error("LED DISPLAY ERROR");
    end

    $stop;
  end
endmodule
