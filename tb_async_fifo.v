`timescale 1ns/1ps

// ------------------------------------------------------------
// TESTBENCH
// Runs three independent clock-ratio tests:
//
// Case 1: clkA = 100 MHz, clkB = 100 MHz
// Case 2: clkA = 100 MHz, clkB =  75 MHz
// Case 3: clkA =  75 MHz, clkB = 100 MHz
//
// Clock periods:
// 100 MHz = 10 ns
//  75 MHz = 13.333 ns
// ------------------------------------------------------------

module fifo_test_case #(
    parameter real CLK_A_PERIOD = 10.0,
    parameter real CLK_B_PERIOD = 10.0,
    parameter integer CASE_NUMBER = 1,
    parameter integer EXPECT_FULL = 0,
    parameter integer EXPECT_EMPTY = 0
)(
    output reg done
);

    reg clkA = 1'b0;
    reg clkB = 1'b0;
    reg rst  = 1'b1;

    wire wr_en;
    wire [7:0] wr_data;
    wire full;

    wire rd_en;
    wire [7:0] rd_data;
    wire empty;

    wire data_valid;
    wire [31:0] error_count;

    integer write_count;
    integer read_count;
    integer full_seen;
    integer empty_seen;
    integer protocol_errors;

    // Independent clocks. Their edges are not assumed to align.
    always #(CLK_A_PERIOD/2.0) clkA = ~clkA;
    always #(CLK_B_PERIOD/2.0) clkB = ~clkB;

    top_async_fifo DUT (
        .clkA       (clkA),
        .clkB       (clkB),
        .rst        (rst),
        .wr_en      (wr_en),
        .wr_data    (wr_data),
        .full       (full),
        .rd_en      (rd_en),
        .rd_data    (rd_data),
        .empty      (empty),
        .data_valid (data_valid),
        .error_count(error_count)
    );

    // Count successful writes and observe FULL in write domain.
    always @(posedge clkA) begin
        if (rst) begin
            write_count <= 0;
            full_seen   <= 0;
        end else begin
            if (wr_en && full)
                protocol_errors <= protocol_errors + 1;

            if (wr_en)
                write_count <= write_count + 1;

            if (full)
                full_seen <= 1;
        end
    end

    // Count received words and observe EMPTY in read domain.
    always @(posedge clkB) begin
        if (rst) begin
            read_count <= 0;
            empty_seen <= 0;
        end else begin
            if (rd_en && empty)
                protocol_errors <= protocol_errors + 1;

            if (data_valid)
                read_count <= read_count + 1;

            if (empty)
                empty_seen <= 1;
        end
    end

    initial begin
        done           = 0;
        write_count    = 0;
        read_count     = 0;
        full_seen      = 0;
        empty_seen     = 0;
        protocol_errors= 0;

        // Keep reset active initially, then release it.
        #100;
        rst = 1'b0;

        // Run long enough to observe FIFO behaviour.
        #50000;

        $display("");
        $display("========== CASE %0d RESULTS ==========", CASE_NUMBER);
        $display("clkA period = %0.3f ns", CLK_A_PERIOD);
        $display("clkB period = %0.3f ns", CLK_B_PERIOD);
        $display("Successful writes = %0d", write_count);
        $display("Successful reads  = %0d", read_count);
        $display("FULL observed     = %0d", full_seen);
        $display("EMPTY observed    = %0d", empty_seen);
        $display("Data errors       = %0d", error_count);
        $display("Protocol errors   = %0d", protocol_errors);

        // Check the important requirements for this clock case.
        if (error_count != 0) begin
            $display("CASE %0d FAIL: data sequence error", CASE_NUMBER);
        end else if (protocol_errors != 0) begin
            $display("CASE %0d FAIL: attempted read/write while blocked", CASE_NUMBER);
        end else if (read_count == 0 || write_count == 0) begin
            $display("CASE %0d FAIL: no FIFO activity", CASE_NUMBER);
        end else if (EXPECT_FULL && !full_seen) begin
            $display("CASE %0d FAIL: expected FULL was not observed", CASE_NUMBER);
        end else if (EXPECT_EMPTY && !empty_seen) begin
            $display("CASE %0d FAIL: expected EMPTY was not observed", CASE_NUMBER);
        end else begin
            $display("CASE %0d PASS", CASE_NUMBER);
        end

        done = 1'b1;
    end

endmodule


module tb_async_fifo;

    wire done1, done2, done3;

    // CASE 1: Both clocks are 100 MHz.
    fifo_test_case #(
        .CLK_A_PERIOD (10.0),
        .CLK_B_PERIOD (10.0),
        .CASE_NUMBER  (1),
        .EXPECT_FULL  (0),
        .EXPECT_EMPTY (0)
    ) CASE1 (.done(done1));

    // CASE 2: Write clock is faster than read clock.
    // FIFO should eventually become FULL.
    fifo_test_case #(
        .CLK_A_PERIOD (10.0),
        .CLK_B_PERIOD (13.333333),
        .CASE_NUMBER  (2),
        .EXPECT_FULL  (1),
        .EXPECT_EMPTY (0)
    ) CASE2 (.done(done2));

    // CASE 3: Read clock is faster than write clock.
    // FIFO should repeatedly become EMPTY.
    fifo_test_case #(
        .CLK_A_PERIOD (13.333333),
        .CLK_B_PERIOD (10.0),
        .CASE_NUMBER  (3),
        .EXPECT_FULL  (0),
        .EXPECT_EMPTY (1)
    ) CASE3 (.done(done3));

    initial begin
        // Save all three cases into one waveform file for GTKWave.
        $dumpfile("fifo_wave.vcd");
        $dumpvars(0, tb_async_fifo);
        wait (done1 && done2 && done3);
        $display("");
        $display("========================================");
        $display("ALL THREE CLOCK CONFIGURATION TESTS DONE");
        $display("========================================");
        $finish;
    end

endmodule
