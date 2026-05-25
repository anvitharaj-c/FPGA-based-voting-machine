`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 18:57:49
// Design Name: 
// Module Name: top_voting_machine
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


module top_voting_machine(
    input clk_100MHz,
    input [15:0] sw,
    input btn_1,
    input btn_2,
    input btn_3,
    input btn_ov_cv,
    input reset,
    output [0:6] seg,
    output [3:0] an,
    output [15:0] LED
);

    wire w_1Hz, w_2Hz;
    wire w_btn1, w_btn2, w_btn3, w_btn_ov_cv, w_reset;
    wire w_en_leds;
    wire [1:0] w_the_state;
    wire [1:0] w_the_winner;

    wire [3:0] c1_votes, c2_votes, c3_votes, total_votes;

    oneHz_gen uno(.clk_100MHz(clk_100MHz), .clk_1Hz(w_1Hz));
    twoHz_gen dos(.clk_100MHz(clk_100MHz), .clk_2Hz(w_2Hz));

    btn_debounce b1(.clk(clk_100MHz), .btn_in(btn_1), .btn_out(w_btn1));
    btn_debounce b2(.clk(clk_100MHz), .btn_in(btn_2), .btn_out(w_btn2));
    btn_debounce b3(.clk(clk_100MHz), .btn_in(btn_3), .btn_out(w_btn3));
    btn_debounce bovcv(.clk(clk_100MHz), .btn_in(btn_ov_cv), .btn_out(w_btn_ov_cv));
    btn_debounce rst(.clk(clk_100MHz), .btn_in(reset), .btn_out(w_reset));

    led_driver led_d(.clk_2Hz(w_2Hz), .enable(w_en_leds), .LED(LED));

    state_machine sm(
        .clk_1Hz(w_1Hz),
        .btn1(w_btn1),
        .btn2(w_btn2),
        .btn3(w_btn3),
        .btn_ov_cv(w_btn_ov_cv),
        .reset(w_reset),
        .sw(sw),

        .c1_votes(c1_votes),
        .c2_votes(c2_votes),
        .c3_votes(c3_votes),
        .total_votes(total_votes),

        .the_state(w_the_state),
        .the_winner(w_the_winner),
        .enable_leds(w_en_leds)
    );

    seg7_control seg7(
        .clk_100MHz(clk_100MHz),
        .reset(w_reset),
        .the_state(w_the_state),
        .c1_votes(c1_votes),
        .c2_votes(c2_votes),
        .c3_votes(c3_votes),
        .total_votes(total_votes),
        .the_winner(w_the_winner),
        .seg(seg),
        .an(an)
    );

endmodule
