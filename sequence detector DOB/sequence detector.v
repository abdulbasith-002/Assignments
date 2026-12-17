
module dob_sequence_detector (
    input  wire clk,
    input  wire rst,
    input  wire din,
    output reg  detected
);

    // State encoding
    localparam S0 = 4'd0,
               S1 = 4'd1,
               S2 = 4'd2,
               S3 = 4'd3,
               S4 = 4'd4,
               S5 = 4'd5,
               S6 = 4'd6,
               S7 = 4'd7,
               S8 = 4'd8;

    reg [3:0] state, next_state;

    // State register
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= S0;
        else
            state <= next_state;
    end

    // Next-state and output logic
    always @(*) begin
        next_state = S0;
        detected = 1'b0;

        case (state)

            S0: begin
                if (din == 0) next_state = S1;
                else          next_state = S0;
            end

            S1: begin
                if (din == 0) next_state = S1;
                else          next_state = S2;
            end

            S2: begin
                if (din == 0) next_state = S3;
                else          next_state = S0;
            end

            S3: begin
                if (din == 0) next_state = S4;
                else          next_state = S2;
            end

            S4: begin
                if (din == 0) next_state = S5;
                else          next_state = S2;
            end

            S5: begin
                if (din == 0) next_state = S1;
                else          next_state = S6;
            end

            S6: begin
                if (din == 0) next_state = S7;
                else          next_state = S0;
            end

            S7: begin
                if (din == 0) next_state = S8;
                else          next_state = S2;
            end

            S8: begin
                if (din == 0) next_state = S1;
                else begin
                    detected = 1'b1;
                    next_state = S2;
                end
            end

            default: next_state = S0;

        endcase
    end

endmodule
