import numpy as np
import sys

TOTAL_BITS = 32
FRACTIONAL_BITS = 27
SCALING_FACTOR = 1 << FRACTIONAL_BITS

N = 6
Kshil_float = 1.3
delta_t_float = 2**-8
epsilon_float = delta_t_float / 100
MAX_ITERATIONS = 10000
SINE_LUT_SIZE = 1024

# GRAPH_MATRIX_HEX = "EDB7" # N = 4
GRAPH_MATRIX_HEX = "A95A95A95" # N = 6
# GRAPH_MATRIX_HEX = "92254A942952A449" # N = 8

Q_KSHIL   = np.int32(Kshil_float * SCALING_FACTOR)
Q_DELTA_T = np.int32(delta_t_float * SCALING_FACTOR)
Q_EPSILON = np.int32(epsilon_float * SCALING_FACTOR)
Q_K_VAL   = np.int32(0.5 * SCALING_FACTOR)
Q_ZERO    = np.int32(0)
Q_TWO     = np.int32(2.0 * SCALING_FACTOR)
Q_PI      = np.int32(np.pi * SCALING_FACTOR)
Q_TWO_PI  = np.int32(2 * np.pi * SCALING_FACTOR)

def generate_sine_lut_fixed(lut_size, filename="sine_lut_q527_hw.txt"):
    """
    Generates the hardware-mapped sine LUT for 0 to 2*pi.
    The address is angle[29:20] (i.e., angle >> 20).
    """    
    lut = np.zeros(lut_size, dtype=np.int32)
    scaling_factor_float = float(SCALING_FACTOR)

    max_valid_addr = (Q_TWO_PI - 1) >> 20

    for i in range(lut_size):
        if i <= max_valid_addr:
            q_angle = np.int32(i << 20)
            angle_float = float(q_angle) / scaling_factor_float
            sin_float = np.sin(angle_float)
            sin_fixed_64 = np.int64(sin_float * SCALING_FACTOR)
            lut[i] = np.int32(sin_fixed_64)
        else:
            lut[i] = 0

    with open(filename, "w") as f:
        f.write(f"// Sine LUT ({lut_size} entries) in Q5.27 format\n")
        f.write(f"// Mapped for hardware addressing (addr = angle[29:20])\n\n")
        
        bit_mask = (1 << TOTAL_BITS) - 1
        for val in lut:
            hex_val = (val.item() & bit_mask)
            f.write(f"{hex_val:08X}\n")

    return lut

def fixed_sin(q_angle, lut, lut_size, q_two_pi):
    """
    Simulates the Verilog LUT read using hardware-style addressing.
    """
    q_angle_wrapped = q_angle % q_two_pi
    if q_angle_wrapped < 0:
        q_angle_wrapped += q_two_pi

    lut_address = int(q_angle_wrapped >> 20)

    return lut[lut_address]

def hex_to_adj_matrix_fixed(hex_str, n):
    """Converts the flattened Verilog hex matrix string to a Q5.27 Kij matrix."""
    if len(hex_str) * 4 != n * n:
        raise ValueError(f"Hex string length error")

    binary_str = bin(int(hex_str, 16))[2:].zfill(n * n)
    Kij_matrix = np.zeros((n, n), dtype=np.int32)

    for i in range(n):
        row_start_bit = i * n
        row_end_bit = (i + 1) * n
        row_bits = binary_str[-(row_end_bit):-(row_start_bit) if row_start_bit > 0 else None]
        for j in range(n):
             if int(row_bits[j]) == 1:
                 Kij_matrix[i, j] = Q_K_VAL
    return Kij_matrix

def calculate_initial_phases_fixed(n):
    """Calculates initial phases in Q5.27 format."""
    phases = np.zeros(n, dtype=np.int32)
    
    for i in range(n):
        term1_64 = (np.int64(Q_TWO_PI) * i) // n
        term2_64 = np.int64(Q_PI) // 5        
        val_fixed_64 = term1_64 + term2_64
        val_wrapped_64 = val_fixed_64 % Q_TWO_PI
        phases[i] = np.int32(val_wrapped_64)
        
    return phases

def fixed_multiply(q_a, q_b):
    """
    Simulates a Q5.27 * Q5.27 multiplication.
    Result is (a*b) >> 27, truncated to 32 bits.
    """
    prod_64 = np.int64(q_a) * np.int64(q_b)
    rescaled_64 = prod_64 >> FRACTIONAL_BITS

    return np.int32(rescaled_64)

def calculate_dtheta_dt_fixed(theta, Kij_matrix, kshil, lut, lut_size, q_two_pi):
    """Calculates d(theta)/dt using Q5.27 fixed-point math."""
    n = len(theta)
    dtheta_dt = np.zeros(n, dtype=np.int32)

    for i in range(n):
        sum_term_64 = 0      
        for j in range(n):
            if i != j:
                angle_diff = theta[j] - theta[i] 
                sin_val = fixed_sin(angle_diff, lut, lut_size, q_two_pi)
                term = fixed_multiply(Kij_matrix[i, j], sin_val)
                sum_term_64 += np.int64(term)

        sum_term_32 = np.int32(sum_term_64)
        angle_2theta = np.int32(theta[i] << 1)
        sin_2theta_val = fixed_sin(angle_2theta, lut, lut_size, q_two_pi)
        one_val = fixed_multiply(Q_TWO, Q_KSHIL)
        shil_term_32 = fixed_multiply(one_val, sin_2theta_val)
        dtheta_dt[i] = sum_term_32 + shil_term_32 

    return dtheta_dt

sine_lut = generate_sine_lut_fixed(SINE_LUT_SIZE)

K_matrix = hex_to_adj_matrix_fixed(GRAPH_MATRIX_HEX, N)

theta = calculate_initial_phases_fixed(N)
initial_theta = theta.copy()

print("\nInitial Phases: ")
for i in range(N):
    print(f"  Initial Phase[{i}]: float: {initial_theta[i]/SCALING_FACTOR:.6f}")

converged = False
iteration_count = 0

print_interval = 500

for iter_count in range(MAX_ITERATIONS):
    iteration_count = iter_count
    theta_old = theta.copy()

    dtheta_dt = calculate_dtheta_dt_fixed(
        theta, K_matrix, Q_KSHIL, sine_lut, SINE_LUT_SIZE, Q_TWO_PI
    )

    euler_term_64 = np.int64(Q_DELTA_T) * dtheta_dt.astype(np.int64)
    euler_term_32 = (euler_term_64 >> FRACTIONAL_BITS).astype(np.int32)
    theta_new_unwrapped = theta + euler_term_32

    theta = theta_new_unwrapped
    theta = np.where(theta < 0, theta + Q_TWO_PI, theta)
    theta = np.where(theta >= Q_TWO_PI, theta - Q_TWO_PI, theta)

    diff = theta - theta_old
    diff_wrapped = (diff + Q_PI) % Q_TWO_PI - Q_PI
    abs_diff = np.abs(diff_wrapped)

    if np.all(abs_diff < Q_EPSILON):
        converged = True
        iteration_count += 1
        break

print("\n-------------------------------------------")
print("Fixed-point simulation complete!")

if converged:
    print("REASON: System converged to epsilon.")
else:
    print(f"REASON: MAX_ITERATIONS ({MAX_ITERATIONS}) timeout was reached.")
print("-------------------------------------------")

print("\nFinal Phases:")
theta_float = theta.astype(float) / SCALING_FACTOR
for i in range(N):
    print(f"  Final Phase[{i}] {theta_float[i]:.6f}")
print("-------------------------------------------")