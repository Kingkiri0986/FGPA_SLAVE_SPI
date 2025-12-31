/*
 * Testbench for FPGA SPI Slave
 * Simulates MCU behavior sending data via SPI
 */

`timescale 1ns/1ps

module tb_fpga_spi;

    // Clock and reset
    reg clk;
    reg rst_n;
    
    // SPI signals
    reg spi_sclk;
    reg spi_mosi;
    wire spi_miso;
    reg spi_cs_n;
    
    // LED output
    wire [7:0] led;
    
    // Instantiate FPGA design under test
    fpga_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .spi_sclk(spi_sclk),
        .spi_mosi(spi_mosi),
        .spi_miso(spi_miso),
        .spi_cs_n(spi_cs_n),
        .led(led)
    );
    
    // Generate 100MHz system clock (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // Generate 1MHz SPI clock (1000ns period)
    // Much slower than system clock, as in real systems
    initial begin
        spi_sclk = 0;
        forever #500 spi_sclk = ~spi_sclk;
    end
    
    // Task to send one byte via SPI
    task spi_send_byte;
        input [7:0] data;
        output [7:0] received;
        integer i;
        begin
            received = 8'h00;
            spi_cs_n = 0;  // Activate chip select
            #1000;         // Wait one SPI clock
            
            // Send 8 bits, MSB first
            for (i = 7; i >= 0; i = i - 1) begin
                @(negedge spi_sclk);  // Change data on falling edge
                spi_mosi = data[i];
                @(posedge spi_sclk);  // Sample MISO on rising edge
                received[i] = spi_miso;
            end
            
            #1000;
            spi_cs_n = 1;  // Deactivate chip select
            #2000;         // Gap between transactions
        end
    endtask
    
    // Test sequence
    reg [7:0] rx_byte;
    initial begin
        // Initialize signals
        rst_n = 0;
        spi_cs_n = 1;
        spi_mosi = 0;
        
        // Create VCD file for waveform viewing
        $dumpfile("fpga_spi.vcd");
        $dumpvars(0, tb_fpga_spi);
        
        // Apply reset
        #100;
        rst_n = 1;
        #100;
        
        $display("=== Starting SPI Communication Test ===");
        
        // Test 1: Send 0x55
        $display("\nTest 1: Sending 0x55");
        spi_send_byte(8'h55, rx_byte);
        $display("Sent: 0x55, Received: 0x%h (Expected: 0x00 on first transaction)", rx_byte);
        
        // Test 2: Send 0xAA, should receive 0x56 (0x55 + 1)
        $display("\nTest 2: Sending 0xAA");
        spi_send_byte(8'hAA, rx_byte);
        $display("Sent: 0xAA, Received: 0x%h (Expected: 0x56)", rx_byte);
        
        // Test 3: Send 0x10, should receive 0xAB (0xAA + 1)
        $display("\nTest 3: Sending 0x10");
        spi_send_byte(8'h10, rx_byte);
        $display("Sent: 0x10, Received: 0x%h (Expected: 0xAB)", rx_byte);
        
        // Test 4: Send 0xFF, should receive 0x11 (0x10 + 1)
        $display("\nTest 4: Sending 0xFF");
        spi_send_byte(8'hFF, rx_byte);
        $display("Sent: 0xFF, Received: 0x%h (Expected: 0x11)", rx_byte);
        
        // Test 5: Verify response to 0xFF, should receive 0x00 (0xFF + 1 with overflow)
        $display("\nTest 5: Sending 0x00");
        spi_send_byte(8'h00, rx_byte);
        $display("Sent: 0x00, Received: 0x%h (Expected: 0x00)", rx_byte);
        
        #5000;
        $display("\n=== Test Complete ===");
        $finish;
    end
    
    // Monitor for debugging
    initial begin
        $monitor("Time=%0t rst_n=%b cs_n=%b sclk=%b mosi=%b miso=%b led=%h", 
                 $time, rst_n, spi_cs_n, spi_sclk, spi_mosi, spi_miso, led);
    end

endmodule   