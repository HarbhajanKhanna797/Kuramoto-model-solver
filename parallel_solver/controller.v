module controller (
    input clk,
    input reset,
    input start,
    input all_nodes_done,
    input all_converge,
    output reg increase_counter,
    output reg reset_counter,
    output reg update_en,
    output reg done
);

    localparam q0 = 3'b000,
               q1 = 3'b001,
               q2 = 3'b010,
               q3 = 3'b011,
               q4 = 3'b100,
               q_init = 3'b101;
    reg [2:0] present_state, next_state;

    reg [31:0] iterations;
    localparam max_iterations = 10_000;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            present_state <= q0;
            iterations <= 0;
        end else begin
            present_state <= next_state;
            if (present_state == q2 && next_state == q3) begin
                iterations <= iterations + 1;
            end
        end
    end

    always @(*) begin
        next_state = present_state;
        increase_counter = 1'b0;
        reset_counter = 1'b0;
        done = 1'b0;
        update_en = 1'b0;

        case (present_state)
            q0: begin
                if (start) 
                    next_state = q_init;
            end

            q_init: begin
                reset_counter = 1'b1;
                next_state = q1;
            end

            q1: begin
                increase_counter = 1'b1;
                next_state = q2;
            end

            q2: begin
                if (all_nodes_done)
                    next_state = q3;
                else
                    next_state = q1;
            end

            q3: begin
                if (all_converge || iterations == max_iterations)
                    next_state = q4;
                else begin
                    next_state = q1;
                    reset_counter = 1'b1;
                    update_en = 1'b1;
                end
            end

            q4: begin
                done = 1'b1;
                next_state = q0;
            end
            default: next_state = q0;
        endcase
    end
    
endmodule