`timescale 1ns/1ps

module shift_register_tb;

    reg clk;
    reg rst_n;
    reg data_in;

    wire [7:0] q;

shift_register dut (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(data_in),
    .q(q)
);

initial clk = 0;

always #5 clk = ~clk;

initial begin
    $dumpfile("/tmp/shift_register.vcd");
    $dumpvars(0, shift_register_tb);

    rst_n = 0;
    data_in = 0;

    #10;
    rst_n = 1;
    data_in = 1;

    #10;
    data_in = 0;

    #10;
    data_in = 1;
    
    #10;
    data_in = 1;

    #10;
    data_in = 0;

    #10;
    data_in = 0;        

    #10;
    data_in = 1;

    #10;
    data_in = 1;

    #10;
    if (q !== 8'b10110011) begin
        $fatal(1, "FAIL: Expected 10110011, got %b", q);
    end
    else begin
        $display("PASS: Shift register works correctly");
    end
    $finish;
end

endmodule