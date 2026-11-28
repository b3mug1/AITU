import numpy as np
# 1. Cramer's Method
def cramer_method(A, b):
    A = np.array(A, dtype=float)
    b = np.array(b, dtype=float)

    det_A = np.linalg.det(A)
    if np.isclose(det_A, 0):
        raise ValueError("Determinant is zero, system has no unique solution")

    n = len(b)
    x = np.zeros(n)

    for i in range(n):
        Ai = A.copy()
        Ai[:, i] = b
        x[i] = np.linalg.det(Ai) / det_A

    return x

# 2. Gaussian Elimination Method
def gaussian_elimination(A, b):
    A = A.astype(float)
    b = b.astype(float)
    n = len(b)

    for i in range(n):
        for j in range(i + 1, n):
            factor = A[j][i] / A[i][i]
            A[j] -= factor * A[i]
            b[j] -= factor * b[i]

    x = np.zeros(n)
    for i in range(n - 1, -1, -1):
        x[i] = (b[i] - np.dot(A[i][i + 1:], x[i + 1:])) / A[i][i]

    return x

# 3. Gauss–Jordan Method
def gauss_jordan(A, b):
    A = A.astype(float)
    b = b.astype(float)
    n = len(b)

    for i in range(n):
        factor = A[i][i]
        A[i] /= factor
        b[i] /= factor

        for j in range(n):
            if i != j:
                f = A[j][i]
                A[j] -= f * A[i]
                b[j] -= f * b[i]

    return b

# 4. Jacobi Method
def jacobi(A, b, tol=1e-6, max_iter=100):
    A = np.array(A, dtype=float)
    b = np.array(b, dtype=float)

    n = len(b)
    x = np.zeros(n)
    x_new = np.zeros(n)

    for _ in range(max_iter):
        for i in range(n):
            s = sum(A[i][j] * x[j] for j in range(n) if j != i)
            x_new[i] = (b[i] - s) / A[i][i]

        if np.linalg.norm(x_new - x) < tol:
            return x_new
        x = x_new.copy()

    return x

# 5. Gauss–Seidel Method
def gauss_seidel(A, b, tol=1e-6, max_iter=100):
    A = np.array(A, dtype=float)
    b = np.array(b, dtype=float)

    n = len(b)
    x = np.zeros(n)

    for _ in range(max_iter):
        x_old = x.copy()
        for i in range(n):
            s1 = sum(A[i][j] * x[j] for j in range(i))
            s2 = sum(A[i][j] * x_old[j] for j in range(i + 1, n))
            x[i] = (b[i] - s1 - s2) / A[i][i]

        if np.linalg.norm(x - x_old) < tol:
            return x

    return x

# 6. Relaxation Method (SOR)
def relaxation_method(A, b, omega=1.2, tol=1e-6, max_iter=100):
    A = np.array(A, dtype=float)
    b = np.array(b, dtype=float)

    n = len(b)
    x = np.zeros(n)

    for _ in range(max_iter):
        x_old = x.copy()
        for i in range(n):
            s1 = sum(A[i][j] * x[j] for j in range(i))
            s2 = sum(A[i][j] * x_old[j] for j in range(i + 1, n))
            x[i] = (1 - omega) * x_old[i] + omega * (b[i] - s1 - s2) / A[i][i]

        if np.linalg.norm(x - x_old) < tol:
            return x

    return x
#Example test
A = np.array([[10, -1,  2],
              [-1, 11, -1],
              [ 2, -1, 10]])

b = np.array([6, 25, -11])

print("Cramer's Method:", cramer_method(A, b))
print("Gaussian Elimination:", gaussian_elimination(A.copy(), b.copy()))
print("Gauss–Jordan Method:", gauss_jordan(A.copy(), b.copy()))
print("Jacobi Method:", jacobi(A, b))
print("Gauss–Seidel Method:", gauss_seidel(A, b))
print("Relaxation Method (SOR):", relaxation_method(A, b, omega=1.1))
