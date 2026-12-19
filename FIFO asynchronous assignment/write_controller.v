`timescale 1ns/1ps

// ------------------------------------------------------------
// WRITE FSM
// Generates: 00, 01, 02, 03, 00, 01, ...
// One successful FIFO write is performed every two clkA cycles.
// ------------------------------------------------------------
module write_controller (
    input  wire       clkA,
    input  wire       rst,
    input  wire       fifo_full,
    output wire       fifo_wr_en,
    output reg [7:0]  fifo_wr_data
);

    localparam CHECK_FULL = 1'b0;
    localparam WRITE_DATA = 1'b1;

    reg state;

    // Never request a write when FIFO FULL is high.
    assign fifo_wr_en = (state == WRITE_DATA) && !fifo_full;

    always @(posedge clkA or posedge rst) begin
        if (rst) begin
            state        <= CHECK_FULL;
            fifo_wr_data <= 8'h00;
        end else begin
            case (state)

                CHECK_FULL: begin
                    // Wait until the FIFO has space.
                    if (!fifo_full)
                        state <= WRITE_DATA;
                end

                WRITE_DATA: begin
                    if (!fifo_full) begin
                        // This clock edge performs a successful write.
                        // Repeat the sequence after 03.
                        if (fifo_wr_data == 8'h03)
                            fifo_wr_data <= 8'h00;
                        else
                            fifo_wr_data <= fifo_wr_data + 1'b1;

                        state <= CHECK_FULL;
                    end else begin
                        state <= CHECK_FULL;
                    end
                end

                default: state <= CHECK_FULL;
            endcase
        end
    end

endmodule
