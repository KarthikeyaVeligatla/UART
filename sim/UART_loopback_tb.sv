`timescale 1ns/1ps

module UART_loopback_tb;

    localparam int CLOCK_FREQ = 100_000_000;
    localparam int BAUD_RATE  = 9600;
    localparam int DIV        = CLOCK_FREQ / BAUD_RATE;

    logic clk;
    logic rst;
    logic tx_start;
    logic [7:0] tx_data;

    wire tx;
    wire busy;
    wire rx;

    wire [7:0] rx_data;
    wire rx_valid;

    integer timeout;

    // Loopback connection
    assign rx = tx;

    // DUT
    UART DUT (
        .clk      (clk),
        .rst      (rst),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx       (tx),
        .busy     (busy),
        .rx       (rx),
        .rx_data  (rx_data),
        .rx_valid (rx_valid)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Waveform
    initial begin
        $dumpfile("UART_loopback.vcd");
        $dumpvars(0, UART_loopback_tb);
    end

    // Clock delay
    task wait_clocks(input integer n);
        repeat(n) @(negedge clk);
    endtask

    // Transmit and verify received byte
    task automatic test_byte(input logic [7:0] expected);

        begin

            $display("\nTransmitting: 0x%02h", expected);

            // Initiate transmission
            @(negedge clk);
            tx_data  = expected;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            if (busy !== 1'b1)
                $fatal(1, "FAIL: TX busy did not assert");

            // Wait for receiver to complete
            timeout = 0;

            while ((rx_valid !== 1'b1) &&
                   (timeout < 12*DIV)) begin

                @(negedge clk);
                timeout++;

            end

            if (rx_valid !== 1'b1)
                $fatal(1, "FAIL: RX timeout for 0x%02h", expected);

            // Verify received data
            if (rx_data !== expected)
                $fatal(1,
                    "FAIL: Expected 0x%02h, Received 0x%02h",
                    expected, rx_data);

            $display("PASS: Received 0x%02h correctly", rx_data);

            // Wait for transmitter to finish
            wait(busy == 1'b0);

            // Allow receiver to return to idle
            wait_clocks(DIV);

        end

    endtask

    // Main test
    initial begin

        rst      = 1'b1;
        tx_start = 1'b0;
        tx_data  = 8'h00;

        // Reset
        wait_clocks(5);

        rst = 1'b0;

        wait_clocks(5);

        // Loopback test cases
        test_byte(8'hB2);
        test_byte(8'h55);
        test_byte(8'hA5);

        $display("\n================================");
        $display("ALL UART LOOPBACK TESTS PASSED");
        $display("================================");

        #100;
        $finish;

    end

endmodule
