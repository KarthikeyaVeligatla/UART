`timescale 1ns/1ps

module UART (
    input        clk,
    input        rst,

    // Transmitter
    input        tx_start,
    input  [7:0] tx_data,
    output       tx,
    output       busy,

    // Receiver
    input        rx,
    output [7:0] rx_data,
    output       rx_valid
);

    wire baud_tick;

    // Baud generator for TX
    baud_gen #(
        .CLOCK_FREQ(100_000_000),
        .BAUD_RATE(9600)
    ) BG (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // UART transmitter
    uart_tx UT (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .busy(busy)
    );

    // UART receiver
    uart_rx #(
        .CLOCK_FREQ(100_000_000),
        .BAUD_RATE(9600)
    ) UR (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

endmodule
