module board
(
    input logic clk,

    input logic switch_1,
    input logic switch_2,

    output logic led_ready,
    output logic led_done
);

logic[3:0] port_in;
logic[3:0] port_out;

always_comb
begin
    port_in = 4'b0000;
    port_in[0] = switch_1;
    port_in[1] = switch_2;
end

always_comb
begin
    led_ready = port_out[0];
    led_done  = port_out[1];
end

// instruction fetch

logic [3:0] program_counter;
logic [7:0] instruction;

instruction_memory #(
    .DEPTH_WORDS(16),
    .INIT_HEX_FILE("program.hex")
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
    .rst(1'b1),
    .instruction(instruction),
    .program_counter(program_counter),
    .port_in(port_in),
    .port_out(port_out),
    .register_a(register_a),
    .register_b(register_b),
    .register_carry(register_carry)
);

endmodule