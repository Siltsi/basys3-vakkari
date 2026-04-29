`timescale 1ns / 1ps

// Module used for controlling 7-segment displays
// Displays are split into two 2-digit values
// We can pass two values to the module we want shown

module sevenseg(
    input clk,
    input power,
    input tick, // 1kHz tick
    input [6:0] left_value,   // 0-99
    input [6:0] right_value,  // 0-99
    output reg [6:0] seg,
    output reg [3:0] an
);

// 7-segment encodings
// bit order is a, b, c, d, e, f, g
// segments are on when bits are low
function [6:0] encode;
    input [3:0] digit;
    begin
        case (digit)
            0: encode = 7'b0000001;
            1: encode = 7'b1001111;
            2: encode = 7'b0010010;
            3: encode = 7'b0000110;
            4: encode = 7'b1001100;
            5: encode = 7'b0100100;
            6: encode = 7'b0100000;
            7: encode = 7'b0001111;
            8: encode = 7'b0000000;
            9: encode = 7'b0000100;
            default: encode = 7'b1111111;
        endcase
    end
endfunction

// bits are in reverse order on the board
// use to reverse encodings to match board
function [6:0] reverse7;
    input [6:0] in;
    begin
        reverse7 = {in[0], in[1], in[2], in[3], in[4], in[5], in[6]};
    end
endfunction

// Digit splitting
wire [3:0] left_tens  = left_value / 10;
wire [3:0] left_ones  = left_value % 10;

wire [3:0] right_tens = right_value / 10;
wire [3:0] right_ones = right_value % 10;

// multiplexing
reg [1:0] digit_select = 0;

// cycle through 4 digits on board
// for illusion of simultaneous onnage
always @(posedge clk) begin
    if (!power) begin
        digit_select <= 0;
    end else if (tick) begin
        digit_select <= digit_select + 1;
    end
end

// select output digit and create number
always @(*) begin
    if (!power) begin
        seg <= 7'b1111111;
        an  <= 4'b1111;
    end else begin
        case (digit_select)
    
            // rightmost digit
            2'b00: begin
                an  = 4'b1110;
                seg = reverse7(encode(right_ones));
            end
    
            // right tens
            2'b01: begin
                an  = 4'b1101;
                seg = reverse7(encode(right_tens));
            end
    
            // left ones
            2'b10: begin
                an  = 4'b1011;
                seg = reverse7(encode(left_ones));
            end
    
            // left tens
            2'b11: begin
                an  = 4'b0111;
                seg = reverse7(encode(left_tens));
            end
    
        endcase
    end
end

endmodule
