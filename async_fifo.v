`timescale 1ns / 1ps

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16  // Must be power of 2
)(
    input wire wclk,      // Write clock
    input wire rclk,      // Read clock
    input wire wrst_n,    // Write reset (active low)
    input wire rrst_n,    // Read reset (active low)
    input wire [DATA_WIDTH-1:0] wdata,  // Write data
    input wire winc,      // Write increment
    input wire rinc,      // Read increment
    output wire [DATA_WIDTH-1:0] rdata, // Read data
    output wire wfull,    // Write full flag
    output wire rempty    // Read empty flag
);

// Local parameters
localparam PTR_WIDTH = $clog2(DEPTH);

// Internal signals
reg [PTR_WIDTH:0] wptr_bin = 0;  // Write pointer binary
reg [PTR_WIDTH:0] rptr_bin = 0;  // Read pointer binary
reg [PTR_WIDTH:0] wptr_gray = 0; // Write pointer gray
reg [PTR_WIDTH:0] rptr_gray = 0; // Read pointer gray

// Synchronized pointers
reg [PTR_WIDTH:0] wptr_gray_sync1 = 0;
reg [PTR_WIDTH:0] wptr_gray_sync2 = 0;
reg [PTR_WIDTH:0] rptr_gray_sync1 = 0;
reg [PTR_WIDTH:0] rptr_gray_sync2 = 0;

// Dual-port RAM
reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

// Binary to Gray code conversion
function [PTR_WIDTH:0] bin_to_gray;
    input [PTR_WIDTH:0] bin;
    begin
        bin_to_gray = bin ^ (bin >> 1);
    end
endfunction

// Gray to Binary conversion
function [PTR_WIDTH:0] gray_to_bin;
    input [PTR_WIDTH:0] gray;
    reg [PTR_WIDTH:0] bin;
    integer i;
    begin
        bin = gray;
        for (i = 1; i <= PTR_WIDTH; i = i + 1) begin
            bin = bin ^ (gray >> i);
        end
        gray_to_bin = bin;
    end
endfunction

// Write pointer logic
always @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
        wptr_bin <= 0;
        wptr_gray <= 0;
    end else if (winc && !wfull) begin
        wptr_bin <= wptr_bin + 1;
        wptr_gray <= bin_to_gray(wptr_bin + 1);
    end
end

// Read pointer logic
always @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
        rptr_bin <= 0;
        rptr_gray <= 0;
    end else if (rinc && !rempty) begin
        rptr_bin <= rptr_bin + 1;
        rptr_gray <= bin_to_gray(rptr_bin + 1);
    end
end

// Synchronize write pointer to read clock domain
always @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
        wptr_gray_sync1 <= 0;
        wptr_gray_sync2 <= 0;
    end else begin
        wptr_gray_sync1 <= wptr_gray;
        wptr_gray_sync2 <= wptr_gray_sync1;
    end
end

// Synchronize read pointer to write clock domain
always @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
        rptr_gray_sync1 <= 0;
        rptr_gray_sync2 <= 0;
    end else begin
        rptr_gray_sync1 <= rptr_gray;
        rptr_gray_sync2 <= rptr_gray_sync1;
    end
end

// Write to memory
always @(posedge wclk) begin
    if (winc && !wfull) begin
        mem[wptr_bin[PTR_WIDTH-1:0]] <= wdata;
    end
end

// Read from memory
assign rdata = mem[rptr_bin[PTR_WIDTH-1:0]];

// Full flag: MSB different and rest same
assign wfull = (wptr_gray == {~rptr_gray_sync2[PTR_WIDTH], rptr_gray_sync2[PTR_WIDTH-1:0]});

// Empty flag: pointers equal
assign rempty = (rptr_gray == wptr_gray_sync2);

endmodule