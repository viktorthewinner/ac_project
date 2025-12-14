module spi_bridge (
    // peripheral clock signals (nu îl mai folosim pentru SPI)
    input clk,
    input rst_n,

    // SPI master facing signals
    input sclk,
    input cs_n,
    input mosi,
    output reg miso,

    // internal facing
    output reg byte_sync,
    output reg [7:0] data_in,
    input      [7:0] data_out
);

    reg [7:0] shifter_in;
    reg [7:0] shifter_out;
    reg [2:0] bit_cnt;

    // === INPUT SHIFT (sample MOSI on rising edge) ===
    always @(posedge sclk or posedge cs_n or negedge rst_n) begin
        if (!rst_n) begin
            shifter_in <= 8'h00;
            data_in    <= 8'h00;
            bit_cnt    <= 3'd0;
            byte_sync  <= 1'b0;
        end else if (cs_n) begin
            bit_cnt   <= 3'd0;
            byte_sync <= 1'b0;
        end else begin
            shifter_in <= {shifter_in[6:0], mosi};

            if (bit_cnt == 3'd7) begin
                data_in   <= {shifter_in[6:0], mosi};
                byte_sync <= 1'b1;      // pulse (în sclk domain)
                bit_cnt   <= 3'd0;
            end else begin
                byte_sync <= 1'b0;
                bit_cnt   <= bit_cnt + 1'b1;
            end
        end
    end

    // === OUTPUT SHIFT (update MISO on falling edge) ===
    always @(negedge sclk or posedge cs_n or negedge rst_n) begin
        if (!rst_n) begin
            shifter_out <= 8'h00;
            miso        <= 1'b0;
        end else if (cs_n) begin
            shifter_out <= data_out;   // preload next byte when CS goes high
            miso        <= data_out[7];
        end else begin
            miso        <= shifter_out[7];
            shifter_out <= {shifter_out[6:0], 1'b0};
        end
    end

endmodule
