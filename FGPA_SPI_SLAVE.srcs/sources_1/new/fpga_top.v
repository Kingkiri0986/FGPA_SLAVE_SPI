/*
 * Top-level FPGA module
 * Receives commands from MCU and sends responses
 * Example: Echo received data + 1
 */

module fpga_top (
    input wire clk,           // 100MHz system clock
    input wire rst_n,         // Reset button (active low)
    
    // SPI interface
    input wire spi_sclk,
    input wire spi_mosi,
    output wire spi_miso,
    input wire spi_cs_n,
    
    // Debug LEDs (optional, for hardware)
    output reg [7:0] led
);

    // Internal signals
    wire [7:0] rx_data;
    wire rx_valid;
    reg [7:0] tx_data;
    reg tx_load;
    
    // Instantiate SPI slave
    spi_slave spi_inst (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(spi_sclk),
        .mosi(spi_mosi),
        .miso(spi_miso),
        .cs_n(spi_cs_n),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .tx_data(tx_data),
        .tx_load(tx_load)
    );
    
    // Response logic: Process received data
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_data <= 8'h00;
            tx_load <= 1'b0;
            led <= 8'h00;
        end else begin
            tx_load <= 1'b0;  // Pulse signal
            
            if (rx_valid) begin
                // When we receive data, prepare response
                // Example: Echo back the received value + 1
                tx_data <= rx_data + 8'h01;
                tx_load <= 1'b1;
                
                // Update LEDs with received data (for debugging)
                led <= rx_data;
            end
        end
    end

endmodule