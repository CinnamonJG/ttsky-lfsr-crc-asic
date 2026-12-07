module lfsr (
    input wire clk,
    input wire rst_n,
    output reg [7:0] q
);

    wire feedback;
    assign feedback = q[7]^q[5]^q[4]^q[3];

    always @(posedge clk) begin


        if (!rst_n) begin
            q <= 8'b00000001;
        end


        else begin
            q <= {q[6:0], feedback};
        end
    end

endmodule