module node #(
    parameter N = 4,
    parameter WIDTH = $clog2(N),
    parameter K_ROW = 4'b0111,
    parameter K_SHIL = 32'd67108864,
    parameter DELTA_t = 32'd524288,
    parameter Q_EPSILON = 32'd5242
) (
    input clk,
    input reset,
    input start,
    input reset_sum,
    input accumulate,
    input update_en,
    input [WIDTH-1:0] bus_index,
    input [31:0] bus_data,
    input [WIDTH-1:0] index,
    output reg [31:0] current_phase,
    output self_converge
);
    
    wire [31:0] init_phase;
    wire[31:0] sum;
    wire [31:0] next_phase;

    initial_phase #(
        .N(N),
        .WIDTH(WIDTH)
    ) initial_phase_generator (
        .index(index),
        .init_phase(init_phase)
    );

    compute #(
        .N(N),
        .WIDTH(WIDTH),
        .K_ROW(K_ROW)
    ) compute_sum (
        .clk(clk),
        .reset(reset),
        .reset_sum(reset_sum),
        .accumulate(accumulate),
        .bus_index(bus_index),
        .self_index(index),
        .bus_data(bus_data),
        .self_phase(current_phase),
        .sum(sum)
    );

    update #(
        .K_SHIL(K_SHIL),
        .DELTA_t(DELTA_t),
        .Q_EPSILON(Q_EPSILON)
    ) update_phase (
        .sum(sum),
        .self_phase(current_phase),
        .new_phase(next_phase),
        .converged(self_converge)
    );

    always @(posedge clk or posedge reset) begin
        if (reset)
            current_phase <= 32'd0;
        else if (start)
            current_phase <= init_phase;
        else if (update_en)
            current_phase <= next_phase;
    end

endmodule