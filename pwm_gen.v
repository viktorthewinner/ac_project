module pwm_gen (
    input clk,
    input rst_n,
    input pwm_en,
    input[15:0] period,
    input[7:0] functions,
    input[15:0] compare1,
    input[15:0] compare2,
    input[15:0] count_val,
    output reg pwm_out
);

wire align_left  = (functions[1] == 1'b0) && (functions[0] == 1'b0);
wire align_right = (functions[1] == 1'b0) && (functions[0] == 1'b1);
wire unaligned   = (functions[1] == 1'b1);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pwm_out <= 1'b0;
    end else if (!pwm_en) begin
    end else begin
        if (align_left) begin
            if (count_val == 16'h0000)
                pwm_out <= 1'b1;
            else if (count_val == compare1)
                pwm_out <= 1'b0;
            else if (count_val == period)
                pwm_out <= 1'b1;

        end else if (align_right) begin
            if (count_val == 16'h0000)
                pwm_out <= 1'b0;
            else if (count_val == compare1)
                pwm_out <= 1'b1;
            else if (count_val == period)
                pwm_out <= 1'b0;

        end else if (unaligned) begin
            if (count_val == 16'h0000)
                pwm_out <= 1'b0;
            else if (count_val == compare1)
                pwm_out <= 1'b1;
            else if (count_val == compare2)
                pwm_out <= 1'b0;
            else if (count_val == period)
                pwm_out <= 1'b0;

        end else begin
            pwm_out <= 1'b0;
        end
    end
end

endmodule