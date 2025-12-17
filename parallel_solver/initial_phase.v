module initial_phase #(
    parameter N = 4,
    parameter WIDTH = $clog2(N)
) (
    input [WIDTH-1:0] index,
    output [31:0] init_phase
);
    
    localparam Q_TWO_PI = 32'd843314856;

    localparam Q_TWO_PI_OVER_N  = Q_TWO_PI / N;
    localparam Q_TWO_PI_OVER_10 = Q_TWO_PI / 10;

    assign init_phase = (Q_TWO_PI_OVER_N * index) + Q_TWO_PI_OVER_10;

endmodule