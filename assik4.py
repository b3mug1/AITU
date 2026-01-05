# 1. LAGRANGE INTERPOLATION
def lagrange_interpolation(x_points, y_points, x_star):
    n = len(x_points)
    result = 0.0

    for i in range(n):
        Li = 1.0
        for j in range(n):
            if i != j:
                Li *= (x_star - x_points[j]) / (x_points[i] - x_points[j])
        result += y_points[i] * Li

    return result



# 2. NEWTON FORWARD INTERPOLATION (Equal spacing)

def newton_forward_interpolation(x, y, x_star):
    n = len(y)
    h = x[1] - x[0]
    u = (x_star - x[0]) / h

    diff = [[0.0 for _ in range(n)] for _ in range(n)]
    for i in range(n):
        diff[i][0] = y[i]

    for j in range(1, n):
        for i in range(n - j):
            diff[i][j] = diff[i + 1][j - 1] - diff[i][j - 1]

    result = diff[0][0]
    u_term = 1.0
    factorial = 1

    for k in range(1, n):
        u_term *= (u - (k - 1))
        factorial *= k
        result += (u_term / factorial) * diff[0][k]

    return result

# 3. NEWTON BACKWARD INTERPOLATION (Equal spacing)
def newton_backward_interpolation(x, y, x_star):
    n = len(y) - 1
    h = x[1] - x[0]
    v = (x_star - x[n]) / h

    diff = [[0.0 for _ in range(n + 1)] for _ in range(n + 1)]
    for i in range(n + 1):
        diff[i][0] = y[i]

    for j in range(1, n + 1):
        for i in range(j, n + 1):
            diff[i][j] = diff[i][j - 1] - diff[i - 1][j - 1]

    result = diff[n][0]
    term = 1.0
    factorial = 1

    for j in range(1, n + 1):
        term *= (v + (j - 1))
        factorial *= j
        result += (term / factorial) * diff[n][j]

    return result

# 4. NEWTON DIVIDED DIFFERENCE (Unequal spacing)
def newton_divided_difference(x, y, x_star):
    n = len(x)
    f = [[0.0 for _ in range(n)] for _ in range(n)]

    for i in range(n):
        f[i][0] = y[i]

    for j in range(1, n):
        for i in range(n - j):
            f[i][j] = (f[i + 1][j - 1] - f[i][j - 1]) / (x[i + j] - x[i])

    result = f[0][0]
    product = 1.0

    for i in range(1, n):
        product *= (x_star - x[i - 1])
        result += f[0][i] * product

    return result

# 5. CUBIC SPLINE INTERPOLATION (Clamped / Natural)
def solve_tridiagonal(w, u, v, q):
    n = len(u) - 1

    for i in range(1, n + 1):
        factor = w[i] / u[i - 1]
        u[i] -= factor * v[i - 1]
        q[i] -= factor * q[i - 1]

    z = [0.0] * (n + 1)
    z[n] = q[n] / u[n]

    for i in range(n - 1, -1, -1):
        z[i] = (q[i] - v[i] * z[i + 1]) / u[i]

    return z


def cubic_spline_clamped(x, y, fp0, fpn):

    n = len(x) - 1
    h = [x[i + 1] - x[i] for i in range(n)]
    b = [(y[i + 1] - y[i]) / h[i] for i in range(n)]

    u = [0.0] * (n + 1)
    v = [0.0] * (n + 1)
    w = [0.0] * (n + 1)
    q = [0.0] * (n + 1)

    u[0] = 2 * h[0]
    v[0] = h[0]
    q[0] = 6 * (b[0] - fp0)

    for i in range(1, n):
        u[i] = 2 * (h[i - 1] + h[i])
        v[i] = h[i]
        w[i] = h[i - 1]
        q[i] = 6 * (b[i] - b[i - 1])

    u[n] = 2 * h[n - 1]
    w[n] = h[n - 1]
    q[n] = 6 * (fpn - b[n - 1])

    return solve_tridiagonal(w, u, v, q)


def evaluate_cubic_spline(x, y, z, x_star):

    n = len(x) - 1

    for i in range(n):
        if x[i] <= x_star <= x[i + 1]:
            h = x[i + 1] - x[i]
            t = x_star - x[i]
            return (
                y[i]
                + t * (
                    (y[i + 1] - y[i]) / h
                    - h * (2 * z[i] + z[i + 1]) / 6
                    + t * (
                        z[i] / 2
                        + t * (z[i + 1] - z[i]) / (6 * h)
                    )
                )
            )

    raise ValueError("x_star outside interpolation range")
if __name__ == "__main__":

    # Given data points
    x = [300, 304, 305, 307]
    y = [2.4771, 2.4829, 2.4843, 2.4871]

    x_star = 301

    print("Interpolation at x =", x_star)
    print("-" * 45)

    # 1. Lagrange Interpolation
    lagrange_val = lagrange_interpolation(x, y, x_star)
    print(f"Lagrange Interpolation           : {lagrange_val:.6f}")

    # 2. Newton Forward Interpolation (use only first 3 equally spaced points)
    x_fwd = [300, 304, 308]      # equally spaced (h = 4)
    y_fwd = [2.4771, 2.4829, 2.4887]  # approximate/log data example

    newton_fwd_val = newton_forward_interpolation(x_fwd, y_fwd, x_star)
    print(f"Newton Forward Interpolation    : {newton_fwd_val:.6f}")

    # 3. Newton Backward Interpolation (same equal spacing)
    newton_bwd_val = newton_backward_interpolation(x_fwd, y_fwd, x_star)
    print(f"Newton Backward Interpolation   : {newton_bwd_val:.6f}")

    # 4. Newton Divided Difference Interpolation
    newton_dd_val = newton_divided_difference(x, y, x_star)
    print(f"Newton Divided Difference       : {newton_dd_val:.6f}")

    # 5. Cubic Spline Interpolation (Natural spline)
    fp0 = 0.0   # Natural spline condition
    fpn = 0.0

    z = cubic_spline_clamped(x, y, fp0, fpn)
    spline_val = evaluate_cubic_spline(x, y, z, x_star)
    print(f"Cubic Spline Interpolation      : {spline_val:.6f}")

