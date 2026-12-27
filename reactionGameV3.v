`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: David Shervheim
// Create Date: 04/29/2026 09:08:05 AM
// Design Name: 
// Module Name: reactionGame
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision: V3
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module reactionGame(input btnStart, btnReset, btnPlay, clk, output reg [15:0] LED, reg [7:0] seg, reg [3:0] an);

//instantiate clock divider for 7-seg display
refreshClock myRefreshClock(clk, refreshClock);

//declarations
reg [1:0]  state;
reg [29:0] randomLEDTimeCounter; //minimum bit-width for counting to 5.684 sec; counts up to randomLEDTimeDelay
reg [29:0] randomLEDTimeDelay;   //minimum bit-width for holding up to 5.684 sec
reg [16:0] reactionTimeCounter;
reg [3:0] digit0, digit1, digit2, digit3;
reg [3:0] currentDigitToDisplay;
reg previousBtnPlayState = 0;

//LFSR and feedback declaration, LFSR cannot be 0 otherwise it would be stuck in 0's case
reg [15:0] LFSR = 16'b1;
wire feedback;

//game states declaration
parameter GAME_OFF = 2'b00;
parameter WAITING_FOR_LED = 2'b01;
parameter GAME_ACTIVE = 2'b10;
parameter GAME_END = 2'b11;

//xor bit 15, 13, 12, and 10 (standard taps for 16-bit register)
assign feedback = LFSR[15] ^ LFSR[13] ^ LFSR[12] ^ LFSR[10];

//initialize 7-seg and state
initial begin
LED = 16'b0000_0000_0000_0000;
an = 4'b1110;
state = GAME_OFF;
end

always @(posedge clk) begin

//constantly refresh LFSR with feedback wire
LFSR <= {LFSR[15:0], feedback}; //concatenation operator; upper-bit is truncated

case(state)

//default state; the game is waiting for player to hit start button
GAME_OFF: begin
                  LED <= 16'b0000_0000_0000_0000; //ensure LED's are off and digits are reset
                  digit0 <= 0; digit1 <= 0; digit2 <= 0; digit3 <= 0;
                  if (btnStart) begin
                  randomLEDTimeDelay <= (300_000_000 + {LFSR, 12'b0}); //minimum 3-sec wait time + caputre LFSR and add 12 bits
                  state <= WAITING_FOR_LED;                            //worst LFSR + 12'b will be is 2.684 sec
                  end                                                  //so worst wait time is 5.684 sec
            end

//player is waiting for random LED to light
WAITING_FOR_LED: begin  
                         randomLEDTimeCounter <= randomLEDTimeCounter + 1;
                         if (randomLEDTimeCounter > randomLEDTimeDelay) begin
                         LED <= (16'b0000_0000_0000_0001 << LFSR[3:0]); //shifts 1-bit into LED by amount LFSR
                         state <= GAME_ACTIVE;
                         end
                   end

//digits are calculated here to be sent to 7-seg display
GAME_ACTIVE: begin
                     previousBtnPlayState <= btnPlay; //ensures btnPlay isn't held down
                     
                     if (btnPlay && !previousBtnPlayState) begin
                     state <= GAME_END;
                     end else
                        if (reactionTimeCounter == 100000) begin //logic for converting ns to ms
                        reactionTimeCounter <= 0;
                                        
                           if (digit0 < 9) begin //1ms
                           digit0 <= digit0 + 1;
                           end else begin
                           digit0 <= 0;
                             
                              if (digit1 < 9) begin //10ms
                              digit1 <= digit1 + 1;
                              end else begin
                              digit1 <= 0;
                                
                                 if (digit2 < 9) begin //100ms
                                 digit2 <= digit2 + 1;
                                 end else begin
                                 digit2 <= 0;
                                      
                                    if (digit3 < 9) begin //1000ms or seconds
                                    digit3 <= digit3 + 1;
                                    end else begin
                                    digit3 <= 0;
                                    
                                    end
                                 end
                              end
                           end
                        end else reactionTimeCounter <= reactionTimeCounter + 1;
                end

//reset all counters, leds, digits, LFSR, and return to GAME_OFF if btnReset is pushed
GAME_END: begin
                  if (btnReset) begin
                  LED <= 16'b0000_0000_0000_0000;
                  LFSR <= 16'b1;
                  randomLEDTimeCounter <= 0;
                  reactionTimeCounter <= 0;
                  digit0 <= 0; digit1 <= 0; digit2 <= 0; digit3 <= 0;
                  state <= GAME_OFF;
                  end
            end                   
endcase

end

//cycle through anode and send current digit to currentDigitToDisplay
//digits are offset by 1 place due to ghosting issue
always @(posedge refreshClock) begin
    case (an)
        4'b1110: begin an <= 4'b1101; currentDigitToDisplay[3:0] <= digit1[3:0]; end
        4'b1101: begin an <= 4'b1011; currentDigitToDisplay[3:0] <= digit2[3:0]; end
        4'b1011: begin an <= 4'b0111; currentDigitToDisplay[3:0] <= digit3[3:0]; end
        4'b0111: begin an <= 4'b1110; currentDigitToDisplay[3:0] <= digit0[3:0]; end
    endcase
end

//update 7-seg display to currentDigitToDisplay
always @(*) begin
    case (currentDigitToDisplay)
        4'd0: seg = 8'b11000000;
        4'd1: seg = 8'b11111001;
        4'd2: seg = 8'b10100100;
        4'd3: seg = 8'b10110000;
        4'd4: seg = 8'b10011001;
        4'd5: seg = 8'b10010010;
        4'd6: seg = 8'b10000010;
        4'd7: seg = 8'b11111000;
        4'd8: seg = 8'b10000000;
        4'd9: seg = 8'b10010000;
    default: seg = 8'b11111111;
endcase
        
//ensure 4th decimal point is always on
if (an == 4'b0111) begin
seg[7] = 1'b0;
end else
seg[7] = 1'b1;
end

endmodule
