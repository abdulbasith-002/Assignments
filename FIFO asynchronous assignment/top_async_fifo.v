`timescale 1ns/1ps

// ------------------------------------------------------------
// TOP MODULE: connects write FSM, asynchronous FIFO and read FSM.
// ------------------------------------------------------------
module top_async_fifo (
    input  wire       clkA,
    input  wire       clkB,
    input  wire       rst,

    output wire       wr_en,
    output wire [7:0] wr_data,
    output wire       full,

    output wire       rd_en,
    output wire [7:0] rd_data,
    output wire       empty,

    output wire       data_valid,
    output wire [31:0] error_count
);

    wire [7:0] fifo_data_to_reader;

    // Write-side controller.
    write_controller WRITE_FSM (
        .clkA         (clkA),
        .rst          (rst),
        .fifo_full    (full),
        .fifo_wr_en   (wr_en),
        .fifo_wr_data (wr_data)
    );

    // 64 x 8 asynchronous FIFO.
    async_fifo #(
        .DATA_WIDTH (8),
        .ADDR_WIDTH (6)
    ) FIFO (
        .wr_clk  (clkA),
        .rd_clk  (clkB),
        .rst     (rst),
        .wr_en   (wr_en),
        .wr_data (wr_data),
        .full    (full),
        .rd_en   (rd_en),
        .rd_data (fifo_data_to_reader),
        .empty   (empty)
    );

    // Read-side controller.
    read_controller READ_FSM (
        .clkB          (clkB),
        .rst           (rst),
        .fifo_empty    (empty),
        .fifo_rd_data  (fifo_data_to_reader),
        .fifo_rd_en    (rd_en),
        .received_data (rd_data),
        .data_valid    (data_valid),
        .error_count   (error_count)
    );

endmodule
