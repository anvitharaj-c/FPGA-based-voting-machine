`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 18:59:42
// Design Name: 
// Module Name: seg7_control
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


module seg7_control(
    input clk_100MHz,
    input reset,
    input [1:0] the_state,
    input [3:0] c1_votes,
    input [3:0] c2_votes,
    input [3:0] c3_votes,
    input [3:0] total_votes,
    input [1:0] the_winner,

    output reg [0:6] seg,
    output reg [3:0] an
);

    parameter NULL=7'b1111111, ZERO=7'b0000001, ONE=7'b1001111, TWO=7'b0010010,
              THREE=7'b0000110, FOUR=7'b1001100, FIVE=7'b0100100,
              SIX=7'b0100000, SEVEN=7'b0001111, EIGHT=7'b0000000, NINE=7'b0000100;

    reg [1:0] sel;
    reg [16:0] cnt;

    always @(posedge clk_100MHz or posedge reset) begin
        if(reset) begin sel<=0; cnt<=0; end
        else if(cnt==99999) begin cnt<=0; sel<=sel+1; end
        else cnt<=cnt+1;
    end

    always @(*) begin
        case(sel)
            0: an=4'b0111;
            1: an=4'b1011;
            2: an=4'b1101;
            3: an=4'b1110;
        endcase
    end

    function [6:0] digit;
        input [3:0] num;
        case(num)
            0: digit=ZERO; 1: digit=ONE; 2: digit=TWO; 3: digit=THREE;
            4: digit=FOUR; 5: digit=FIVE; 6: digit=SIX;
            7: digit=SEVEN; 8: digit=EIGHT; 9: digit=NINE;
            default: digit=NULL;
        endcase
    endfunction

    always @(*) begin
        case(the_state)

            2'b01: begin // VOTING OPEN
                case(sel)
                    0: seg = digit(c1_votes);
                    1: seg = digit(c2_votes);
                    2: seg = digit(c3_votes);
                    3: seg = digit(total_votes);
                endcase
            end

            2'b11: begin // SHOW WINNER
                case(sel)
                    0: seg = digit(the_winner);
                    default: seg = NULL;
                endcase
            end

            default: seg = NULL;
        endcase
    end

endmodule
