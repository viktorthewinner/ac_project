module instr_dcd (
    input clk,
    input rst_n,
    input byte_sync,
    input[7:0] data_in,
    output reg data_out,
    output reg read,
    output reg write,
    output reg[5:0] addr,
    input[7:0] data_read,
    output reg[7:0] data_write
);

localparam IDLE = 2'd0;
localparam WAIT_DATA = 2'd1;

reg[1:0] state, next_state;
reg[7:0] setup_byte;
reg write_pulse;
reg read_pulse;

always @(*) begin
    next_state = state;
    read_pulse = 1'b0;
    write_pulse = 1'b0;
    addr = setup_byte[5:0];
    data_write = 8'h00;
    data_out = data_read;

    case (state)
        IDLE: begin
            if (byte_sync) begin
                if (data_in[7] == 1'b1) begin
                    next_state = WAIT_DATA;
                end else begin
                    read_pulse = 1'b1;
                    next_state = IDLE;
                end
            end
        end
        WAIT_DATA: begin
            if (byte_sync) begin
                write_pulse = 1'b1;
                data_write = data_in;
                next_state = IDLE;
            end
        end
        default: next_state = IDLE;
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        read <= 1'b0;
        write <= 1'b0;
        setup_byte <= 8'h00;
    end else begin
        state <= next_state;
        read <= read_pulse;
        write <= write_pulse;

        if (state == IDLE && byte_sync) begin
            setup_byte <= data_in;
        end
    end
end

endmodule
