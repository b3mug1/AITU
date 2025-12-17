def func(x):
    return x**3 - x**2 + 2


def derivative_func(x):
    return 3*x**2 - 2*x


def newton_raphson(x0, tol=1e-4):
    x = x0
    h = func(x) / derivative_func(x)

    while abs(h) >= tol:
        h = func(x) / derivative_func(x)
        x = x - h

    print("The value:", format(x, ".4f"))
    return x

newton_raphson(-10)
