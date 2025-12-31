
module spi_slave (
    // System signals
    input wire clk,           // FPGA system clock (e.g., 100MHz)
    input wire rst_n,         // Active-low reset
    
    // SPI interface signals
    input wire sclk,          // SPI clock from master (MCU)
    input wire mosi,          // Master Out Slave In - data from MCU
    output reg miso,          // Master In Slave Out - data to MCU
    input wire cs_n,          // Chip Select (active low)
    
    // Internal interface
    output reg [7:0] rx_data, // Received byte
    output reg rx_valid,      // High for one clock when byte received
    input wire [7:0] tx_data, // Byte to transmit
    input wire tx_load        // Load new transmit data
);

    // Internal registers
    reg [7:0] rx_shift_reg;   // Shift register for receiving
    reg [7:0] tx_shift_reg;   // Shift register for transmitting
    reg [2:0] bit_count;      // Count bits (0-7)
    
    // Edge detection for SCLK
    reg sclk_d1, sclk_d2;     // For detecting edges
    wire sclk_rising;
    wire sclk_falling;
    
    // Synchronize SCLK to system clock domain
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_d1 <= 1'b0;
            sclk_d2 <= 1'b0;
        end else begin
            sclk_d1 <= sclk;
            sclk_d2 <= sclk_d1;
        end
    end
    
    // Detect rising and falling edges of SCLK
    assign sclk_rising = sclk_d1 && !sclk_d2;
    assign sclk_falling = !sclk_d1 && sclk_d2;
    
    // Synchronize CS_N
    reg cs_n_d1, cs_n_d2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cs_n_d1 <= 1'b1;
            cs_n_d2 <= 1'b1;
        end else begin
            cs_n_d1 <= cs_n;
            cs_n_d2 <= cs_n_d1;
        end
    end
    
    wire cs_active = !cs_n_d2;
    wire cs_falling = !cs_n_d1 && cs_n_d2;  // CS activation edge
    
    // Main SPI logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_shift_reg <= 8'h00;
            tx_shift_reg <= 8'h00;
            bit_count <= 3'b000;
            rx_data <= 8'h00;
            rx_valid <= 1'b0;
            miso <= 1'b0;
        end else begin
            rx_valid <= 1'b0;  // Default: pulse for one clock
            
            // When CS goes low, prepare for new transaction
            if (cs_falling) begin
                bit_count <= 3'b000;
                tx_shift_reg <= tx_data;  // Load transmit data
            end
            
            if (cs_active) begin
                // On rising edge of SCLK: sample MOSI (receive data)
                if (sclk_rising) begin
                    rx_shift_reg <= {rx_shift_reg[6:0], mosi};
                    bit_count <= bit_count + 1;
                    
                    // If we received 8 bits, output the byte
                    if (bit_count == 3'b111) begin
                        rx_data <= {rx_shift_reg[6:0], mosi};
                        rx_valid <= 1'b1;
                    end
                end
                
                // On falling edge of SCLK: shift out MISO (transmit data)
                if (sclk_falling) begin
                    miso <= tx_shift_reg[7];
                    tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                end
            end else begin
                // CS is inactive
                miso <= 1'b0;
                bit_count <= 3'b000;
            end
            
            // Allow loading new TX data anytime
            if (tx_load && !cs_active) begin
                tx_shift_reg <= tx_data;
            end
        end
    end

endmodule