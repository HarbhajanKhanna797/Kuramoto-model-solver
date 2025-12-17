module datapath #(
    parameter N = 4,
    parameter WIDTH = $clog2(N),
    parameter [N*N-1:0] GRAPH_MATRIX = 16'hEDB7,
    parameter K_SHIL = 32'd67108864,
    parameter DELTA_t = 32'd524288,
    parameter Q_EPSILON = 32'd5242
) (
    input clk,
    input reset,
    input start,
    input increase_counter,
    input reset_counter,
    input update_en,
    output all_nodes_done,
    output all_converge,
    output [N*32-1:0] all_phases_out
);

    wire [WIDTH-1:0] count;
    wire [N*32-1:0] all_phases;
    wire [31:0] bus_data;
    wire [N-1:0] self_converge;

    counter #(
        .N(N),
        .WIDTH(WIDTH)
    ) index_counter (
        .clk(clk),
        .reset(reset),
        .increase_counter(increase_counter),
        .reset_counter(reset_counter),
        .count(count)
    );

    assign bus_data = all_phases[(count * 32) +: 32];

    genvar i;
    generate
    for (i = 0; i < N; i = i + 1) begin : nodes
        node #(
            .N(N),
            .WIDTH(WIDTH),
            .K_ROW(GRAPH_MATRIX[(i * N) +: N]),
            .K_SHIL(K_SHIL),
            .DELTA_t(DELTA_t),
            .Q_EPSILON(Q_EPSILON)
        ) oscillator (
            .clk(clk),
            .reset(reset),
            .start(start),
            .reset_sum(reset_counter),
            .accumulate(increase_counter),
            .update_en(update_en),
            .bus_index(count),
            .bus_data(bus_data),
            .index(i),
            .current_phase(all_phases[(i * 32) +: 32]),
            .self_converge(self_converge[i])
        );   
        end 
    endgenerate

    assign all_nodes_done = (count == N - 1);
    assign all_converge = &self_converge;
    assign all_phases_out = all_phases;

endmodule