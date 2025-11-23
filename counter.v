module counter (
    input clk,
    input rst_n,
    output reg[15:0] count_val,
    input[15:0] period,
    input en,
    input count_reset,
    input upnotdown,
    input[7:0] prescale
);

reg[7:0] prescale_counter;
wire prescale_limit_reached = (prescale_counter == ((1 << prescale) - 1));

always @(posedge clk or negedge rst_n) begin
    if (!rst_n || count_reset) begin
        prescale_counter <= 8'h00;
    end else if (en) begin
        if (prescale_limit_reached) begin
            prescale_counter <= 8'h00;
        end else begin
            prescale_counter <= prescale_counter + 8'h01;
        end
    end else begin
        prescale_counter <= 8'h00;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n || count_reset) begin
        count_val <= 16'h0000;
    end else if (en && prescale_limit_reached) begin
        if (upnotdown) begin
            if (count_val == period) begin
                count_val <= 16'h0000;
            end else begin
                count_val <= count_val + 16'h0001;
            end
        end else begin
            if (count_val == 16'h0000) begin
                count_val <= period;
            end else begin
                count_val <= count_val - 16'h0001;
            end
        end
    end
end

endmodule