module instr_dcd (
    input clk,
    input rst_n,

    // from SPI bridge
    input byte_sync,
    input [7:0] data_in,
    output reg [7:0] data_out,

    // register interface
    output reg read,
    output reg write,
    output reg [5:0] addr,
    input  [7:0] data_read,
    output reg [7:0] data_write
);

    localparam IDLE      = 1'b0;
    localparam WAIT_DATA = 1'b1;

    reg state;
    reg is_write;
    reg [5:0] saved_addr;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            read       <= 1'b0;
            write      <= 1'b0;
            addr       <= 6'h00;
            data_write <= 8'h00;
            data_out   <= 8'h00;
            is_write   <= 1'b0;
            saved_addr <= 6'h00;
        end else begin
            // defaults
            read  <= 1'b0;
            write <= 1'b0;

            if (byte_sync) begin
                case (state)

                    // =====================
                    // FIRST BYTE (CMD)
                    // =====================
                    IDLE: begin
                        is_write   <= data_in[7];
                        saved_addr <= data_in[5:0];
                        addr       <= data_in[5:0];

                        if (data_in[7] == 1'b0) begin
                            // READ
                            read     <= 1'b1;
                            data_out <= data_read;
                        end else begin
                            // WRITE expect data byte
                            state <= WAIT_DATA;
                        end
                    end

                    // =====================
                    // SECOND BYTE (DATA)
                    // =====================
                    WAIT_DATA: begin
                        data_write <= data_in;
                        addr       <= saved_addr;
                        write      <= 1'b1;
                        state      <= IDLE;
                    end

                endcase
            end
        end
    end

endmodule
