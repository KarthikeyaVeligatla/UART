`timescale 1ns/1ps

module UART_integration_tb;

    localparam int CLOCK_FREQ = 100_000_000;
    localparam int BAUD_RATE  = 9600;
    localparam int DIV        = CLOCK_FREQ / BAUD_RATE;

    logic clk;
    logic rst;
    logic tx_start;
    logic [7:0] tx_data;

    wire tx;
    wire busy;

    integer i;

    // DUT
    UART DUT (
        .clk      (clk),
        .rst      (rst),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx       (tx),
        .busy     (busy)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Waveform
    initial begin
        $dumpfile("UART_integration.vcd");
        $dumpvars(0, UART_integration_tb);
    end

    // Wait for clock cycles
    task wait_clocks(input integer n);
        repeat(n) @(negedge clk);
    endtask

    // Verify one UART transmission
    task automatic transmit_and_check(input logic [7:0] expected_data);

        begin
            $display("\nTesting byte: 0x%02h", expected_data);

            // Start transmission
            @(negedge clk);
            tx_data  = expected_data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            // Check busy
            if (busy !== 1'b1)
                $fatal(1, "FAIL: Busy did not assert");

            // Check start bit at its centre.
            // First baud tick occurs DIV clocks after reset.
            // Subsequent tick intervals are DIV clocks.
            wait_clocks(DIV/2);

            if (tx !== 1'b0)
                $fatal(1, "FAIL: Start bit incorrect");

            // Move to the centre of data bit 0
            wait_clocks(DIV);
            
            for (i = 0; i < 8; i++) begin

                if (tx !== expected_data[i])
                    $fatal(1,
                        "FAIL: Data bit %0d, expected %b, got %b",
                        i, expected_data[i], tx);

                wait_clocks(DIV);
            end

            // Check stop bit
            if (tx !== 1'b1)
                $fatal(1, "FAIL: Stop bit incorrect");

            // Wait until transmitter returns to IDLE
            wait_clocks(DIV/2);

            if (busy !== 1'b0)
                $fatal(1, "FAIL: Busy did not deassert");

            if (tx !== 1'b1)
                $fatal(1, "FAIL: TX not idle HIGH");

            $display("PASS: Byte 0x%02h transmitted correctly",
                     expected_data);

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

        // Test 1
        transmit_and_check(8'hB2);

        // Idle gap
        wait_clocks(DIV);

        // Test 2
        transmit_and_check(8'h55);

        $display("\n--------------------------------");
        $display("ALL INTEGRATION TESTS PASSED");
        $display("--------------------------------");

        #100;
        $finish;

    end

endmodule
