module compute #(
    parameter N = 4,
    parameter WIDTH = $clog2(N),
    parameter K_ROW = 4'b0111
) (
    input clk,
    input reset,
    input reset_sum,
    input accumulate,
    input [WIDTH-1:0] bus_index,
    input [WIDTH-1:0] self_index,
    input [31:0] bus_data,
    input [31:0] self_phase,
    output [31:0] sum
);
    wire signed [31:0] diff = bus_data - self_phase;
    wire signed [31:0] sine_theta;

    sine coupled_sin (
        .angle(diff),
        .sine_theta(sine_theta)
    );

    localparam Q_K_VAL = 32'd67108864;

    wire [31:0] K_ij_q527;
    wire signed [63:0] product;
    wire signed [31:0] term;
    reg signed [63:0] sum_internal;
    wire signed [63:0] next_sum_internal;

    wire K_bit = K_ROW[bus_index];
    assign K_ij_q527 = K_bit ? Q_K_VAL : 32'd0;

    assign product = $signed(K_ij_q527) * $signed(sine_theta);
    assign term    = product >> 27;

    assign next_sum_internal = (accumulate && (bus_index != self_index)) ? (sum_internal + $signed(term)) : 
                                                                           sum_internal;

    always @(posedge clk or posedge reset) begin
        if (reset)
            sum_internal <= 64'd0;
        else begin
            if (reset_sum)
                sum_internal <= 64'd0;
            else
                sum_internal <= next_sum_internal;
        end
    end

    assign sum = sum_internal[31:0];

endmodule