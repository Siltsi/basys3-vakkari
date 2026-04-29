`timescale 1ns / 1ps

// This modue is used for setting speed and distance targets
// The + and - buttons can be held down

module target_adj (
    input clk,
    input up,
    input down,
    input [1:0] mode,
    output reg [6:0] target_speed = 50,
    output reg [6:0] target_distance = 50
);

localparam OFF = 2'b00;
localparam ACC    = 2'b11;

// Updates wanted per second
localparam UPDATES_PER_SECOND = 10; // 10 Hz

// Delay is how many cycles to wait before updating target again
// This enables holding + or - for smooth adjustment
localparam DELAY = 100_000_000 / UPDATES_PER_SECOND - 1;

reg [31:0] counter = 0;

always @(posedge clk) begin
    if (mode == OFF) begin
        target_speed <= 50;
        target_distance <= 50;
        counter <= 0;
    end else begin
        if (counter > 0) begin
            counter <= counter - 1;
        end else begin
        
            // Adjust target distance in ACC mode (30-70 "meters")
            if (mode == ACC) begin
                if (up && !down && target_distance < 70) begin
                    target_distance <= target_distance + 10;
                    counter <= DELAY;
                end
                else if (down && !up && target_distance > 30) begin
                    target_distance <= target_distance - 10;
                    counter <= DELAY;
                end
            end
            
            // In STANDBY and ACTIVE mode adjust speed target (0-99 km/h)
            else begin
                if (up && !down && target_speed < 99) begin
                    target_speed <= target_speed + 1;
                    counter <= DELAY;
                end
                else if (down && !up && target_speed > 0) begin
                    target_speed <= target_speed - 1;
                    counter <= DELAY;
                end
            end
        end
    end
end

endmodule