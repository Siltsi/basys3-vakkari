`timescale 1ns / 1ps

// This module is used for Lidar Lite V3
// It calculates distance to object in centimeters using PWM

module lidar(
    input wire clk,
    input wire pwm,
    output reg [31:0] distance_cm
);

// synchronizer
reg pwm_d1 = 0;
reg pwm_d2 = 0;

// synchronize pwm input to avoid metastability
always @(posedge clk) begin
    pwm_d1 <= pwm;
    pwm_d2 <= pwm_d1;
end

wire rising_edge  = (pwm_d1 == 1 && pwm_d2 == 0);
wire falling_edge = (pwm_d1 == 0 && pwm_d2 == 1);

// pulse measurement
reg [31:0] counter = 0;
reg [31:0] pulse_width = 0;
reg measuring = 0;

// safety timeout
reg [31:0] timeout = 0;

always @(posedge clk) begin

    // default timeout increment
    if (measuring)
        timeout <= timeout + 1;
    else
        timeout <= 0;

    // start of pulse
    if (rising_edge) begin
        counter   <= 0;
        measuring <= 1;
    end

    // counting high time
    if (measuring) begin
        counter <= counter + 1;

        // if PWM stuck high, reset measurement
        if (timeout > 100_000_000) begin
            measuring <= 0;
            counter <= 0;
        end
    end

    // end of pulse
    if (falling_edge && measuring) begin
        pulse_width <= counter;
        measuring <= 0;
    end
end

// convert pulse width to cm
// for Lidar Lite V3 1 cm is 10 us
always @(posedge clk) begin
    if (pulse_width > 0)
        // pulse_width divided by 1000
        distance_cm <= pulse_width / 1000;
        //distance_cm <= (pulse_width * 32'd41943) >> 22;
end

endmodule