`timescale 1ns / 1ps

// Debounce and edge detection
// For cruise controls set and acc buttons (mode switching)

module debounce (
    input clk,
    input btn_in,
    output btn_out
);

// Number of cycles input must remain stable (debounce time)
parameter COUNT_MAX = 1_000_000;

reg [31:0] counter = 0;

reg btn_sync_0 = 0;
reg btn_sync_1 = 0;

reg level = 0;
reg level_prev = 0;

// Synchronize button input to avoid metastability
always @(posedge clk) begin
    btn_sync_0 <= btn_in;
    btn_sync_1 <= btn_sync_0;
end

// Debounce (wait for stable input and update level)
always @(posedge clk) begin
    if (level == btn_sync_1) begin
        counter <= 0;
    end else begin
        if (counter == COUNT_MAX) begin
            level <= btn_sync_1;
            counter <= 0;
        end else begin
            counter <= counter + 1;
        end
    end
end

// Store previous level for edge detection
always @(posedge clk) begin
    level_prev <= level;
end

// Generate single-cycle pulse on rising edge
assign btn_out = level & ~level_prev;

endmodule