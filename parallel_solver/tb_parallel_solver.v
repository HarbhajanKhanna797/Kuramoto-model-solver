`timescale 1ns / 1ps

module tb_parallel_solver;
    localparam N = 4;
    localparam WIDTH = $clog2(N);
    localparam [N*N-1:0] GRAPH_MATRIX = 16'hEDB7;
    // localparam [N*N-1:0] GRAPH_MATRIX = 36'hA95A95A95;
    // localparam [N*N-1:0] GRAPH_MATRIX = 64'h92254A942952A449;
    localparam K_SHIL = 32'd67108864;
    localparam DELTA_t = 32'd524288;
    localparam Q_EPSILON = 32'd5242;    
    localparam CLK_PERIOD = 10;

    reg clk;
    reg reset;
    reg start;

    wire [N*32-1:0] initial_phases;
    wire [N*32-1:0] final_phases;
    wire done;
    wire all_converge;

    parallel_solver #(
        .N(N),
        .GRAPH_MATRIX(GRAPH_MATRIX),
        .K_SHIL(K_SHIL),
        .DELTA_t(DELTA_t),
        .Q_EPSILON(Q_EPSILON)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .initial_phases(initial_phases),
        .final_phases(final_phases),
        .done(done),
        .all_converge_out(all_converge)
    );

    initial begin
        clk = 1'b0;
    end
    always #(CLK_PERIOD / 2) begin
        clk = ~clk;
    end
    
    initial begin : stimulus_block
        integer i;
        real scaling_factor;
        reg signed [31:0] q_val_int;
        real q_val_real;
        real radian_val;
        
        $display("--- Testbench Started ---");

        start = 1'b0;
        reset = 1'b1;
        @(posedge clk);
        @(posedge clk);

        reset = 1'b0;
        @(posedge clk);

        scaling_factor = 134217728.0;

        start = 1'b1;
        @(posedge clk);
        start = 1'b0;
        
        $display("Start signal pulsed. Waiting for 'done'...");

        @(posedge done);
        
        $display("\n--- Simulation Complete! ---");
        
        if (all_converge)
            $display("REASON: System converged to epsilon.");
        else
            $display("REASON: MAX_ITERATIONS timeout was reached.");

        $display("\n--- Initial Phases ---");
        for (i = 0; i < N; i = i + 1) begin
            q_val_int = $signed(initial_phases[(i*32) +: 32]);
            q_val_real = $itor(q_val_int); // Integer to Real
            radian_val = q_val_real / scaling_factor;
            $display("  Phase[%0d]: %10d (float: %f rad)", i, q_val_int, radian_val);
        end
        
        $display("\n--- Final Phases ---");
        for (i = 0; i < N; i = i + 1) begin
            q_val_int = $signed(final_phases[(i*32) +: 32]);
            q_val_real = $itor(q_val_int); // Integer to Real
            radian_val = q_val_real / scaling_factor;
            $display("  Phase[%0d]: %10d (float: %f rad)", i, q_val_int, radian_val);
        end

        $display("\n--- Testbench Finished ---");
        $finish;
    end

endmodule