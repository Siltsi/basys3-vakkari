`timescale 1ns / 1ps

// Top module for a cars cruise control system
// Contains the FSM and other module instances
// Made by Totti Sillanpää and Eemeli Ranta

module top(
    input clk,
    input power,
    input set,
    input acc,
    input up,
    input down,
    output [6:0] seg,
    output [3:0] an,
    output reg pwr_led,
    output reg act_led,
    output reg acc_led,
    input pwm
    );

// Debounce set and acc buttons

wire set_db, acc_db;

debounce db_set  (.clk(clk), .btn_in(set),  .btn_out(set_db));
debounce db_acc  (.clk(clk), .btn_in(acc),  .btn_out(acc_db));

// Modes

reg [1:0] mode = 0;

localparam OFF     = 2'b00;
localparam STANDBY = 2'b01;
localparam ACTIVE  = 2'b10;
localparam ACC     = 2'b11;

// FSM

always @ (posedge clk) begin
    pwr_led <= power;
    act_led <= (mode == ACTIVE);
    acc_led <= (mode == ACC);
    if (!power) begin
        mode <= OFF;
    end else begin
        
        case (mode)
            OFF: begin
                if (power) mode <= STANDBY;
            end
            
            STANDBY: begin
                if (set_db) begin
                    mode <= ACTIVE;
                end
            end
            
            ACTIVE: begin
                if (set_db) begin
                    mode <= STANDBY;
                end else if (acc_db) begin
                    mode <= ACC;
                end
            end
            
            ACC: begin
                if (acc_db) begin
                    mode <= ACTIVE;
                end else if (set_db) begin
                    mode <= STANDBY;
                end
            end
            
            default: mode <= OFF;
            
        endcase
    end
end

// Update speed and distance targets

wire [6:0] target_speed;
wire [6:0] target_distance;

target_adj adjust_target (
    .clk(clk),
    .up(up),
    .down(down),
    .mode(mode),
    .target_speed(target_speed),
    .target_distance(target_distance)
    );    

// Measure distance to "car in front" using lidar

wire [31:0] distance_cm;

lidar lidar_pwm (
    .clk(clk),
    .pwm(pwm),
    .distance_cm(distance_cm)
    );

wire [6:0] distance_cut; // cut to 0-99 cm
assign distance_cut = (distance_cm > 7'd99) ? 7'd99 : distance_cm[6:0];

// Adjust current speed

wire [6:0] speed;

speed_adj adjust_speed (
    .clk(clk),
    .distance(distance_cut),
    .target_speed(target_speed),
    .target_distance(target_distance),
    .mode(mode),
    .speed(speed)
    );

// Generate 1kHz tick for 7-segment module

wire cycle_tick;

tick_khz khz_tick_gen (
    .clk(clk),
    .tick(cycle_tick)
);

// Update 7-segment display
reg [6:0] target;

always @ (*) begin
    case (mode)
        ACTIVE: begin
            target = target_speed;
        end
        ACC: begin
            target = target_distance;
        end
        
        default: begin
            target = 7'b0000000;
        end
    endcase     
end

sevenseg seven_segment_display (
    .clk(clk),
    .power(power),
    .tick(cycle_tick),
    .left_value(target),
    .right_value(speed),
    .seg(seg),
    .an(an)
    );

endmodule
