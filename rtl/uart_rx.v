`timescale 1ns/1ps
module uart_rx #(
    parameter CLOCK_FREQ = 100_000_000,
    parameter BAUD_RATE  = 9600
)(
    input        clk,
    input        rst,
    input        rx,
    output reg [7:0] rx_data,
    output reg       rx_valid
);

    localparam integer CLKS_PER_BIT = CLOCK_FREQ / BAUD_RATE;
    localparam integer COUNTER_WIDTH = $clog2(CLKS_PER_BIT);
    localparam [COUNTER_WIDTH-1:0] HALF_BIT_COUNT = COUNTER_WIDTH'((CLKS_PER_BIT/2) - 1);
    localparam [COUNTER_WIDTH-1:0] FULL_BIT_COUNT = COUNTER_WIDTH'(CLKS_PER_BIT - 1);
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    reg [$clog2(CLKS_PER_BIT)-1:0] clock_count;

    // Synchronize asynchronous RX input
    reg rx_sync_1;
    reg rx_sync_2;

    always @(posedge clk) begin
        if (rst) begin
            rx_sync_1 <= 1'b1;
            rx_sync_2 <= 1'b1;
        end
        else begin
            rx_sync_1 <= rx;
            rx_sync_2 <= rx_sync_1;
        end
    end

    // UART receiver FSM
    always @(posedge clk) begin
        if (rst) begin
            state       <= IDLE;
            clock_count <= 0;
            bit_count   <= 0;
            shift_reg   <= 0;
            rx_data     <= 0;
            rx_valid    <= 0;
        end
        else begin

            rx_valid <= 1'b0;

            case (state)

                IDLE: begin
                    clock_count <= 0;

                    if (rx_sync_2 == 1'b0) begin
                        state <= START;
                    end
                end

                START: begin
                    if (clock_count == HALF_BIT_COUNT) begin
                        clock_count <= 0;

                        if (rx_sync_2 == 1'b0) begin
                            state     <= DATA;
                            bit_count <= 0;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                DATA: begin
                    if (clock_count == FULL_BIT_COUNT) begin
                        clock_count <= 0;

                        shift_reg[bit_count] <= rx_sync_2;

                        if (bit_count == 7) begin
                            state <= STOP;
                        end
                        else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                STOP: begin
                    if (clock_count == FULL_BIT_COUNT)  begin
                        clock_count <= 0;
                        state <= IDLE;

                        if (rx_sync_2 == 1'b1) begin
                            rx_data  <= shift_reg;
                            rx_valid <= 1'b1;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    clock_count <= 0;
                end

            endcase
        end
    end

endmodule
