
module dob_sipo_detector (
    input  wire clk,
    input  wire rst,
    input  wire din,
    output wire detected
);

    reg [8:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            shift_reg <= 9'b000000000;
        else
            shift_reg <= {shift_reg[7:0], din};
    end

    assign detected = (shift_reg == 9'b010001001);

endmodule
