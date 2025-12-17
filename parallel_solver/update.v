module update #(
    parameter K_SHIL = 32'd67108864,
    parameter DELTA_t = 32'd524288, 
    parameter Q_EPSILON = 32'd5242
) (
    input [31:0] sum,
    input [31:0] self_phase,
    output [31:0] new_phase,
    output reg converged
);
    
    localparam Q_TWO_PI = 32'd843314856;
    localparam Q_PI = Q_TWO_PI >> 1;
    localparam Q_TWO = 32'd268435456;

    wire signed [31:0] angle = $signed(self_phase) << 1;
    wire signed [31:0] sine_2theta;

    sine self_sine (
        .angle(angle),
        .sine_theta(sine_2theta)
    );

    wire signed [63:0] prod_one = $signed(Q_TWO) * $signed(K_SHIL);
    wire signed [31:0] one_val = prod_one >> 27;
    wire signed [63:0] prod_shil = $signed(one_val) * $signed(sine_2theta);
    wire signed [31:0] shil_term = prod_shil >> 27;
    wire signed [31:0] dtheta_dt = $signed(sum) + $signed(shil_term);

    wire signed [63:0] prod_euler = $signed(DELTA_t) * $signed(dtheta_dt);
    wire signed [31:0] term_euler = prod_euler >> 27;

    wire signed [31:0] phase_unwrapped = $signed(self_phase) + $signed(term_euler);

    assign new_phase = (phase_unwrapped >= $signed(Q_TWO_PI)) ? (phase_unwrapped - Q_TWO_PI) :
                       (phase_unwrapped < 0)                  ? (phase_unwrapped + Q_TWO_PI) :
                       phase_unwrapped;

    reg signed [31:0] diff;
    reg signed [31:0] diff_wrapped_1;
    reg signed [31:0] diff_wrapped_2;
    reg signed [31:0] diff_wrapped;
    reg signed [31:0] abs_diff;

    always @(*) begin
        diff = $signed(new_phase) - $signed(self_phase);

        diff_wrapped_1 = (diff + Q_PI) % Q_TWO_PI;
        diff_wrapped_2 = ($signed(diff_wrapped_1) < 0) ? (diff_wrapped_1 + Q_TWO_PI) : diff_wrapped_1;
        diff_wrapped   = diff_wrapped_2 - Q_PI;
        
        abs_diff = ($signed(diff_wrapped) < 0) ? -diff_wrapped : diff_wrapped;

        converged = (abs_diff < Q_EPSILON);
    end

endmodule