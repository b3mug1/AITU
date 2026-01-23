import numpy as np

# 1. Newton–Cotes (General Closed Formula)
def newton_cotes(f, a, b, n):
    x = np.linspace(a, b, n + 1)
    y = f(x)

    w = np.zeros(n + 1)
    for i in range(n + 1):
        li = np.poly1d([1])
        denom = 1
        for j in range(n + 1):
            if i != j:
                li *= np.poly1d([1, -x[j]])
                denom *= (x[i] - x[j])
        integral_li = np.polyint(li / denom)
        w[i] = integral_li(b) - integral_li(a)

    return np.dot(w, y)

# 2. Trapezoidal Rule
def trapezoidal_rule(f, a, b, n):
    h = (b - a) / n
    x = np.linspace(a, b, n + 1)
    y = f(x)
    return (h / 2) * (y[0] + 2 * np.sum(y[1:-1]) + y[-1])

# 3. Simpson’s One-Third Rule
def simpson_one_third(f, a, b, n):
    if n % 2 != 0:
        raise ValueError("n must be even for Simpson's 1/3 rule")

    h = (b - a) / n
    x = np.linspace(a, b, n + 1)
    y = f(x)

    return (h / 3) * (
        y[0] + y[-1]
        + 4 * np.sum(y[1:-1:2])
        + 2 * np.sum(y[2:-2:2])
    )

# 4. Simpson’s Three-Eighth Rule
def simpson_three_eighth(f, a, b, n):
    if n % 3 != 0:
        raise ValueError("n must be a multiple of 3 for Simpson's 3/8 rule")

    h = (b - a) / n
    x = np.linspace(a, b, n + 1)
    y = f(x)

    return (3 * h / 8) * (
        y[0] + y[-1]
        + 3 * np.sum(y[1:-1][(np.arange(1, n) % 3 != 0)])
        + 2 * np.sum(y[3:-3:3])
    )

# 5. Boole’s Rule
def boole_rule(f, a, b):
    h = (b - a) / 4
    x = np.array([a + i * h for i in range(5)])
    y = f(x)

    return (2 * h / 45) * (
        7*y[0] + 32*y[1] + 12*y[2] + 32*y[3] + 7*y[4]
    )

# 6. Weddle’s Rule
def weddle_rule(f, a, b):
    h = (b - a) / 6
    x = np.array([a + i * h for i in range(7)])
    y = f(x)

    return (3 * h / 10) * (
        y[0] + 5*y[1] + y[2] + 6*y[3] + y[4] + 5*y[5] + y[6]
    )

# Example Usage
if __name__ == "__main__":
    f = lambda x: x**2
    a, b = 0, 1

    print("Newton–Cotes:", newton_cotes(f, a, b, 4))
    print("Trapezoidal Rule:", trapezoidal_rule(f, a, b, 4))
    print("Simpson's 1/3 Rule:", simpson_one_third(f, a, b, 4))
    print("Simpson's 3/8 Rule:", simpson_three_eighth(f, a, b, 6))
    print("Boole's Rule:", boole_rule(f, a, b))
    print("Weddle's Rule:", weddle_rule(f, a, b))
