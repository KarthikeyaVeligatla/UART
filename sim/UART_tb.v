`timescale 1ns/1ps

module UART_tb;

    reg clk;
    reg rst;
    reg baud_tick;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire busy;

    localparam BIT_CLKS = 16;

    // DUT
    uart_tx DUT (
        .clk       (clk),
        .rst       (rst),
        .baud_tick (baud_tick),
        .tx_start  (tx_start),
        .tx_data   (tx_data),
        .tx        (tx),
        .busy      (busy)
    );

    // Clock generation: 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Waveform generation
    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, UART_tb);
    end

    // Wait for a specified number of clock cycles
    task wait_clocks(input integer n);
        begin
            repeat(n) @(negedge clk);
        end
    endtask

    // Generate one baud tick
    task pulse_baud_tick;
        begin
            baud_tick = 1'b1;
            @(negedge clk);
            baud_tick = 1'b0;
        end
    endtask

    // Transmit and verify one byte
    task transmit_and_check(input [7:0] expected_data);
        integer i;
        begin
            // Initiate transmission
            tx_data  = expected_data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            // Check busy
            if (busy !== 1'b1)
                $fatal(1, "FAIL: Busy did not assert");

            // Check start bit at its centre
            wait_clocks(BIT_CLKS/2);

            if (tx !== 1'b0)
                $fatal(1, "FAIL: Incorrect start bit");

            // Complete start bit
            wait_clocks(BIT_CLKS/2);
            pulse_baud_tick();

            // Check eight data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin

                wait_clocks(BIT_CLKS/2);

                if (tx !== expected_data[i])
                    $fatal(1,
                        "FAIL: Data bit %0d incorrect. Expected=%b, Got=%b",
                        i, expected_data[i], tx);

                wait_clocks(BIT_CLKS/2);

                pulse_baud_tick();

            end

            // Check stop bit
            wait_clocks(BIT_CLKS/2);

            if (tx !== 1'b1)
                $fatal(1, "FAIL: Incorrect stop bit");

            wait_clocks(BIT_CLKS/2);
            pulse_baud_tick();

            // Check return to idle
            if (busy !== 1'b0)
                $fatal(1, "FAIL: Busy did not deassert");

            if (tx !== 1'b1)
                $fatal(1, "FAIL: TX did not return to idle");

            $display("PASS: Successfully transmitted 0x%02h",
                     expected_data);
        end
    endtask

    // Main test sequence
    initial begin

        rst       = 1'b1;
        baud_tick = 1'b0;
        tx_start  = 1'b0;
        tx_data   = 8'h00;

        wait_clocks(4);

        rst = 1'b0;

        wait_clocks(4);

        transmit_and_check(8'hB2);

        wait_clocks(5);

        transmit_and_check(8'h55);

        $display("--------------------------------");
        $display("ALL UART TX TESTS PASSED");
        $display("--------------------------------");

        #100;
        $finish;

    end

endmodule