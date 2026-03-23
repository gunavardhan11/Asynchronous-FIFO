`timescale 1ns / 1ps

module async_fifo_tb;

// Parameters
parameter DATA_WIDTH = 8;
parameter DEPTH = 16;

// Testbench signals
reg wclk = 0;
reg rclk = 0;
reg wrst_n = 0;
reg rrst_n = 0;
reg [DATA_WIDTH-1:0] wdata = 0;
reg winc = 0;
reg rinc = 0;
wire [DATA_WIDTH-1:0] rdata;
wire wfull;
wire rempty;

// Instantiate the FIFO
async_fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
) dut (
    .wclk(wclk),
    .rclk(rclk),
    .wrst_n(wrst_n),
    .rrst_n(rrst_n),
    .wdata(wdata),
    .winc(winc),
    .rinc(rinc),
    .rdata(rdata),
    .wfull(wfull),
    .rempty(rempty)
);

// Clock generation
always #5 wclk = ~wclk;  // 100 MHz write clock
always #7 rclk = ~rclk;  // ~71 MHz read clock

// Test sequence
initial begin
    // Reset
    wrst_n = 0;
    rrst_n = 0;
    #20;
    wrst_n = 1;
    rrst_n = 1;
    #20;

    // Write some data
    winc = 1;
    wdata = 8'hAA;
    #10;
    wdata = 8'hBB;
    #10;
    wdata = 8'hCC;
    #10;
    winc = 0;

    // Wait a bit
    #50;

    // Read data
    rinc = 1;
    #14;  // Read clock period
    #14;
    #14;
    rinc = 0;

    // Finish simulation
    #100;
    $finish;
end

// Monitor
initial begin
    $monitor("Time: %t, wfull: %b, rempty: %b, wdata: %h, rdata: %h", $time, wfull, rempty, wdata, rdata);
end

endmodule