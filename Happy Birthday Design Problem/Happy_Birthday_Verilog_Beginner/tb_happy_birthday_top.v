
`timescale 1ns/1ps

module tb_happy_birthday_top;

    reg i_clk;
    reg i_rst;
    reg i_tx_ena_n;

    wire [27:0] o_hit_count;
    wire o_hit_count_valid;

    // Connect the top module
    happy_birthday_top DUT (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_tx_ena_n(i_tx_ena_n),
        .o_hit_count(o_hit_count),
        .o_hit_count_valid(o_hit_count_valid)
    );

    // Generate clock
    always #5 i_clk = ~i_clk;

    // Test
    initial begin

        // Initial values
        i_clk = 0;
        i_rst = 1;
        i_tx_ena_n = 0;

        // Apply reset
        #20;
        i_rst = 0;

        // Run simulation
        #200000;

        $finish;

    end

endmodule
