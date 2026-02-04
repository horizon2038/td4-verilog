module register_file
(
    input logic clk,
    input logic rst,
    input logic clk_enable,

    // update signals
    input logic [3:0] next_register_a,
    input logic [3:0] next_register_b,
    input logic next_register_carry,

    output logic [3:0] register_a,
    output logic [3:0] register_b,
    output logic register_carry
);

    always_ff @(posedge clk, negedge rst)
    begin
        if (!rst) begin
            register_a <= 4'b0000;
            register_b <= 4'b0000;
            register_carry <= 1'b0;
        end
        else begin
            if (clk_enable)
            begin
                // update registers
                register_a <= next_register_a;
                register_b <= next_register_b;
                register_carry <= next_register_carry;
            end
        end
    end
endmodule
