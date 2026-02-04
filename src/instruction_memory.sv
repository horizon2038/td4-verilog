module instruction_memory #
(
    parameter int DEPTH_WORDS = 16,
    parameter string INIT_HEX_FILE = ""
)
(
    input logic [$clog2(DEPTH_WORDS)-1:0] address,
    output logic [7:0] data
);

    logic [7:0] memory_array [0:DEPTH_WORDS-1];

    initial
    begin
        if (INIT_HEX_FILE != "") begin
            $readmemh(INIT_HEX_FILE, memory_array);
        end
    end

    always_comb
    begin
        data = memory_array[address];
    end
endmodule
