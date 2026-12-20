module happy_birthday_top (
    input i_clk,
    input i_rst,
    input i_tx_ena_n,

    output [27:0] o_hit_count,
    output reg o_hit_count_valid
);

    wire serial_data;
    wire tx_done;
    wire [15:0] hit_count;

    reg [13:0] clk_counter;
    reg clear_hit;

    reg [3:0] digit0;
    reg [3:0] digit1;
    reg [3:0] digit2;
    reg [3:0] digit3;

    wire [6:0] seg0;
    wire [6:0] seg1;
    wire [6:0] seg2;
    wire [6:0] seg3;

    // Transmitter
    birthday_transmitter TX (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_tx_ena_n(i_tx_ena_n),
        .o_serial_data(serial_data),
        .o_tx_done(tx_done)
    );

    // Birthday detector
    birthday_detector RX (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_clear(clear_hit),
        .i_serial_data(serial_data),
        .o_hit_count(hit_count)
    );

    // One-second counter: 10,000 cycles at 10 kHz
    always @(posedge i_clk) begin
        if (i_rst) begin
            clk_counter       <= 0;
            clear_hit         <= 0;
            o_hit_count_valid <= 0;
            digit0 <= 0;
            digit1 <= 0;
            digit2 <= 0;
            digit3 <= 0;
        end
        else begin
            clear_hit         <= 0;
            o_hit_count_valid <= 0;

            if (clk_counter == 9999) begin
                clk_counter <= 0;

                digit0 <= hit_count % 10;
                digit1 <= (hit_count / 10) % 10;
                digit2 <= (hit_count / 100) % 10;
                digit3 <= (hit_count / 1000) % 10;

                clear_hit         <= 1;
                o_hit_count_valid <= 1;
            end
            else begin
                clk_counter <= clk_counter + 1;
            end
        end
    end

    // Seven-segment decoders
    seven_segment D0 (.bcd(digit0), .seg(seg0));
    seven_segment D1 (.bcd(digit1), .seg(seg1));
    seven_segment D2 (.bcd(digit2), .seg(seg2));
    seven_segment D3 (.bcd(digit3), .seg(seg3));

    // Combine four 7-segment digits
    assign o_hit_count = {seg3, seg2, seg1, seg0};

endmodule
