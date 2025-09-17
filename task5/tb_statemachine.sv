module tb_statemachine ();

  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 10,000 ticks (equivalent to "initial #10000 $finish();").

  `define ACE 4'b0001





  `define KING 4'b1101





  `define QUEEN 4'b1100





  `define JACK 4'b1011






  `define WAIT 4'b0000





  `define P1 4'b0001





  `define P2 4'b0010





  `define D1 4'b0011





  `define D2 4'b0100






  `define NATURAL 4'b0101





  `define P05 4'b0111





  `define P67 4'b1000





  `define P3 4'b1001





  `define D3 4'b1010





  `define SCORE 4'b1011






  //clk
  logic clk, resetb;
  initial begin : CLK
    clk = 0;
    forever #5 clk = ~clk;
  end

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

  initial begin : FSMTESTS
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

    check_FSM_OUT(0, 0, 0, 0, 1, 0, 0, 0);  //goes to d2
    assert (FSM.p_state == `D2)
    else $error("invalid state, expected: %b, actual: %b", `D2, FSM.p_state);

    @(posedge clk);  //deal third or win; //goes to post d2

    if (FSM.p_state == `NATURAL) begin
      assert (pscore >= 8 || dscore >= 8)
      else
        $error(
            "Invalid natural state, expected pscore or dscore >= 8, actual pscore: %d, actual dscore: %d",
            pscore,
            dscore
        );
    end else if (FSM.p_state == `P67) begin
      assert (pscore == 6 || pscore == 7)
      else
        $error("Invalid P67 state, expected pscore == 6 or pscore == 7, actual pscore: %d", pscore);
    end else begin
      assert (FSM.p_state == `P3)
      else $error("Invalid P3 state, expected pscore <= 5, actual pscore: %d", pscore);

      assert (pscore <= 5)
      else $error("Invalid P3 state, expected pscore <= 5, actual pscore: %d", pscore);

      @(posedge clk);  //need another clk cycle to get to o5
    end

    @(posedge clk);  //deal third or win;

    if (FSM.p_state == `P05) begin
      assert (pscore <= 5)
      else $error("Invalid P05 state, expected pscore <= 5, actual pscore: %d", pscore);
    end

    if (FSM.p_state == `D3) begin
      assert (dscore <= 5)
      else $error("Invalid D3 state, expected dscore <= 5, actual dscore: %d", dscore);
    end

    if (FSM.p_state == `SCORE) begin
      assert (player_win_light == 1 || dealer_win_light == 1)
      else
        $error(
            "Invalid SCORE state, expected player_win_light == 1 or dealer_win_light == 1, actual player_win_light: %b, actual dealer_win_light: %b",
            player_win_light,
            dealer_win_light
        );
    end

    $display("CHECK SCORE STATES");
    //check score states;
    assign FSM.p_state = `SCORE;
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
    $stop;
  end
endmodule
