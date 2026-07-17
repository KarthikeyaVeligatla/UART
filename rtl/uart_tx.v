module uart_tx(
    input clk,
    input rst,
    input baud_tick,
    input tx_start,
    input [7:0]tx_data,
    output reg tx,
    output reg busy
);
localparam IDLE=2'b00;
localparam START=2'b01;
localparam DATA=2'b10;
localparam STOP=2'b11;
reg [7:0] shift_reg;
reg [2:0] bit_count;
reg [1:0] state,next_state;
always@(*)begin
    case(state)
        IDLE:next_state=tx_start?START:IDLE;
        START:next_state=(baud_tick)?DATA:START;
        DATA:next_state=(baud_tick)?((bit_count==7)?STOP:DATA):DATA;
        STOP:next_state=(baud_tick)?IDLE:STOP;
        default: next_state = IDLE;
    endcase
end
always@(posedge clk)begin
    if(rst)begin
        state<=IDLE;
        tx<=1'b1;
        busy   <= 1'b0;
        bit_count <= 3'd0;
        shift_reg  <= 8'd0;
    end
    else begin
        state<=next_state;
        busy <= 1'b0; // Default pulse low

            case (state)
                IDLE: begin
                    //tx <= 1'b1;
                    if (tx_start) begin
                        shift_reg <= tx_data;
                        bit_count <= 0;
                    end
                    /*if (tx_start) begin
                        shift_reg  <= tx_data;
                        busy <= 1'b1;
                        state     <= START_BIT;
                    end*/
                end

                START: begin
                    //tx <= 1'b0;// Start bit is logic 0
                    //busy<=1'b1;
                    if(tx_start)begin
                        bit_count<=0;
                    end
                    /*if (baud_tick) begin
                        state     <= DATA_BITS;
                        bit_index <= 3'd0;
                    end*/
                end

                DATA: begin
                    //tx <= shift_reg[0]; // Send LSB first
                    //busy<=1'b1;
                    if (baud_tick) begin
                        shift_reg <= shift_reg >> 1;
                        bit_count <= bit_count + 1'b1;
                        /*if (bit_count < 7) begin
                            bit_count <= bit_count + 1'b1;
                        end else begin
                            state <= STOP_BIT;
                        end*/
                    end
                end

                STOP: begin
                    //tx <= 1'b1; // Stop bit is logic 1
                    //busy<=1'b1;
                    /*if (baud_tick) begin
                        tx_done   <= 1'b1;
                        tx_active <= 1'b0;
                        state     <= IDLE;
                    end*/
                end
                default: begin
                    //tx <= 1'b1;
                end
            endcase
    end
end
assign busy=(state!=IDLE);
assign tx = (state == IDLE || state == STOP) ? 1'b1 :(state == START)? 1'b0 :shift_reg[0];
endmodule