module statemachine (
    input logic slow_clock,
    input logic resetb,
    input logic [3:0] dscore,
    input logic [3:0] pscore,
    input logic [3:0] pcard3,
    output logic load_pcard1,
    output logic load_pcard2,
    output logic load_pcard3,
    output logic load_dcard1,
    output logic load_dcard2,
    output logic load_dcard3,
    output logic player_win_light,
    output logic dealer_win_light
);

  // The code describing your state machine will go here.  Remember that
  // a state machine consists of next state logic, output logic, and the
  // registers that hold the state.  You will want to review your notes from
  // CPEN 211 or equivalent if you have forgotten how to write a state machine.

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




  logic [3:0] p_state, n_state;
  logic [3:0] midscore = 0;  //score after D2
  logic [3:0] p3;
  assign p3 = pscore - midscore;

  //present state register
  always_ff @(posedge slow_clock) begin
    if (!resetb) p_state <= `WAIT;
    else p_state <= n_state;
  end

  //save score after second cards are dealt
  always_ff @(posedge slow_clock or negedge resetb) begin
    if (!resetb) midscore <= 0;
    else if (p_state == `D2) midscore <= pscore;
  end

  //next state logic
  always_comb begin
    unique case (p_state)
      `WAIT: n_state = `P1;
      `P1: n_state = `D1;
      `D1: n_state = `P2;
      `P2: n_state = `D2;
      `D2: begin
        if (pscore >= 8 || dscore >= 8) begin
          n_state = `NATURAL;
        end else if (pscore >= 6) begin
          n_state = `P67;
        end else begin
          n_state = `P3;
        end
      end
      `P3: n_state = `P05;
      `P67: begin
        if (dscore <= 5) n_state = `D3;
        else n_state = `SCORE;
      end
      `P05: begin
        case (dscore)
          4'd7: n_state = `SCORE;
          4'd6: begin
            if (p3 == 6 || p3 == 7) n_state = `D3;
            else n_state = `SCORE;
          end
          4'd5: begin
            if (p3 >= 4 && p3 <= 7) n_state = `D3;
            else n_state = `SCORE;
          end
          4'd4: begin
            if (p3 >= 2 && p3 <= 7) n_state = `D3;
            else n_state = `SCORE;
          end
          4'd3: begin
            if (p3 != 8) n_state = `D3;
            else n_state = `SCORE;
          end
          default: n_state = `D3;
        endcase
      end
      `D3: n_state = `SCORE;
      `SCORE: n_state = `SCORE;  //might need 1 mor state after score for score to sync
      default: n_state = `WAIT;
    endcase
  end

  //output logic
  always_comb begin
    //default outputs
    load_pcard1 = 0;
    load_pcard2 = 0;
    load_pcard3 = 0;
    load_dcard1 = 0;
    load_dcard2 = 0;
    load_dcard3 = 0;
    player_win_light = 0;
    dealer_win_light = 0;

    unique case (p_state)
      `P1: load_pcard1 = 1;
      `P2: load_pcard2 = 1;
      `D1: load_dcard1 = 1;
      `D2: load_dcard2 = 1;
      `NATURAL: begin
        //natural
        if (pscore >= 8 || dscore >= 8) begin
          if (pscore > dscore) player_win_light = 1;
          else if (dscore > pscore) dealer_win_light = 1;
          else begin  // tie with natural
            player_win_light = 1;
            dealer_win_light = 1;
          end
        end
      end
      `P3: load_pcard3 = 1;
      `D3: load_dcard3 = 1;
      `SCORE: begin
        if (pscore > dscore) player_win_light = 1;
        else if (dscore > pscore) dealer_win_light = 1;
        else begin  // tie
          player_win_light = 1;
          dealer_win_light = 1;
        end
      end
      default: ;  //outputs already default
    endcase
  end
endmodule
