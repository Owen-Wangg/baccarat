module tb_datapath ();

  // Your testbench goes here. Make sure your tests exercise the entire design
  // in the .sv file.  Note that in our tests the simulator will exit after
  // 10,000 ticks (equivalent to "initial #10000 $finish();").

  logic fclk, clk, resetb;
  logic load_pcard1, load_pcard2, load_pcard3 = 0;
  logic load_dcard1, load_dcard2, load_dcard3 = 0;
  logic [3:0] p3_out, pscore, dscore;
  logic [6:0] HEX5, HEX4, HEX3, HEX2, HEX1, HEX0;
  logic ERR = 0;

  datapath DUT (
      .slow_clock(clk),
      .fast_clock(fclk),
      .resetb(resetb),
      .load_pcard1(load_pcard1),
      .load_pcard2(load_pcard2),
      .load_pcard3(load_pcard3),
      .load_dcard1(load_dcard1),
      .load_dcard2(load_dcard2),
      .load_dcard3(load_dcard3),
      .pcard3_out(p3_out),
      .pscore_out(pscore),
      .dscore_out(dscore),
      .HEX5(HEX5),
      .HEX4(HEX4),
      .HEX3(HEX3),
      .HEX2(HEX2),
      .HEX1(HEX1),
      .HEX0(HEX0)
  );

  task automatic test_load(ref logic in);
    logic [41:0] temp, out;
    temp = {HEX5, HEX4, HEX3, HEX2, HEX1, HEX0};
    in   = 1;
    @(posedge clk);
    in = 0;
    @(posedge clk);
    out = {HEX5, HEX4, HEX3, HEX2, HEX1, HEX0};
    assert (out != temp)  //check dat value of out changed
    else begin
      $error("Register load fail");
      ERR = 1;
    end
  endtask

  //fast clk
  initial begin
    fclk = 0;
    forever #5 fclk = ~fclk;
  end

  //slow clk
  initial begin
    clk = 0;
    forever #20 clk = ~clk;
  end

  initial begin
    resetb = 0;
    @(posedge clk);
    resetb = 1;
    @(posedge clk);

    test_load(load_pcard1);
    test_load(load_pcard2);
    test_load(load_pcard3);
    assert (DUT.pcard3 == p3_out)
    else begin
      $error("FAILED TO UPDATE P3");
      ERR = 1;
    end

    test_load(load_dcard1);
    test_load(load_dcard2);
    test_load(load_dcard3);

    assert (pscore && dscore)
    else begin
      if (!pscore) begin
        assert ((DUT.pcard1 + DUT.pcard1 + DUT.pcard1 % 10 == 0))
        else begin
          ERR = 1;
          $error("FAILED TO UPDATE SCORE");
        end
      end
      if (!dscore) begin
        assert ((DUT.dcard1 + DUT.dcard2 + DUT.dcard3 % 10 == 0))
        else begin
          ERR = 1;
          $error("FAILED TO UPDATE SCORE");
        end
      end
    end

    if (ERR) $display("FAIL");
    else $display("PASS");
    $stop;
  end
endmodule
