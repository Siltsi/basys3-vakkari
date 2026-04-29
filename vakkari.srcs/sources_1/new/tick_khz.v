`timescale 1ns / 1ps

// Module generates a 1kHz tick for 7-segment module
// This is used for switching between the 4 digits

module tick_khz(
    input clk,
    output reg tick = 0
);

reg [16:0] counter = 0;

always @(posedge clk) begin
    if (counter == 100_000 - 1) begin
        counter <= 0;
        tick <= 1;
    end else begin
        counter <= counter + 1;
        tick <= 0;
    end
end

endmodule