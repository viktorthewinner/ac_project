module regs (
    input clk,
    input rst_n,

    // decoder facing
    input read,
    input write,
    input [5:0] addr,
    output [7:0] data_read,
    input [7:0] data_write,

    // counter
    input [15:0] counter_val,
    output reg [15:0] period,
    output reg en,
    output reg count_reset,
    output reg upnotdown,
    output reg [7:0] prescale,

    // PWM
    output reg pwm_en,
    output reg [7:0] functions,
    output reg [15:0] compare1,
    output reg [15:0] compare2
);

    // Address map
    localparam PERIOD_L    = 6'h00;
    localparam PERIOD_H    = 6'h01;
    localparam EN_REG      = 6'h02;
    localparam COMP1_L     = 6'h03;
    localparam COMP1_H     = 6'h04;
    localparam COMP2_L     = 6'h05;
    localparam COMP2_H     = 6'h06;
    localparam CNT_RESET   = 6'h07;
    localparam CNT_VAL_L   = 6'h08;
    localparam CNT_VAL_H   = 6'h09;
    localparam PRESCALE_A  = 6'h0A;
    localparam UPNDOWN_A   = 6'h0B;
    localparam PWM_EN_A    = 6'h0C;
    localparam FUNC_A      = 6'h0D;

    // =========================
    // WRITE LOGIC
    // =========================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            period       <= 16'h0000;
            en           <= 1'b0;
            count_reset  <= 1'b0;
            upnotdown    <= 1'b0;
            prescale     <= 8'h00;
            pwm_en       <= 1'b0;
            functions    <= 8'h00;
            compare1     <= 16'h0000;
            compare2     <= 16'h0000;
        end else begin
            // default
            count_reset <= 1'b0;

            if (write) begin
                case (addr)

                    // -------------------------------
                    // PERIOD REGISTER
                    // -------------------------------
                    PERIOD_L: begin
                        period[7:0]  <= data_write;
                        period[15:8] <= 8'h00;   //  FIX: force MSB = 0
                    end

                    PERIOD_H: begin
                        period[15:8] <= data_write;
                    end

                    // -------------------------------
                    // COUNTER ENABLE
                    // -------------------------------
                    EN_REG: begin
                        en <= data_write[0];
                    end

                    // -------------------------------
                    // COMPARE1 REGISTER
                    // -------------------------------
                    COMP1_L: begin
                        compare1[7:0]  <= data_write;
                        compare1[15:8] <= 8'h00; //  FIX: force MSB = 0
                    end

                    COMP1_H: begin
                        compare1[15:8] <= data_write;
                    end

                    // -------------------------------
                    // COMPARE2 REGISTER
                    // -------------------------------
                    COMP2_L: begin
                        compare2[7:0]  <= data_write;
                        compare2[15:8] <= 8'h00; //  FIX: force MSB = 0
                    end

                    COMP2_H: begin
                        compare2[15:8] <= data_write;
                    end

                    // -------------------------------
                    // COUNTER RESET (pulse)
                    // -------------------------------
                    CNT_RESET: begin
                        count_reset <= 1'b1;
                    end

                    // -------------------------------
                    // PRESCALE
                    // -------------------------------
                    PRESCALE_A: begin
                        prescale <= data_write;
                    end

                    // -------------------------------
                    // UP / DOWN
                    // -------------------------------
                    UPNDOWN_A: begin
                        upnotdown <= data_write[0];
                    end

                    // -------------------------------
                    // PWM ENABLE
                    // -------------------------------
                    PWM_EN_A: begin
                        pwm_en <= data_write[0];
                    end

                    // -------------------------------
                    // PWM FUNCTION SELECT
                    // -------------------------------
                    FUNC_A: begin
                        functions <= data_write; // pwm_gen uses [1:0]
                    end

                    default: ;
                endcase
            end
        end
    end

    // =========================
    // READ LOGIC (COMBINATIONAL)
    // =========================
    assign data_read =
        (!read)               ? 8'h00 :
        (addr == PERIOD_L)    ? period[7:0] :
        (addr == PERIOD_H)    ? period[15:8] :
        (addr == EN_REG)      ? {7'b0, en} :
        (addr == COMP1_L)     ? compare1[7:0] :
        (addr == COMP1_H)     ? compare1[15:8] :
        (addr == COMP2_L)     ? compare2[7:0] :
        (addr == COMP2_H)     ? compare2[15:8] :
        (addr == CNT_VAL_L)   ? counter_val[7:0] :
        (addr == CNT_VAL_H)   ? counter_val[15:8] :
        (addr == PRESCALE_A) ? prescale :
        (addr == UPNDOWN_A)  ? {7'b0, upnotdown} :
        (addr == PWM_EN_A)   ? {7'b0, pwm_en} :
        (addr == FUNC_A)     ? functions :
        8'h00;

endmodule
