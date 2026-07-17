module baud_generator #(
    parameter CLOCK_FREQ = 100_000_000, // 100 MHz
    parameter BAUD_RATE  = 9600
)(
    input  wire clk,
    input  wire rst,
    output reg  baud_tick
);
localparam integer DIV = CLOCK_FREQ / BAUD_RATE;
reg [$clog2(DIV)-1:0] counter;
always@(posedge clk)begin
    if(rst)begin
        baud_tick<=0;
        counter<=0;
    end
    else begin
        if(counter == DIV-1) begin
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