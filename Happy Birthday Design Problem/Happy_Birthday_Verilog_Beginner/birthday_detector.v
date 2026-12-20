module birthday_detector (
    input i_clk,
    input i_rst,
    input i_clear,
    input i_serial_data,

    output reg [15:0] o_hit_count
);

    reg [8:0] shift_reg;

    always @(posedge i_clk) begin
        if (i_rst) begin
            shift_reg   <= 0;
            o_hit_count <= 0;
        end
        else begin
            shift_reg <= {i_serial_data, shift_reg[8:1]};

            if (i_clear == 1) begin
                o_hit_count <= 0;
            end
            else if ({i_serial_data, shift_reg[8:1]} == 9'b010001001) begin
                o_hit_count <= o_hit_count + 1;
            end
        end
    end

endmodule
