module counter ( 
    input clk,
    input rst_n,
    output reg [15:0] count_val,
    input [15:0] period,
    input en,
    input count_reset,
    input upnotdown,
    input [7:0] prescale
);

reg [7:0] prescale_cnt;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        count_val   <= 16'h0000;
        prescale_cnt <= 0;
    end 
    else if (count_reset) begin
        count_val   <= 16'h0000;
        prescale_cnt <= 0;
    end
    else if (en) begin
        // prescaler logic
        if (prescale_cnt == prescale) begin
            prescale_cnt <= 0;

            // increment / decrement
            if (upnotdown == 1'b1)
                count_val <= (count_val == period) ? 0 : count_val + 1;
            else
                count_val <= (count_val == 0) ? period : count_val - 1;

        end else begin
            prescale_cnt <= prescale_cnt + 1;
        end
    end
end

endmodule
