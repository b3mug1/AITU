def func(x):
    return x**3 - x**2 + 2


def bisection(a, b, tol=0.01):
    if func(a) * func(b) >= 0:
        print("Wrong a and b")
        return None

    c = a
    while (b - a) >= tol:
        c = (a + b) / 2

        if func(c) == 0.0:
            break

        if func(c) * func(a) < 0:
            b = c
        else:
            a = c

    print("The value:", format(c, ".4f"))
    return c


bisection(-100, 100)
