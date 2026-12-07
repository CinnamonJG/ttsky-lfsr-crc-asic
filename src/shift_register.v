module shift_register (
    input wire clk,
    input wire rst_n,
    input wire data_in,
    output reg [7:0] q
);

    always @(posedge clk) begin

        // TODO: Check if reset is asserted
        if (!rst_n) begin
            q <= 8'b00000000;
        end

        // TODO: Otherwise shift in data_in
        else begin
            q <= {q[6:0], data_in};
        end

    end

endmodule