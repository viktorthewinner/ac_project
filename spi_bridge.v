module spi_bridge (
    input clk,
    input rst_n,
    input sclk,
    input cs_n,
    input mosi,
    output reg miso,
    output reg byte_sync,
    output reg[7:0] data_in,
    input[7:0] data_out
);

reg[2:0] bit_counter;
reg[7:0] data_out_reg;
reg[7:0] data_in_next;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        bit_counter <= 3'd0;
        data_in <= 8'h00;
        data_out_reg <= 8'h00;
        byte_sync <= 1'b0;
    end else if (cs_n == 1'b0) begin
        byte_sync <= 1'b0;
        
        data_in_next <= {data_in_next[6:0], mosi}; 

        data_out_reg <= {data_out_reg[6:0], 1'b0};

        if (bit_counter == 3'd7) begin
            bit_counter <= 3'd0;
            data_in <= data_in_next;
            data_out_reg <= data_out;
            byte_sync <= 1'b1;
        end else begin
            bit_counter <= bit_counter + 3'd1;
        end
    end else begin
        bit_counter <= 3'd0;
        byte_sync <= 1'b0;
    end
end

assign miso = data_out_reg[7]; 

endmodule
