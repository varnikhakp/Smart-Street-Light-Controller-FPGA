`timescale 1ns / 1ps
module smart_street_light #(
    parameter CLK_FREQ = 100_000_000,
    parameter UPDATE_FREQ = 1
)(
    input clk,
    input rst,
    input ldr,
    input pir,
    output reg [1:0] light
);

// Binary state encoding
parameter DAY = 2'b00,
          NIGHT_IDLE = 2'b01,
          MOTION = 2'b10;

// Clock divider
localparam DIV_COUNT = CLK_FREQ / UPDATE_FREQ;

reg [31:0] count;
wire slow_tick;

assign slow_tick = (count == DIV_COUNT - 1);

// Clock divider logic
always @(posedge clk or posedge rst)
begin
    if(rst)
        count <= 0;
    else if(slow_tick)
        count <= 0;
    else
        count <= count + 1;
end

// State registers
reg [1:0] state, next_state;

// State register
always @(posedge clk or posedge rst)
begin
    if(rst)
        state <= DAY;
    else if(slow_tick)
        state <= next_state;
end

// Next state logic
always @(*)
begin
    case(state)

        DAY:
            if(ldr)
                next_state = NIGHT_IDLE;
            else
                next_state = DAY;

        NIGHT_IDLE:
            if(!ldr)
                next_state = DAY;
            else if(pir)
                next_state = MOTION;
            else
                next_state = NIGHT_IDLE;

        MOTION:
            if(!ldr)
                next_state = DAY;
            else if(pir)
                next_state = MOTION;
            else
                next_state = NIGHT_IDLE;

        default:
            next_state = DAY;

    endcase
end

// Moore output logic
always @(*)
begin
    case(state)

        DAY:        light = 2'b00;
        NIGHT_IDLE: light = 2'b01;
        MOTION:     light = 2'b10;

        default:    light = 2'b00;

    endcase
end

endmodule
