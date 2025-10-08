# Baccarat FPGA Engine

A hardware implementation of the Baccarat card game (Punto Banco variant) on FPGA, featuring a complete digital datapath and finite state machine controller.

## Contents

* [Overview](#overview)
* [About Baccarat](#about-baccarat)
* [System Architecture](#system-architecture)
* [Hardware Components](#hardware-components)
* [Implementation Details](#implementation-details)
* [Testing & Verification](#testing--verification)
* [Getting Started](#getting-started)

## Overview

This project implements a fully functional Baccarat game engine in hardware using Verilog/SystemVerilog. The design targets the DE1-SoC FPGA board and demonstrates fundamental digital design principles including datapath construction, finite state machine control, and hierarchical modular design.

**Key Features:**
- Complete hardware implementation of Punto Banco Baccarat rules
- Pseudo-random card generation using high-frequency counter sampling
- Seven-segment display driver for card visualization
- Automatic game flow with no user decision-making required
- Comprehensive testbench suite for all modules

**Tools Used:**
- Intel Quartus Prime for synthesis and implementation
- ModelSim for simulation and verification
- Verilog/SystemVerilog for hardware description

## About Baccarat

Baccarat is a high-stakes card game popular in casinos worldwide. This implementation focuses on Punto Banco, the variant commonly played in Las Vegas and Macau, where all moves are predetermined by the rules with no player decisions required.

### Game Rules

**Initial Deal:**
- Two cards are dealt to both the player and dealer (alternating: player, dealer, player, dealer)
- All cards are dealt face-up

**Scoring:**
- Cards Ace through 9: face value (Ace = 1)
- Tens, Jacks, Queens, Kings: value of 0
- Hand score = (sum of card values) mod 10
- Scores range from 0 to 9

**Natural Win:**
- If either hand totals 8 or 9 after initial deal, the game ends immediately
- Higher score wins; equal scores result in a tie

**Third Card Rules:**

If no natural occurs and the player's initial score is 0-5:
- Player receives a third card
- Dealer draws based on their score and the player's third card:
  - Dealer score 7: no draw
  - Dealer score 6: draw if player's third card is 6 or 7
  - Dealer score 5: draw if player's third card is 4, 5, 6, or 7
  - Dealer score 4: draw if player's third card is 2, 3, 4, 5, 6, or 7
  - Dealer score 3: draw if player's third card is anything except 8
  - Dealer score 0-2: always draw

If player's initial score is 6 or 7:
- Player does not draw
- Dealer draws if their score is 0-5

**Final Result:**
- After all cards are dealt, the hand with the higher score wins
- Equal scores result in a tie

## System Architecture

The system interfaces with the FPGA board through:
- **Inputs:** KEY0 (slow clock/step), KEY3 (reset), 50MHz clock
- **Outputs:** HEX0-HEX5 (card displays), LEDR0-LEDR9 (scores and winner indicators)

<p align="center"><img src="figures/baccarat-circuit.png" width="50%" height="50%" title="the Baccarat circuit"></p>

### User Interface

- **Reset (KEY3):** Active-low synchronous reset to start a new game
- **Step (KEY0):** Manual clock to advance through each game state
- **Player Hand Display:** HEX0-HEX2 show player's cards
- **Dealer Hand Display:** HEX3-HEX5 show dealer's cards
- **Player Score:** LEDR3-LEDR0 (binary representation)
- **Dealer Score:** LEDR7-LEDR4 (binary representation)
- **Winner Indicators:**
  - LEDR8: Player wins
  - LEDR9: Dealer wins
  - Both: Tie

## Hardware Components

The design follows a hierarchical architecture separating the datapath from the control logic:

### Block Diagram

<p align="center"><img src="figures/block-diagram.png" width="50%" height="50%" title="block diagram"></p>

### Module Descriptions

#### dealcard
Pseudo-random card generator using a high-frequency counter (50MHz) that cycles through values 1-13. When the user presses KEY0, the current counter value is sampled, providing randomness based on unpredictable human timing. This simulates drawing from an infinite deck.

**Note:** The asynchronous nature of the two clocks (50MHz and KEY0) may occasionally produce glitches during sampling, demonstrating real-world clock domain crossing challenges.

#### reg4
4-bit register bank for storing card values. Each hand (player and dealer) uses three registers for up to three cards. Cards are encoded as:
- 0: No card
- 1: Ace
- 2-9: Number cards
- 10: Ten
- 11: Jack
- 12: Queen
- 13: King

#### card7seg
Combinational logic for seven-segment display driver. Converts 4-bit card values to appropriate segment patterns:

<p align="center"><img src="figures/7seg.png" width="50%" height="50%" title="7-segment display"></p>

Card value mappings:
- 0 → Blank (no card)
- 1 → "A" (Ace)
- 2-9 → Digits
- 10 → "0" (Ten)
- 11 → "J" (Jack)
- 12 → "q" (Queen)
- 13 → "H" (King)

<p align="center"><img src="figures/card-7seg.png" width="20%" height="20%" title="card values"></p>

Outputs are active-low (0 = segment on, 1 = segment off).

#### scorehand
Combinational scoring logic that:
1. Maps each card to its point value (Ace-9 → face value, 10/J/Q/K → 0)
2. Sums the values of up to three cards
3. Computes (sum mod 10) for the final score

#### statemachine
Finite state machine controller implementing the complete Baccarat rule set. Generates control signals to orchestrate card dealing based on current game state, scores, and player's third card value.

**Inputs:**
- `pscore[3:0]`: Player's current score
- `dscore[3:0]`: Dealer's current score
- `pcard3[3:0]`: Player's third card (for dealer draw determination)

**Outputs:**
- `load_pcard1`, `load_pcard2`, `load_pcard3`: Player card load enables
- `load_dcard1`, `load_dcard2`, `load_dcard3`: Dealer card load enables

## Implementation Details

### Development Approach

The project was developed using a bottom-up methodology:

1. **Seven-Segment Driver:** Implemented and tested the card display logic independently
2. **Basic Datapath:** Created initial four-card dealing system with score calculation
3. **Complete State Machine:** Extended to handle all Baccarat rules including third-card logic
4. **Integration & Testing:** Combined all modules and performed comprehensive verification

### Design Hierarchy

<p align="center"><img src="figures/hierarchy.svg" width="40%" height="40%" title="design hierarchy"></p>

The hierarchical structure of the design:

```
task5 (top-level)
├── datapath
│   ├── dealcard
│   ├── reg4 (×6, one per card slot)
│   ├── card7seg (×6, one per display)
│   └── scorehand (×2, player and dealer)
└── statemachine
```

### State Machine

The controller in `task5/statemachine.sv` uses an enumerated state type:

| State | Action |
| --- | --- |
| `WAIT` | Reset state; wait for the first clock press |
| `P1`, `D1`, `P2`, `D2` | Deal the first four cards, alternating player and dealer |
| `EVAL` | Check for a natural (8 or 9); otherwise decide whether the player or only the dealer draws |
| `NATURAL` | Light the winner LEDs for a natural, then go to scoring |
| `P3` | Deal the player's third card when the player's score is 0-5 |
| `P3_CHECK` | Apply the dealer's drawing table, now that the player's third card is in its register |
| `D3` | Deal the dealer's third card |
| `SCORE` | Light the winner LEDs (both lit for a tie) and hold until reset |

A card register loads on the clock edge that leaves its dealing state, so each card appears on the press after that state is entered.

### Key Design Decisions

- **Modular Architecture:** Strict separation of datapath and control for clarity and reusability
- **Synchronous Design:** All registers use the same slow_clock with synchronous reset
- **Exhaustive State Coverage:** State machine explicitly handles all possible score and card combinations
- **Testability:** Each module designed with clear interfaces for independent verification

## Testing & Verification

### Testing Strategy

Comprehensive testbenches were developed for all modules:

- **Unit Tests:** Each module tested independently with exhaustive input coverage
- **Integration Tests:** Top-level testbench verifying complete game scenarios
- **Post-Synthesis Verification:** All tests run against synthesized netlists to catch synthesis issues

### Testbench Structure

Each `tb_*.sv` file:
- Instantiates the module under test
- Generates appropriate clock and reset signals
- Exercises all functional paths
- Uses waveform analysis and text output for verification

**Example Test Scenarios:**
- Natural wins (8 or 9 on initial deal)
- Player draws third card
- Dealer draws based on various player third cards
- Boundary conditions (scores of 0, 5, 6, 7)
- All possible score combinations

### Hardware Verification

The design was successfully verified on DE1-SoC hardware, demonstrating:
- Correct card dealing sequence
- Accurate score calculation
- Proper third-card rule implementation
- Correct winner determination
- Stable operation across multiple games

## Getting Started

### Prerequisites

- Intel Quartus Prime (Lite edition)
- ModelSim (included with Quartus)
- DE1-SoC FPGA board (or compatible virtual environment)

### Building the Project

**Option A: prebuilt bitstream.** Open the Quartus Programmer and load `Quartus/task5.sof` onto a DE1-SoC.

**Option B: build from source.**

1. Open `Quartus/task5.qpf` in Quartus Prime. Alternatively, create a new project with `task5` as
   the top-level entity and add all `.sv` files from `task5/`.
2. Import the pin assignments from `settings/DE1_SoC.qsf`.
3. Compile the design and program the board with the generated `.sof`.
4. Press `KEY3` to reset, then press `KEY0` to step through the states until the winner LEDs light.

### Running Simulations

From the `task5/` folder in ModelSim/Questa:

```tcl
vlib work
vlog *.sv
vsim work.tb_task5          # or tb_datapath, tb_scorehand, tb_statemachine
add wave -r /*
run -all
```

To try the design interactively without a board, use the virtual DE1-SoC in `de1-gui/`
(see [`de1-gui/README.md`](de1-gui/README.md)).

### Project Structure

```
.
├── task1/                 Seven-segment card decoder
│   ├── card7seg.sv
│   └── tb_card7seg.sv
├── task4/                 Datapath and four-card dealing state machine
│   ├── card7seg.sv, dealcard.sv, reg4.sv, scorehand.sv
│   ├── datapath.sv, statemachine.sv, task4.sv
│   └── tb_task4.sv
├── task5/                 Complete Baccarat engine (third-card rules)
│   ├── card7seg.sv, dealcard.sv, reg4.sv, scorehand.sv
│   ├── datapath.sv, statemachine.sv, task5.sv
│   └── tb_datapath.sv, tb_scorehand.sv, tb_statemachine.sv, tb_task5.sv
├── Quartus/               Quartus project and compiled task5.sof
├── de1-gui/               Virtual DE1-SoC board for simulation
├── settings/              Pin assignments (DE1-SoC, DE0-CV)
└── figures/               Diagrams used in this README
```
