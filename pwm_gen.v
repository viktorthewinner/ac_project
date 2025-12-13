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

localparam FUNCTION_ALIGN_LEFT           = 2'b00;
localparam FUNCTION_ALIGN_RIGHT          = 2'b01;
localparam FUNCTION_RANGE_BETWEEN_COMPARES = 2'b10;

wire[1:0] func_mode = functions[1:0];

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pwm_out <= 1'b0;
    end else if (!pwm_en) begin
    end else begin
        case (func_mode)
            FUNCTION_ALIGN_LEFT: begin
                if (count_val == 16'h0000)
                    pwm_out <= 1'b1;
                else if (count_val == compare1)
                    pwm_out <= 1'b0;
                else if (count_val == period)
                    pwm_out <= 1'b1;
            end
            
            FUNCTION_ALIGN_RIGHT: begin
                if (count_val == 16'h0000)
                    pwm_out <= 1'b0;
                else if (count_val == compare1)
                    pwm_out <= 1'b1;
                else if (count_val == period)
                    pwm_out <= 1'b0;
            end

            FUNCTION_RANGE_BETWEEN_COMPARES: begin
                if (count_val == 16'h0000)
                    pwm_out <= 1'b0;
                else if (count_val == compare1)
                    pwm_out <= 1'b1;
                else if (count_val == compare2)
                    pwm_out <= 1'b0;
                else if (count_val == period)
                    pwm_out <= 1'b0;
            end
            
            default: begin
                pwm_out <= 1'b0;
            end
        endcase
    end
end

endmodule