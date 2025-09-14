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
  logic enable;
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
      assert (tb_card7seg.CARD7SEG.HEX0 == expected)
      else begin
        $error("Expected: %b, Actual %b", expected, CARD7SEG.HEX0);
        card7segERR = 1;
      end
  endtask
  // scorehand tests

  // statemachine tests

  initial begin : TEST_SUITE
    resetb = 0;
    @(posedge clk);
    resetb = 1;  // toggle reset
    @(posedge clk);

    begin : REG4TESTS
      $display("REG4TESTS");

      enable = 0;
      in = 4'd0;
      @(posedge clk);
      resetb = 0;
      @(posedge clk);


      // load val
      check_reg4(1, 4'b1010, 4'b1010);
      // hold val
      check_reg4(1, 4'b1111, 4'b1111);
      // load new val
      check_reg4(1, 4'b0001, 4'b0001);

      resetb = 0;
      @(posedge clk);
      assert (REG4.out == 4'b0000);
      else reg4ERR = 1;
      resetb = 1;

      if (reg4ERR) $display("FAIL");
      else $display("PASS");
    end

    begin : CARD7SEGTESTS
      $display("CARD7SEGTESTS");

      SW   = 4'd0;
      HEX0 = 7'b1111111;
      @(posedge clk)

      //CYCLE THROUGH DIGITS
      check_7_seg(
          `ACE, 7'b0001000);
      check_7_seg(4'd2, 7'b0100100);
      check_7_seg(4'd0, 7'b0000000);

      if (card7segERR) $display("FAIL");
      else $display("PASS");

    end
  end
endmodule
