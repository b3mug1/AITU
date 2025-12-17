import math

iteration = 10000

def f(x):
    return x**3 + 2*x**2 + 10*x - 20

def muller(a, b, c):
    i = 0

    while i < iteration:
        f1, f2, f3 = f(a), f(b), f(c)
        h1, h2 = a - c, b - c
        d1, d2 = f1 - f3, f2 - f3

        a0 = f3
        a1 = (d2*h1**2 - d1*h2**2) / (h1*h2*(h1 - h2))
        a2 = (d1*h2 - d2*h1) / (h1*h2*(h1 - h2))

        disc = math.sqrt(a1**2 - 4*a0*a2)

        x1 = -2*a0 / (a1 + disc)
        x2 = -2*a0 / (a1 - disc)

        res = c + (x1 if abs(x1) < abs(x2) else x2)

        if abs(res - c) < 1e-2:
            print("Value: ", round(res, 4))
            return res

        a, b, c = b, c, res
        i += 1

    print("cant be finded root")
    return None

muller(0, 1, 2)
