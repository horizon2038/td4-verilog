module board
(
    input logic clk,

    input logic switch_1,
    input logic switch_2,
    input logic switch_3,
    input logic switch_4,
    input logic switch_5, // reset

    output logic led_1,
    output logic led_2,
    output logic led_3,
    output logic led_4
);

logic[3:0] port_in;
logic[3:0] port_out;

always_comb
begin
    port_in = 4'b0000;
    port_in[0] = switch_1;
    port_in[1] = switch_2;
    port_in[2] = switch_3;
    port_in[3] = switch_4;
end

always_comb
begin
    led_1 = port_out[0];
    led_2 = port_out[1];
    led_3 = port_out[2];
    led_4 = port_out[3];
end

// clock enable
localparam int unsigned CLK_HZ = 50_000_000;
localparam int unsigned TARGET_HZ = 10;
localparam int unsigned DIVIDER = CLK_HZ / TARGET_HZ;

logic [$clog2(DIVIDER)-1:0] enable_counter;
logic cpu_enable;

always_ff @(posedge clk)
begin
    if (enable_counter == DIVIDER - 1)
    begin
        enable_counter <= 0;
        cpu_enable <= 1'b1;
    end
    else
    begin
        enable_counter <= enable_counter + 1;
        cpu_enable <= 1'b0;
    end
end

// instruction fetch

logic [3:0] program_counter;
logic [7:0] instruction;

instruction_memory #(
    .DEPTH_WORDS(16),
    .INIT_HEX_FILE("program_io.hex")
) instr_mem
(
    .address(program_counter),
    .data(instruction)
);

// cpu core

logic [3:0] register_a;
logic [3:0] register_b;
logic register_carry;

td4 cpu_core
(
    .clk(clk),
    .rst(switch_5),
    .clk_enable(cpu_enable),
    .instruction(instruction),
    .program_counter(program_counter),
    .port_in(port_in),
    .port_out(port_out),
    .register_a(register_a),
    .register_b(register_b),
    .register_carry(register_carry)
);

endmodule
