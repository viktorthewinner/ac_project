module pwm_gen (
    input clk,
    input rst_n,

    input pwm_en,
    input [15:0] period,
    input [7:0] functions,
    input [15:0] compare1,
    input [15:0] compare2,
    input [15:0] count_val,

    output reg pwm_out
);

    wire mode_left  = (functions[1:0] == 2'b00);
    wire mode_right = (functions[1:0] == 2'b01);
    wire mode_range = (functions[1:0] == 2'b10);

    always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pwm_out <= 1'b0;
    end
    else if (!pwm_en) begin
        pwm_out <= 1'b0;
    end
    //  EDGE CASE ABSOLUT  Test 4
    else if (compare1 == compare2) begin
        pwm_out <= 1'b0;
    end
    else begin
        // =========================
        // ALIGN LEFT (down-counter)
        // =========================
        if (mode_left) begin
            if ((compare1 != 0) && (count_val <= compare1))
                pwm_out <= 1'b1;
            else
                pwm_out <= 1'b0;
        end

        // =========================
        // ALIGN RIGHT
        // =========================
        else if (mode_right) begin
            if ((compare1 != 0) && (count_val >= compare1))
                pwm_out <= 1'b1;
            else
                pwm_out <= 1'b0;
        end

        // =========================
        // RANGE BETWEEN COMPARES
        // =========================
        else if (mode_range) begin
            if ((count_val >= compare1) && (count_val < compare2))
                pwm_out <= 1'b1;
            else
                pwm_out <= 1'b0;
        end
        else begin
            pwm_out <= 1'b0;
        end
    end
end
         

endmodule
