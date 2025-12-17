def f(x):
    return x**3 + x - 1

def secant(x1, x2, tol=1e-4):
    n = 0

    if f(x1) * f(x2) >= 0:
        print("no root in this interval")
        return None

    while True:
        x0 = (x1 * f(x2) - x2 * f(x1)) / (f(x2) - f(x1))

        x1, x2 = x2, x0
        n += 1

        if abs(f(x0)) < tol:
            break

    print("Answer is", round(x0, 6))
    print(n)
    return x0


secant(0, 1)
