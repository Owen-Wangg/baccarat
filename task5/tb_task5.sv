module tb_task5 ();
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

    @(posedge clk)  //draw 3rd;
    @(posedge clk)  //end game;
    assert (DUT.LEDR != 0)  //check if LED toggles ie score is displayed
    else $error("FAIL");

    $stop;
  end
endmodule
