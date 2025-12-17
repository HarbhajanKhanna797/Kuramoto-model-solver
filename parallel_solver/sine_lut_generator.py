import numpy as np

TOTAL_BITS = 32
FRACTIONAL_BITS = 27
SCALING_FACTOR = 1 << FRACTIONAL_BITS
SCALING_FACTOR_FLOAT = float(SCALING_FACTOR)

LUT_ADDR_WIDTH = 10
LUT_SIZE = 1 << LUT_ADDR_WIDTH
FILENAME = "sine_lut_q527.txt"

Q_TWO_PI = np.int32((2 * np.pi) * SCALING_FACTOR)

print(f"Generating {LUT_SIZE}-entry Q5.27 Sine LUT for Verilog...")

lut_data = np.zeros(LUT_SIZE, dtype=np.int32)

for i in range(LUT_SIZE):
    q_angle = np.int32(i << 20)

    if q_angle < Q_TWO_PI:
        angle_float = float(q_angle) / SCALING_FACTOR_FLOAT
        sin_float = np.sin(angle_float)
        sin_fixed_64 = np.int64(sin_float * SCALING_FACTOR)
        lut_data[i] = np.int32(sin_fixed_64)
    else:
        lut_data[i] = 0

with open(FILENAME, "w") as f:
    f.write(f"// Sine LUT ({LUT_SIZE} entries) in Q5.27 format\n")
    f.write(f"// Mapped for direct hardware addressing (addr = angle[29:20])\n\n")
    
    bit_mask = (1 << TOTAL_BITS) - 1
    for val in lut_data:
        hex_val = (val.item() & bit_mask)
        f.write(f"{hex_val:08X}\n") 

print(f"Successfully generated hardware-optimized '{FILENAME}'")
print(f"NOTE: Valid entries are from address 0 to {Q_TWO_PI >> 20}.")