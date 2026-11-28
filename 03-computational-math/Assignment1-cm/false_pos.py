MAX_ITER = 1_000_000


def false_position(a, b):
    if func(a) * func(b) >= 0:
        print("Wrong a and b")
        return None

    c = a
    for _ in range(MAX_ITER):
        c = (a * func(b) - b * func(a)) / (func(b) - func(a))

        if func(c) == 0:
            break
        elif func(c) * func(a) < 0:
            b = c
        else:
            a = c

    print("The value:", format(c, ".4f"))
    return c


false_position(-100, 300)
