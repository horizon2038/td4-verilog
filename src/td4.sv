module td4
(
    input logic clk,
    input logic rst,
    input logic clk_enable,

    input logic [7:0] instruction,
    output logic [3:0] program_counter,

    input logic [3:0] port_in,
    output logic [3:0] port_out,

    output logic [3:0] register_a,
    output logic [3:0] register_b,
    output logic register_carry
);

    // opcodes
    localparam logic [3:0] OPCODE_ADD_A_IMM       = 4'b0000;
    localparam logic [3:0] OPCODE_MOV_A_B         = 4'b0001;
    localparam logic [3:0] OPCODE_IN_A            = 4'b0010;
    localparam logic [3:0] OPCODE_MOV_A_IMM       = 4'b0011;
    localparam logic [3:0] OPCODE_MOV_B_A         = 4'b0100;
    localparam logic [3:0] OPCODE_ADD_B_IMM       = 4'b0101;
    localparam logic [3:0] OPCODE_IN_B            = 4'b0110;
    localparam logic [3:0] OPCODE_MOV_B_IMM       = 4'b0111;
    localparam logic [3:0] OPCODE_OUT_B           = 4'b1001;
    localparam logic [3:0] OPCODE_OUT_IMM         = 4'b1011;
    localparam logic [3:0] OPCODE_JUMP_CARRY_ZERO = 4'b1110;
    localparam logic [3:0] OPCODE_JUMP            = 4'b1111;

    // decode
    logic [3:0] opcode;
    logic [3:0] imm;

    always_comb
    begin
        opcode = instruction[7:4];
        imm    = instruction[3:0];
    end

    // update state
    logic [3:0] next_register_a;
    logic [3:0] next_register_b;
    logic next_register_carry;

    logic [3:0] next_program_counter;
    logic [3:0] next_port_out;

    logic [4:0] sum;

    register_file regs
    (
        .clk(clk),
        .clk_enable(clk_enable),
        .rst(rst),
        .next_register_a(next_register_a),
        .next_register_b(next_register_b),
        .next_register_carry(next_register_carry),
        .register_a(register_a),
        .register_b(register_b),
        .register_carry(register_carry)
    );

    // combinational logic
    always_comb
    begin
        next_register_a      = register_a;
        next_register_b      = register_b;
        next_register_carry  = register_carry;

        next_program_counter = program_counter + 4'b0001;
        next_port_out        = port_out;

        sum = 5'b00000;

        unique case (opcode)
            OPCODE_ADD_A_IMM:
            begin
                sum = register_a + imm;
                next_register_a     = sum[3:0];
                next_register_carry = sum[4];
            end

            OPCODE_MOV_A_B:
            begin
                next_register_a = register_b;
            end

            OPCODE_IN_A:
            begin
                next_register_a = port_in;
            end

            OPCODE_MOV_A_IMM:
            begin
                next_register_a = imm;
            end

            OPCODE_MOV_B_A:
            begin
                next_register_b = register_a;
            end

            OPCODE_ADD_B_IMM:
            begin
                sum = register_b + imm;
                next_register_b     = sum[3:0];
                next_register_carry = sum[4];
            end

            OPCODE_IN_B:
            begin
                next_register_b = port_in;
            end

            OPCODE_MOV_B_IMM:
            begin
                next_register_b = imm;
            end

            OPCODE_OUT_B:
            begin
                next_port_out = register_b;
            end

            OPCODE_OUT_IMM:
            begin
                next_port_out = imm;
            end

            OPCODE_JUMP_CARRY_ZERO:
            begin
                if (register_carry == 1'b0) begin
                    next_program_counter = imm;
                end
            end

            OPCODE_JUMP:
            begin
                next_program_counter = imm;
            end

            default:
            begin
                // NOP
            end
        endcase
    end

    // sequential state
    always_ff @(posedge clk, negedge rst)
    begin
        if (!rst) begin
            program_counter <= 4'b0000;
            port_out        <= 4'b0000;
        end
        else begin
            if (clk_enable)
            begin
                program_counter <= next_program_counter;
                port_out        <= next_port_out;
            end
        end
    end
endmodule

