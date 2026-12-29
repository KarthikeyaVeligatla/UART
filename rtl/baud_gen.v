`timescale 1ns/1ps
module baud_gen #(
    parameter CLOCK_FREQ = 100_000_000, // 100 MHz
    parameter BAUD_RATE  = 9600
)(
    input  wire clk,
    input  wire rst,
    output reg  baud_tick
);
localparam integer DIV = CLOCK_FREQ / BAUD_RATE;
localparam integer COUNTER_WIDTH = $clog2(DIV);

localparam [COUNTER_WIDTH-1:0] TERMINAL_COUNT = COUNTER_WIDTH'(DIV - 1);
reg [COUNTER_WIDTH-1:0] counter;
always@(posedge clk)begin
    if(rst)begin
        baud_tick<=0;
        counter<=0;
    end
    else begin
        if (counter == TERMINAL_COUNT) begin
        counter <= 0;
        baud_tick <= 1;
        end
        else begin
            counter <= counter + 1;
            baud_tick <= 0;
        end
    end
end
endmodule
