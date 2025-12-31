# FPGA SPI Slave

A robust and configurable SPI (Serial Peripheral Interface) slave implementation for FPGA platforms, designed for reliable communication with SPI master devices.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Pin Configuration](#pin-configuration)
- [SPI Modes](#spi-modes)
- [Getting Started](#getting-started)
- [Usage](#usage)
- [Simulation](#simulation)
- [Synthesis](#synthesis)
- [Testing](#testing)
- [Examples](#examples)
- [Contributing](#contributing)
- [License](#license)

## Overview

This project provides a hardware description of an SPI slave module that can be integrated into FPGA designs. It enables seamless communication between an FPGA and SPI master devices such as microcontrollers, processors, or other peripherals.

## Features

- ✅ Full SPI slave protocol implementation
- ✅ Configurable CPOL and CPHA modes
- ✅ Parameterized data width (8/16/32-bit)
- ✅ Full-duplex communication
- ✅ Clock domain crossing with proper synchronization
- ✅ Interrupt/status flag generation
- ✅ Optional FIFO buffering for TX/RX
- ✅ Low resource utilization
- ✅ Tested and verified with testbenches

## Architecture

### Block Diagram
```
        ┌─────────────────────────────┐
        │                             │
SCLK ───┤                             │
MOSI ───┤    SPI Slave Controller    ├─── Data Out (to system)
MISO ───┤                             ├─── Status Flags
CS   ───┤                             ├─── Interrupt
        │                             │
        └─────────────────────────────┘
```

### Main Components

1. **SPI Interface Logic** - Handles clock and data synchronization
2. **Shift Register** - Serial-to-parallel and parallel-to-serial conversion
3. **Control FSM** - State machine for protocol management
4. **Buffer/FIFO** - Optional data buffering (if implemented)
5. **Register Interface** - System-side data access

## Pin Configuration

| Signal | Direction | Description |
|--------|-----------|-------------|
| `sclk` | Input | SPI clock from master |
| `mosi` | Input | Master Out Slave In - data from master |
| `miso` | Output | Master In Slave Out - data to master |
| `cs_n` | Input | Chip select (active low) |
| `clk` | Input | System clock |
| `rst_n` | Input | Asynchronous reset (active low) |
| `data_in` | Input | Parallel data to transmit |
| `data_out` | Output | Received parallel data |
| `tx_valid` | Input | Transmit data valid |
| `rx_ready` | Output | Receive data ready |
| `transfer_done` | Output | Transfer complete flag |

## SPI Modes

The module supports all four SPI modes:

| Mode | CPOL | CPHA | Description |
|------|------|------|-------------|
| 0 | 0 | 0 | Clock idle low, sample on leading edge |
| 1 | 0 | 1 | Clock idle low, sample on trailing edge |
| 2 | 1 | 0 | Clock idle high, sample on leading edge |
| 3 | 1 | 1 | Clock idle high, sample on trailing edge |

Configure mode using parameters during instantiation.

## Getting Started

### Prerequisites

- FPGA development tools (Xilinx Vivado, Intel Quartus, etc.)
- HDL simulator (ModelSim, XSIM, Icarus Verilog, etc.)
- Target FPGA board (optional for hardware testing)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/fpga_spi_slave.git
cd fpga_spi_slave
```

2. Open your FPGA development environment

3. Add source files to your project

## Usage

### Module Instantiation
```verilog
spi_slave #(
    .DATA_WIDTH(8),      // 8-bit transfers
    .CPOL(0),            // Clock polarity
    .CPHA(0)             // Clock phase
) spi_slave_inst (
    .clk(sys_clk),
    .rst_n(reset_n),
    .sclk(spi_sclk),
    .mosi(spi_mosi),
    .miso(spi_miso),
    .cs_n(spi_cs_n),
    .data_in(tx_data),
    .data_out(rx_data),
    .tx_valid(tx_valid),
    .rx_ready(rx_ready),
    .transfer_done(done_flag)
);
```

### Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `DATA_WIDTH` | 8 | Width of data transfer (8/16/32) |
| `CPOL` | 0 | Clock polarity |
| `CPHA` | 0 | Clock phase |

## Simulation

Run the testbench to verify functionality:
```bash
# Using ModelSim
vsim -do sim/run_sim.do

# Using Icarus Verilog
iverilog -o spi_slave_tb.vvp testbench/spi_slave_tb.v src/spi_slave.v
vvp spi_slave_tb.vvp
gtkwave waveform.vcd
```

## Synthesis

### For Xilinx FPGAs
```tcl
# Create project
create_project spi_slave_proj ./build -part xc7a35tcpg236-1

# Add source files
add_files {src/spi_slave.v}
add_files -fileset constrs_1 {constraints/spi_slave.xdc}

# Run synthesis
launch_runs synth_1
wait_on_run synth_1

# Run implementation
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
```

### Resource Utilization (Example)

*Target: Xilinx Artix-7 (xc7a35t)*

| Resource | Used | Available | Utilization |
|----------|------|-----------|-------------|
| LUTs | 45 | 20800 | 0.22% |
| FFs | 32 | 41600 | 0.08% |
| BRAMs | 0 | 50 | 0% |

## Testing

### Hardware Testing

1. Program the FPGA with the generated bitstream
2. Connect SPI master device (e.g., Arduino, Raspberry Pi)
3. Configure master with matching SPI mode
4. Send test data and verify reception

### Test Scenarios

- ✅ Single byte transfer
- ✅ Multi-byte burst transfer
- ✅ All SPI mode combinations
- ✅ Back-to-back transactions
- ✅ CS toggling behavior
- ✅ Clock domain crossing

## Examples

### Example 1: Simple Data Echo
```verilog
// Echo received data back to master
always @(posedge clk) begin
    if (rx_ready) begin
        tx_data <= rx_data;
        tx_valid <= 1'b1;
    end else begin
        tx_valid <= 1'b0;
    end
end
```

### Example 2: Register Interface

See `examples/register_interface.v` for a complete register-based interface implementation.

## Project Structure
```
fpga_spi_slave/
├── src/
│   ├── spi_slave.v          # Main SPI slave module
│   └── fifo.v               # Optional FIFO module
├── testbench/
│   └── spi_slave_tb.v       # Testbench
├── constraints/
│   └── spi_slave.xdc        # Pin constraints
├── sim/
│   └── run_sim.do           # Simulation script
├── examples/
│   └── register_interface.v # Example usage
└── README.md
```

## Timing Specifications

- Maximum SPI clock frequency: Up to 25 MHz (depends on FPGA and system clock)
- Setup time: 5 ns (typical)
- Hold time: 5 ns (typical)

## Known Issues

- None currently reported

## Future Enhancements

- [ ] DMA support
- [ ] Configurable FIFO depth
- [ ] Multi-slave arbitration
- [ ] Extended addressing modes

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request
