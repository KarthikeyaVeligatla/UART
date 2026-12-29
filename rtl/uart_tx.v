`timescale 1ns/1ps
module uart_tx (
    input        clk,
    input        rst,
    input        baud_tick,
    input        tx_start,
    input  [7:0] tx_data,
    output       tx,
    output       busy
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [7:0] shift_reg;
    reg [2:0] bit_count;
    reg [1:0] state, next_state;

    // Edge-detect tx_start so a held-high input can't retrigger transmission
    reg  tx_start_d;
    wire tx_start_pulse = tx_start & ~tx_start_d;

    always @(posedge clk) begin
        if (rst)
            tx_start_d <= 1'b0;
        else
            tx_start_d <= tx_start;
    end

    // Next-state logic
    always @(*) begin
        case (state)
            IDLE:  next_state = tx_start_pulse ? START : IDLE;
            START: next_state = baud_tick ? DATA : START;
            DATA:  next_state = baud_tick ? ((bit_count == 7) ? STOP : DATA) : DATA;
            STOP:  next_state = baud_tick ? IDLE : STOP;
            default: next_state = IDLE;
        endcase
    end

    // State register + datapath
    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            bit_count <= 3'd0;
            shift_reg <= 8'd0;
        end else begin
            state <= next_state;

            case (state)
                IDLE: begin
                    if (tx_start_pulse) begin
                        shift_reg <= tx_data;
                        bit_count <= 3'd0;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        shift_reg <= shift_reg >> 1;
                        bit_count <= bit_count + 1'b1;
                    end
                end

                default: begin
                    // START, STOP: no datapath action needed
                end
            endcase
        end
    end

    assign busy = (state != IDLE);
    assign tx   = (state == IDLE || state == STOP) ? 1'b1 :
                  (state == START)                 ? 1'b0 :
                  shift_reg[0];

endmodule
