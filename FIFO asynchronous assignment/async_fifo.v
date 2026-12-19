`timescale 1ns/1ps

// ------------------------------------------------------------
// Asynchronous FIFO
// Depth      : 64 words
// Data width : 8 bits
// Write side : wr_clk
// Read side  : rd_clk
//
// Binary pointers address the memory.
// Gray-code pointers cross between clock domains.
// ------------------------------------------------------------
module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 6       // 2^6 = 64 locations
)(
    input  wire                  wr_clk,
    input  wire                  rd_clk,
    input  wire                  rst,       // Active-high reset

    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output reg                   full,

    input  wire                  rd_en,
    output wire [DATA_WIDTH-1:0] rd_data,
    output reg                   empty
);

    localparam PTR_WIDTH = ADDR_WIDTH + 1;

    // Storage array: 64 words, each 8 bits wide.
    reg [DATA_WIDTH-1:0] memory [0:(1<<ADDR_WIDTH)-1];

    // Binary and Gray-code pointers (one extra wrap bit).
    reg [PTR_WIDTH-1:0] wr_bin;
    reg [PTR_WIDTH-1:0] wr_gray;
    reg [PTR_WIDTH-1:0] rd_bin;
    reg [PTR_WIDTH-1:0] rd_gray;

    // Two flip-flop synchronizers for crossing clock domains.
    reg [PTR_WIDTH-1:0] rd_gray_sync1, rd_gray_sync2;
    reg [PTR_WIDTH-1:0] wr_gray_sync1, wr_gray_sync2;

    wire do_write = wr_en && !full;
    wire do_read  = rd_en && !empty;

    wire [PTR_WIDTH-1:0] wr_bin_next;
    wire [PTR_WIDTH-1:0] rd_bin_next;
    wire [PTR_WIDTH-1:0] wr_gray_next;
    wire [PTR_WIDTH-1:0] rd_gray_next;

    wire full_next;
    wire empty_next;

    // Convert binary pointer to Gray code.
    function [PTR_WIDTH-1:0] binary_to_gray;
        input [PTR_WIDTH-1:0] binary_value;
        begin
            binary_to_gray = (binary_value >> 1) ^ binary_value;
        end
    endfunction

    // Calculate next pointers.
    assign wr_bin_next  = wr_bin + do_write;
    assign rd_bin_next  = rd_bin + do_read;
    assign wr_gray_next = binary_to_gray(wr_bin_next);
    assign rd_gray_next = binary_to_gray(rd_bin_next);

    // FIFO is FULL when the next write pointer is one complete
    // buffer ahead of the synchronized read pointer.
    // In Gray code, invert the two most significant read-pointer bits.
    assign full_next =
        (wr_gray_next ==
        {~rd_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
          rd_gray_sync2[PTR_WIDTH-3:0]});

    // FIFO is EMPTY when the next read pointer equals the
    // synchronized write pointer.
    assign empty_next = (rd_gray_next == wr_gray_sync2);

    // --------------------------------------------------------
    // Synchronize READ pointer into WRITE clock domain.
    // --------------------------------------------------------
    always @(posedge wr_clk or posedge rst) begin
        if (rst) begin
            rd_gray_sync1 <= {PTR_WIDTH{1'b0}};
            rd_gray_sync2 <= {PTR_WIDTH{1'b0}};
        end else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
        end
    end

    // --------------------------------------------------------
    // Synchronize WRITE pointer into READ clock domain.
    // --------------------------------------------------------
    always @(posedge rd_clk or posedge rst) begin
        if (rst) begin
            wr_gray_sync1 <= {PTR_WIDTH{1'b0}};
            wr_gray_sync2 <= {PTR_WIDTH{1'b0}};
        end else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
        end
    end

    // --------------------------------------------------------
    // WRITE DOMAIN: memory write, write pointer and FULL flag.
    // --------------------------------------------------------
    always @(posedge wr_clk or posedge rst) begin
        if (rst) begin
            wr_bin  <= {PTR_WIDTH{1'b0}};
            wr_gray <= {PTR_WIDTH{1'b0}};
            full    <= 1'b0;
        end else begin
            if (do_write)
                memory[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;

            wr_bin  <= wr_bin_next;
            wr_gray <= wr_gray_next;
            full    <= full_next;
        end
    end

    // --------------------------------------------------------
    // READ DOMAIN: read pointer and EMPTY flag.
    // The first available word is visible on rd_data while
    // empty is low (first-word-fall-through style).
    // --------------------------------------------------------
    always @(posedge rd_clk or posedge rst) begin
        if (rst) begin
            rd_bin  <= {PTR_WIDTH{1'b0}};
            rd_gray <= {PTR_WIDTH{1'b0}};
            empty   <= 1'b1;
        end else begin
            rd_bin  <= rd_bin_next;
            rd_gray <= rd_gray_next;
            empty   <= empty_next;
        end
    end

    // Asynchronous view of the current FIFO head.
    // The read controller samples this only when empty == 0.
    assign rd_data = memory[rd_bin[ADDR_WIDTH-1:0]];

endmodule
