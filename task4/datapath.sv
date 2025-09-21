//Datapath module
// datapath code description. The datapath
// hierarchically instantiates six card7seg blocks, two scorehand
// blocks, and a dealcard block.
module datapath (
    input logic slow_clock,
    input logic fast_clock,
    input logic resetb,
    input logic load_pcard1,
    input logic load_pcard2,
    input logic load_pcard3,
    input logic load_dcard1,
    input logic load_dcard2,
    input logic load_dcard3,
    output logic [3:0] pcard3_out,
    output logic [3:0] pscore_out,
    output logic [3:0] dscore_out,
    output logic [6:0] HEX5,
    output logic [6:0] HEX4,
    output logic [6:0] HEX3,
    output logic [6:0] HEX2,
    output logic [6:0] HEX1,
    output logic [6:0] HEX0
);

  // The code describing your datapath will go here.  Your datapath
  // will hierarchically instantiate six card7seg blocks, two scorehand
  // blocks, and a dealcard block.  The registers may either be instatiated
  // or included as sequential always blocks directly in this file.
  //
  // Follow the block diagram in the Lab 1 handout closely as you write this code.

  logic [3:0] pcard1, pcard2, pcard3;
  logic [3:0] dcard1, dcard2, dcard3;
  logic [3:0] pscore, dscore;
  logic [3:0] new_card;

  dealcard dealcard (
      .clock(fast_clock),
      .resetb(resetb),
      .new_card(new_card)
  );

  reg4 p1_reg (
      .clock(slow_clock),
      .resetb(resetb),
      .enable(load_pcard1),
      .in(new_card),
      .out(pcard1)
  );
  reg4 p2_reg (
      .clock(slow_clock),
      .resetb(resetb),
      .enable(load_pcard2),
      .in(new_card),
      .out(pcard2)
  );
  reg4 p3_reg (
      .clock(slow_clock),
      .resetb(resetb),
      .enable(load_pcard3),
      .in(new_card),
      .out(pcard3)
  );

  reg4 d1_reg (
      .clock(slow_clock),
      .resetb(resetb),
      .enable(load_dcard1),
      .in(new_card),
      .out(dcard1)
  );
  reg4 d2_reg (
      .clock(slow_clock),
      .resetb(resetb),
      .enable(load_dcard2),
      .in(new_card),
      .out(dcard2)
  );
  reg4 d3_reg (
      .clock(slow_clock),
      .resetb(resetb),
      .enable(load_dcard3),
      .in(new_card),
      .out(dcard3)
  );

  scorehand player (
      .card1(pcard1),
      .card2(pcard2),
      .card3(pcard3),
      .total(pscore)
  );
  scorehand dealer (
      .card1(dcard1),
      .card2(dcard2),
      .card3(dcard3),
      .total(dscore)
  );

  card7seg p1_hex (
      .card(pcard1),
      .seg7(HEX0)
  );
  card7seg p2_hex (
      .card(pcard2),
      .seg7(HEX1)
  );
  card7seg p3_hex (
      .card(pcard3),
      .seg7(HEX2)
  );

  card7seg d1_hex (
      .card(dcard1),
      .seg7(HEX3)
  );
  card7seg d2_hex (
      .card(dcard2),
      .seg7(HEX4)
  );
  card7seg d3_hex (
      .card(dcard3),
      .seg7(HEX5)
  );

  assign pcard3_out = pcard3;
  assign pscore_out = pscore;
  assign dscore_out = dscore;

endmodule

