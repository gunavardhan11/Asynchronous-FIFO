# Asynchronous FIFO Implementation

## Overview

This project implements an Asynchronous FIFO (First-In-First-Out) buffer in Verilog, designed to transfer data between two clock domains with different frequencies. Asynchronous FIFOs are crucial in digital design for safe data transfer across clock domain boundaries, preventing metastability issues.

## Key Features

- **Dual Clock Domains**: Supports independent write and read clocks
- **Gray Code Pointers**: Uses Gray code for pointer synchronization to avoid metastability
- **Full/Empty Flags**: Provides reliable full and empty status flags
- **Configurable**: Parameterizable data width and depth (depth must be power of 2)
- **Dual-Port Memory**: Internal memory array for data storage

## Architecture

### Components

1. **Dual-Port RAM**: Stores the FIFO data
2. **Write Pointer Logic**: Manages write operations in write clock domain
3. **Read Pointer Logic**: Manages read operations in read clock domain
4. **Synchronization Logic**: Two-stage synchronizers for cross-domain signals
5. **Flag Generation**: Logic to generate full and empty flags

### Parameters

- `DATA_WIDTH`: Width of data bus (default: 8 bits)
- `DEPTH`: Number of entries in FIFO (default: 16, must be power of 2)

### Ports

#### Inputs
- `wclk`: Write clock
- `rclk`: Read clock
- `wrst_n`: Write reset (active low)
- `rrst_n`: Read reset (active low)
- `wdata`: Write data input
- `winc`: Write increment signal
- `rinc`: Read increment signal

#### Outputs
- `rdata`: Read data output
- `wfull`: Write full flag
- `rempty`: Read empty flag

## Implementation Details

### Gray Code Usage

Gray code is used for pointer representation because it changes only one bit at a time, reducing the probability of metastability during synchronization. The implementation includes:

- `bin_to_gray()`: Converts binary to Gray code
- `gray_to_bin()`: Converts Gray code back to binary

### Pointer Synchronization

Pointers are synchronized across clock domains using two-stage flip-flop synchronizers:

- Write pointer synchronized to read domain for empty flag generation
- Read pointer synchronized to write domain for full flag generation

### Flag Logic

#### Full Flag
The FIFO is considered full when the write pointer (in Gray code) equals the synchronized read pointer with the MSB inverted:

```
wfull = (wptr_gray == {~rptr_gray_sync2[PTR_WIDTH], rptr_gray_sync2[PTR_WIDTH-1:0]})
```

#### Empty Flag
The FIFO is empty when the read pointer equals the synchronized write pointer:

```
rempty = (rptr_gray == wptr_gray_sync2)
```

### Memory Operations

- **Write**: Data is written to memory when `winc` is asserted and FIFO is not full
- **Read**: Data is read from memory asynchronously, but pointer only increments when `rinc` is asserted and FIFO is not empty

## Usage

### Instantiation

```verilog
async_fifo #(
    .DATA_WIDTH(16),
    .DEPTH(32)
) my_fifo (
    .wclk(write_clock),
    .rclk(read_clock),
    .wrst_n(write_reset_n),
    .rrst_n(read_reset_n),
    .wdata(write_data),
    .winc(write_enable),
    .rinc(read_enable),
    .rdata(read_data),
    .wfull(full_flag),
    .rempty(empty_flag)
);
```

### Operation

1. Assert resets (`wrst_n` and `rrst_n`) to initialize the FIFO
2. Write data by asserting `winc` when `wfull` is low
3. Read data by asserting `rinc` when `rempty` is low
4. Monitor `wfull` and `rempty` flags to prevent overflow/underflow

## Testbench

The included testbench (`async_fifo_tb.v`) demonstrates basic FIFO operation:

- Initializes the FIFO with reset
- Writes three data values
- Reads the data back
- Uses different clock frequencies to simulate asynchronous operation

### Running the Testbench

Use your preferred Verilog simulator (e.g., ModelSim, VCS, or Icarus Verilog):

```bash
iverilog -o async_fifo_tb async_fifo.v async_fifo_tb.v
vvp async_fifo_tb
```

## Design Considerations

### Timing

- Ensure proper timing constraints for cross-domain paths
- Use multi-cycle or false paths for synchronized signals in STA

### Reset

- Both write and read domains have independent resets
- Ensure resets are properly synchronized if needed

### Depth

- Depth must be a power of 2 for efficient pointer wrapping
- Choose depth based on data rate differences and latency requirements

### Metastability

- Two-stage synchronizers provide basic metastability protection
- For higher reliability, consider adding more stages or using dedicated synchronizer cells

## Limitations

- No overflow/underflow protection beyond flags
- Assumes DEPTH is power of 2
- Basic implementation; may need modifications for specific ASIC/FPGA requirements

## References

- Clifford E. Cummings' paper on "Simulation and Synthesis Techniques for Asynchronous FIFO Design"
- FPGA/ASIC design best practices for clock domain crossing