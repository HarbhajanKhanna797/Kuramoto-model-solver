module parallel_solver #(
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
    output reg [N*32-1:0] initial_phases,
    output reg [N*32-1:0] final_phases,
    output all_converge_out,
    output done
);

    wire all_nodes_done, all_converge;
    wire increase_counter, reset_counter;
    wire update_en;

    wire [N*32-1:0] all_phases_current;

    controller cp (
        .clk(clk),
        .reset(reset),
        .start(start),
        .all_nodes_done(all_nodes_done),
        .all_converge(all_converge),
        .increase_counter(increase_counter),
        .reset_counter(reset_counter),
        .update_en(update_en),
        .done(done)
    );

    datapath #(
        .N(N),
        .WIDTH(WIDTH),
        .GRAPH_MATRIX(GRAPH_MATRIX),
        .K_SHIL(K_SHIL),
        .DELTA_t(DELTA_t),
        .Q_EPSILON(Q_EPSILON)
    ) dp (
        .clk(clk),
        .reset(reset),
        .start(start),
        .increase_counter(increase_counter),
        .reset_counter(reset_counter),
        .update_en(update_en),
        .all_nodes_done(all_nodes_done),
        .all_converge(all_converge),
        .all_phases_out(all_phases_current)
    );

    reg start_dly;
    always @(posedge clk or posedge reset) begin
        if (reset)
            start_dly <= 1'b0;
        else
            start_dly <= start;
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            initial_phases <= 0;
            final_phases <= 0;
        end else begin
            if (start_dly)
                initial_phases <= all_phases_current;
            if ((all_converge && ~done) || done)
                final_phases <= all_phases_current; 
        end
    end

    assign all_converge_out = all_converge;
    
endmodule