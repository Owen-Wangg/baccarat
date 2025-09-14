module p_statemachine(input logic slow_clock, input logic resetb,
                    input logic [3:0] dscore, input logic [3:0] pscore, input logic [3:0] pcard3,
                    output logic load_pcard1, output logic load_pcard2, output logic load_pcard3,
                    output logic load_dcard1, output logic load_dcard2, output logic load_dcard3,
                    output logic player_win_light, output logic dealer_win_light);

// The code describing your state machine will go here.  Remember that
// a state machine consists of next state logic, output logic, and the 
// registers that hold the state.  You will want to review your notes from
// CPEN 211 or equivalent if you have forgotten how to write a state machine.

`define WAIT = 3'b000
`define P1 = 3'b001
`define P2 = 3'b010
`define D1 = 3'b011
`define D2 = 3'b100
`define STOP = 3'b101

    logic [2:0] p_state, n_state;

    //present state register
    always_ff @(posedge slow_clock or negedge resetb) begin
        if(!resetb)
            p_state <= `WAIT;
        else
            p_state <= n_state;
    end

    //next state logic
    always_comb begin
        case(p_state)
            `WAIT: n_state = `P1;
            `P1: n_state = `D1;
            `D1: n_state = `P2;
            `P2: n_state = `D2;
            `D2: n_state = `STOP;
            `STOP: n_state = `STOP;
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

        case(p_state)
            `WAIT: begin
                //outputs already default
            end
            `P1: begin
                load_pcard1 = 1;
            end
            `P2: begin
                load_pcard2 = 1;
            end
            `D1: begin
                load_dcard1 = 1;
            end
            `D2: begin
                load_dcard2 = 1;
            end
            `STOP: begin
                //natural
                if(pscore >= 8 || dscore >= 8) begin
                    if(pscore > dscore)
                        player_win_light = 1;
                    else if(dscore > pscore)
                        dealer_win_light = 1;
                    else begin  // tie with natural
                        player_win_light = 1;
                        dealer_win_light = 1;
                    end
                end
                // else if(pscore <= 5) begin
                //     //player draws third card
                //     load_pcard3 = 1;
                    
                //     //dealer draws third card based on rules
                //     if(dscore <= 5) begin
                //         load_dcard3 = 1;
                //     end
                // end
                // else if(pscore == 6 || pscore == 7) begin
                //     //player stands, dealer draws third card if dscore <= 5
                //     if(dscore <= 5) begin
                //         load_dcard3 = 1;
                //     end
                // end
            end
            
            default: begin
                //outputs already default
            end
        endcase
    end
endmodule

