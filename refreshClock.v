`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// Create Date: 04/19/2026 03:05:32 PM
// Design Name: 
// Module Name: RefreshClock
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

module refreshClock(clk, refreshclk);
input clk;
output refreshclk;

reg refreshclk = 1'b0;
reg [17:0] counter = 0;

always@(posedge clk)
  begin
    counter <= counter + 1;
    if (counter == 125000)
        begin
          counter <= 0;
          refreshclk <= ~refreshclk;
        end
  end

endmodule
