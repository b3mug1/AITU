import numpy as np


def f_function(x):
    return x**2 + 3*x + 2


def g_function(x):
    return (1/3) * (-(x**2) - 2)


def g_function2(x):
    return -np.sqrt(-3*x - 2)


def fixed_point_iteration(g, x0, tol=1e-6, max_iter=1000):
    k = 0
    x_k = x0
    error = float("inf")

    print("Iteration:", k, "x =", x_k)

    while k < max_iter and error > tol:
        x_next = g(x_k)
        error = abs(x_next - x_k)
        x_k = x_next
        k += 1
        print("Iteration:", k, "x =", x_k)

    return x_k


solution1 = fixed_point_iteration(g_function, -1.5, 1e-5, 500)
print("f(x) =", f_function(solution1))

solution2 = fixed_point_iteration(g_function2, -1.2, 1e-5, 500)
print("f(x) =", f_function(solution2))
