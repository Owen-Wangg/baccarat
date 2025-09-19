module tb_task5 ();
  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 100,000 ticks (equivalent to "initial #100000 $finish();").

  typedef enum logic [3:0] {
    WAIT    = 4'b0000,
    P1      = 4'b0001,
    P2      = 4'b0010,
    D1      = 4'b0011,
    D2      = 4'b0100,
    NATURAL = 4'b0101,
    P3      = 4'b1001,
    D3      = 4'b1010,
    EVAL    = 4'b0111,
    SCORE   = 4'b1011
  } state_t;

  state_t p_state, n_state;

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

  // task 5 top
  logic [3:0] key;
  logic [9:0] ledr;
  logic [6:0] HEX5, HEX4, HEX3, HEX2, HEX1, HEX0;
  assign key = {resetb, 2'b00, clk};
  task5 DUT (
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

  initial begin
    begin : SMOKE
      resetb = 0;
      @(posedge clk);
      resetb = 1;  // toggle reset
      @(posedge clk);

      @(posedge clk)  //draw cards;
      @(posedge clk)  //update reg;
      assert (DUT.dp.pcard1 != 0)
      else $error("FAILED P1");

      @(posedge clk)  //draw cards;
      assert (DUT.dp.dcard1 != 0)
      else $error("FAILED D1");

      @(posedge clk)  //draw cards;
      assert (DUT.dp.pcard2 != 0)
      else $error("FAILED P2");

      @(posedge clk)  //draw cards;
      assert (DUT.dp.dcard2 != 0)
      else $error("FAILED D2");

      @(posedge clk);
      @(posedge clk);  //draw 3rd;
      @(posedge clk);  //end game;
      assert (DUT.LEDR != 0)  //check if LED toggles ie score is displayed
      else $error("FAIL");

    end

    // begin : P6D3
    //   resetb = 0;
    //   @(posedge clk);
    //   resetb = 1;  // toggle reset
    //   @(posedge clk);
    //   DUT.pscore = 6;
    //   DUT.dscore = 3;
    //   force DUT.sm.p_state = 4'b0100;
    //   @(posedge clk);
    //   release DUT.sm.p_state;
    //
    //   @(posedge clk);
    //   @(posedge clk);
    //   assert (DUT.sm.p_state == D3)
    //   else $error("Invalid P6,D3");
    //
    //   @(posedge clk);
    //   @(posedge clk);
    //
    //   assert (DUT.sm.player_win_light == 1)
    //   else $error("Invalid P6,D3 win");
    // end
    //
    //
    // begin : P2D3
    //   resetb = 0;
    //   @(posedge clk);
    //   resetb = 1;  // toggle reset
    //   @(posedge clk);
    //   DUT.pscore = 2;
    //   DUT.dscore = 3;
    //   force DUT.sm.p_state = 4'b0100;
    //   @(posedge clk);
    //   release DUT.sm.p_state;
    //
    //   @(posedge clk);
    //   @(posedge clk);
    //   assert (DUT.sm.p_state == P3)
    //   else $error("Invalid P2,D3");
    //
    //   @(posedge clk);
    //   @(posedge clk);
    //
    //
    //   assert (DUT.sm.dealer_win_light == 1)
    //   else $error("Invalid P2,D3 win");
    // end
    $stop;
  end
endmodule
