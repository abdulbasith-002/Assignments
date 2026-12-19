`timescale 1ns/1ps

// ------------------------------------------------------------
// READ FSM
// Reads whenever FIFO is not empty.
// Checks the received data against 00, 01, 02, 03 repeatedly.
// ------------------------------------------------------------
module read_controller (
    input  wire       clkB,
    input  wire       rst,
    input  wire       fifo_empty,
    input  wire [7:0] fifo_rd_data,
    output wire       fifo_rd_en,
    output reg [7:0]  received_data,
    output reg        data_valid,
    output reg [31:0] error_count
);

    localparam CHECK_EMPTY = 1'b0;
    localparam READ_DATA   = 1'b1;

    reg state;
    reg [7:0] expected_data;

    // Never request a read when FIFO EMPTY is high.
    assign fifo_rd_en = (state == READ_DATA) && !fifo_empty;

    always @(posedge clkB or posedge rst) begin
        if (rst) begin
            state         <= CHECK_EMPTY;
            expected_data <= 8'h00;
            received_data <= 8'h00;
            data_valid    <= 1'b0;
            error_count   <= 32'd0;
        end else begin
            // data_valid is a one-clock pulse.
            data_valid <= 1'b0;

            case (state)

                CHECK_EMPTY: begin
                    // Wait until at least one word is available.
                    if (!fifo_empty)
                        state <= READ_DATA;
                end

                READ_DATA: begin
                    if (!fifo_empty) begin
                        // fifo_rd_data is the current FIFO head.
                        received_data <= fifo_rd_data;
                        data_valid    <= 1'b1;

                        // Verify order and detect missing/corrupt data.
                        if (fifo_rd_data !== expected_data)
                            error_count <= error_count + 1'b1;

                        // Expected sequence: 00, 01, 02, 03, repeat.
                        if (expected_data == 8'h03)
                            expected_data <= 8'h00;
                        else
                            expected_data <= expected_data + 1'b1;

                        state <= CHECK_EMPTY;
                    end else begin
                        state <= CHECK_EMPTY;
                    end
                end

                default: state <= CHECK_EMPTY;
            endcase
        end
    end

endmodule
