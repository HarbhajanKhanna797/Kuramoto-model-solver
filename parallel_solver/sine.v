module sine #(
    parameter FILENAME       = "sine_lut.txt",
    parameter LUT_ADDR_WIDTH = 10,
    parameter LUT_SIZE       = 1 << LUT_ADDR_WIDTH
) (
    input signed [31:0] angle, 
    output reg [31:0] sine_theta 
);

    localparam Q_TWO_PI = 32'd843314856;

    reg [31:0] lut_memory [0:LUT_SIZE-1];

    initial begin
        $readmemh(FILENAME, lut_memory);
    end

    wire [31:0] wrapped_angle;
    wire [LUT_ADDR_WIDTH-1:0] lut_address;

    assign wrapped_angle = ($signed(angle) < 0)        ? (angle + Q_TWO_PI) :
                           ($signed(angle) >= $signed(Q_TWO_PI)) ? (angle - Q_TWO_PI) :
                           angle;

    assign lut_address = wrapped_angle[29:20];

    always @(*) begin
        sine_theta = lut_memory[lut_address];
    end

endmodule