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

  initial begin : TESTS
    resetb = 0;
    @(posedge clk);
    resetb = 1;  // toggle reset
    @(posedge clk);

    // reg4 tests
    logic enable;
    logic [3:0] in, out;
    reg4 REG4 (
        .clk(clk),
        .resetb(resetb),
        .enable(enable),
        .in(in),
        .out(out)
    );
    begin : REG4TESTS
      $display("REG4TESTS");

      logic reg4ERR = 0;
      enable = 0;
      in = 4'd0;
      @(posedge clk);
      resetb = 0;
      @(posedge clk);

      // load val
      enable = 1;
      in = 4'b1010;
      @(posedge clk);
      assert (REG4.out == 4'b1010);
      else reg4ERR = 1;

      // hold val
      enable = 0;
      in = 4'b1111;
      @(posedge clk);
      assert (REG4.out == 4'b1010);
      else reg4ERR = 1;

      // load new val
      enable = 1;
      in = 4'b0001;
      @(posedge clk);
      assert (REG4.out == 4'b0001);
      else reg4ERR = 1;

      resetb = 0;
      @(posedge clk);
      assert (REG4.out == 4'b0000);
      else reg4ERR = 1;
      resetb = 1;

      if (reg4ERR) $display("FAIL");
      else $display("PASS");
    end

    // card7seg tests
    logic [3:0] SW;
    logic [6:0] HEX0;
    card7seg CARD7SEG (
        .SW  (SW),
        .HEX0(HEX0)
    );
    begin : CARD7SEGTESTS
      $display("CARD7SEGTESTS");

      logic card7segERR = 0;
      SW   = 4'd0;
      HEX0 = 7'b1111111;
      @(posedge clk)

      //CYCLE THROUGH DIGITS
      SW = `ACE;
      @(posedge clk)
      assert (CARD7SEG.HEX0 == 7'b0001000);
      else card7segERR = 1;

      SW = 4'd2;
      @(posedge clk)
      assert (CARD7SEG.HEX0 == 7'b0100100);
      else card7segERR = 1;

      SW = 4'd0;
      @(posedge clk)
      assert (CARD7SEG.HEX0 == 7'b0000000);
      else card7segERR = 1;

      if (card7segERR) $display("FAIL");
      else $display("PASS");

    end

    // scorehand tests


    // statemachine tests
  end
endmodule
