module birthday_transmitter (
    input i_clk,
    input i_rst,
    input i_tx_ena_n,

    output reg o_serial_data,
    output reg o_tx_done
);

    reg [9:0] data_counter;
    reg [9:0] shift_reg;
    reg [3:0] bit_count;
    reg busy;

    always @(posedge i_clk) begin
        if (i_rst) begin
            data_counter  <= 0;
            shift_reg     <= 0;
            bit_count     <= 0;
            busy          <= 0;
            o_serial_data <= 0;
            o_tx_done     <= 0;
        end
        else begin
            o_tx_done <= 0;

            if (i_tx_ena_n == 0) begin
                if (busy == 0) begin
                    o_serial_data <= data_counter[0];
                    shift_reg     <= data_counter >> 1;
                    bit_count     <= 1;
                    busy          <= 1;
                end
                else begin
                    o_serial_data <= shift_reg[0];
                    shift_reg     <= shift_reg >> 1;

                    if (bit_count == 9) begin
                        busy         <= 0;
                        o_tx_done    <= 1;
                        data_counter <= data_counter + 1;
                    end
                    else begin
                        bit_count <= bit_count + 1;
                    end
                end
            end
        end
    end

endmodule
