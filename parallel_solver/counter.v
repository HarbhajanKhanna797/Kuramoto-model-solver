module counter #(
    parameter N = 4,
    parameter WIDTH = $clog2(N)
) (
    input clk,
    input reset,
    input increase_counter,
    input reset_counter,
    output reg [WIDTH-1:0] count
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 0;
        else begin
            if (reset_counter)
                count <= 0;
            else if (increase_counter)
                count <= count + 1;
        end
    end

endmodule