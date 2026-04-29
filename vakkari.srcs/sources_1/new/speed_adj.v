`timescale 1ns / 1ps

// Module simulates current speed change in cruise control modes
// Current speed is adjusted till target speed or distance matches
// Based on modes ACTIVE and ACC

module speed_adj(
    input clk,
    input [6:0] distance,
    input [6:0] target_speed,
    input [6:0] target_distance,
    input [1:0] mode,
    output reg [6:0] speed = 50
);

localparam OFF = 2'b00;
localparam ACTIVE = 2'b10;
localparam ACC    = 2'b11;

// clock for how frequently speed is adjusted

reg [24:0] counter = 0;
reg tick = 0;

always @(posedge clk) begin
    if (mode == OFF) begin
        counter <= 0;
        tick  <= 0;
    end
    else begin
        if (counter == 20_000_000 - 1) begin
            counter <= 0;
            tick  <= 1;
        end
        else begin
            counter <= counter + 1;
            tick  <= 0;
        end
    end
end

// Start adjusting current speed based on targets

always @(posedge clk) begin
    if (tick) begin
    
        case (mode)
            
            // Increase or decrease speed based on target speed
            // If under 10 km/h away from target adjust slower
            ACTIVE: begin
                if (speed < target_speed) begin
                    if (target_speed - speed < 10)
                        speed <= speed + 1;
                    else
                        speed <= speed + 2;
                end
                else if (speed > target_speed) begin
                    if (speed - target_speed < 10)
                        speed <= speed - 1;
                    else
                        speed <= speed - 2;
                end
            end
            
            // Increase or decrease speed based on target distance
            // If under 10 "meters" away from target distance adjust slower
            ACC: begin
                if (distance < target_distance) begin
                    if (target_distance - distance < 10)
                        if (speed <= 1)
                            speed <= 0;
                        else
                            speed <= speed - 1;
                    else
                        if (speed <= 2)
                            speed <= 0;
                        else
                            speed <= speed - 2;
                end
                else if (distance > target_distance) begin
                    if (distance - target_distance < 10)
                        if (speed >= 99)
                            speed <= 99;
                        else
                            speed <= speed + 1;
                    else
                        if (speed >= 98)
                            speed <= 99;
                        else
                            speed <= speed + 2;
                end
            end
            
        endcase
        
    end
end


endmodule