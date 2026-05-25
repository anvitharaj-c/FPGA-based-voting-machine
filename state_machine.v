`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 18:58:54
// Design Name: 
// Module Name: state_machine
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module state_machine(
    input clk_1Hz,
    input btn1,
    input btn2,
    input btn3,
    input btn_ov_cv,
    input reset,
    input [15:0] sw,

    output reg [3:0] c1_votes,
    output reg [3:0] c2_votes,
    output reg [3:0] c3_votes,
    output reg [3:0] total_votes,

    output reg [1:0] the_state,
    output reg [1:0] the_winner,
    output enable_leds
);

    reg [1:0] state_reg;
    reg [1:0] timer;

    reg [15:0] admin_code = 16'b1000_0001_1000_0001;

    parameter IDLE = 2'b00;
    parameter VOTING_OPEN = 2'b01;
    parameter VOTING_CLOSED = 2'b10;
    parameter SHOW_WINNER = 2'b11;

    // STATE TRANSITION
    always @(posedge clk_1Hz or posedge reset) begin
        if(reset)
            state_reg <= IDLE;
        else begin
            case(state_reg)
                IDLE:
                    if(btn_ov_cv && sw == admin_code)
                        state_reg <= VOTING_OPEN;

                VOTING_OPEN:
                    if(btn_ov_cv && sw == admin_code)
                        state_reg <= VOTING_CLOSED;

                VOTING_CLOSED:
                    if(timer == 3)
                        state_reg <= SHOW_WINNER;

                SHOW_WINNER:
                    if(btn_ov_cv)
                        state_reg <= IDLE;
            endcase
        end
    end

    // TIMER (3 sec delay)
    always @(posedge clk_1Hz or posedge reset) begin
        if(reset)
            timer <= 0;
        else if(state_reg == VOTING_CLOSED)
            timer <= timer + 1;
        else
            timer <= 0;
    end

    // VOTING LOGIC
    always @(posedge clk_1Hz or posedge reset) begin
        if(reset) begin
            c1_votes <= 0;
            c2_votes <= 0;
            c3_votes <= 0;
            total_votes <= 0;
        end
        else if(state_reg == VOTING_OPEN) begin
            if(btn1) begin
                c1_votes <= c1_votes + 1;
                total_votes <= total_votes + 1;
            end
            if(btn2) begin
                c2_votes <= c2_votes + 1;
                total_votes <= total_votes + 1;
            end
            if(btn3) begin
                c3_votes <= c3_votes + 1;
                total_votes <= total_votes + 1;
            end
        end
    end

    // WINNER LOGIC
    always @(posedge clk_1Hz or posedge reset) begin
        if(reset)
            the_winner <= 0;
        else if(state_reg == SHOW_WINNER) begin
            if(c1_votes > c2_votes && c1_votes > c3_votes)
                the_winner <= 2'b01;
            else if(c2_votes > c1_votes && c2_votes > c3_votes)
                the_winner <= 2'b10;
            else if(c3_votes > c1_votes && c3_votes > c2_votes)
                the_winner <= 2'b11;
            else
                the_winner <= 2'b00;
        end
    end

    assign enable_leds = (state_reg == VOTING_OPEN);

    always @(*) begin
        the_state = state_reg;
    end

endmodule
