`timescale 1ns/1ps

module baud_gen_tb;

    // Parameters
    localparam int CLOCK_FREQ = 100_000_000;
    localparam int BAUD_RATE  = 9600;
    localparam int DIV        = CLOCK_FREQ / BAUD_RATE;

    // DUT signals
    logic clk;
    logic rst;
    wire baud_tick;

    // DUT instantiation
    baud_gen #(
        .CLOCK_FREQ(CLOCK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) DUT (
        .clk       (clk),
        .rst       (rst),
        .baud_tick (baud_tick)
    );

    // 100 MHz clock: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // Main test
    initial begin

        $dumpfile("baud_gen.vcd");
        $dumpvars(0, baud_gen_tb);

        $display("--------------------------------");
        $display("BAUD GENERATOR TEST STARTED");
        $display("DIV = %0d", DIV);
        $display("--------------------------------");

        // Apply reset
        rst = 1;
        repeat(5) @(negedge clk);

        if (baud_tick !== 0)
            $fatal(1, "FAIL: baud_tick is not LOW during reset");

        rst = 0;

        // Check first tick
        repeat(DIV-1) @(negedge clk);

        if (baud_tick !== 0)
            $fatal(1, "FAIL: Tick occurred earlier than expected");

        @(negedge clk);

        if (baud_tick !== 1)
            $fatal(1, "FAIL: First baud tick missing");

        $display("PASS: First tick generated correctly");

        // Check pulse width
        @(negedge clk);

        if (baud_tick !== 0)
            $fatal(1, "FAIL: Baud tick pulse is wider than one clock");

        $display("PASS: Tick pulse width is one clock cycle");

        // Check second tick interval
        repeat(DIV-1) @(negedge clk);

        if (baud_tick !== 0)
            $fatal(1, "FAIL: Second tick occurred too early");

        @(negedge clk);

        if (baud_tick !== 1)
            $fatal(1, "FAIL: Second baud tick missing");

        $display("PASS: Second tick interval is correct");

        // Check third tick interval
        @(negedge clk);
        repeat(DIV-2) @(negedge clk);

        if (baud_tick !== 0)
            $fatal(1, "FAIL: Third tick occurred too early");

        @(negedge clk);

        if (baud_tick !== 1)
            $fatal(1, "FAIL: Third baud tick missing");

        $display("PASS: Third tick interval is correct");

        $display("--------------------------------");
        $display("ALL BAUD GENERATOR TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
