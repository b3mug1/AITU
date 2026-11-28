import numpy as np
#LU FACTORIZATION
def lu_decomposition(A):
    n = A.shape[0]
    L = np.zeros_like(A, dtype=float)
    U = np.zeros_like(A, dtype=float)

    for i in range(n):
        for j in range(i, n):
            U[i, j] = A[i, j] - sum(L[i, k] * U[k, j] for k in range(i))

        L[i, i] = 1
        for j in range(i + 1, n):
            L[j, i] = (A[j, i] - sum(L[j, k] * U[k, i] for k in range(i))) / U[i, i]

    return L, U


def inverse_lu(A):
    n = A.shape[0]
    L, U = lu_decomposition(A)
    invA = np.zeros_like(A, dtype=float)

    I = np.eye(n)

    for i in range(n):
        # Forward substitution (L y = e)
        y = np.zeros(n)
        for j in range(n):
            y[j] = I[j, i] - sum(L[j, k] * y[k] for k in range(j))

        # Back substitution (U x = y)
        x = np.zeros(n)
        for j in reversed(range(n)):
            x[j] = (y[j] - sum(U[j, k] * x[k] for k in range(j + 1, n))) / U[j, j]

        invA[:, i] = x

    return invA


#ITERATIVE INVERSE
def inverse_iterative(A, tol=1e-6, max_iter=100):
    n = A.shape[0]
    I = np.eye(n)

    alpha = 1 / (np.linalg.norm(A, 1) * np.linalg.norm(A, np.inf))
    X = alpha * A.T

    for _ in range(max_iter):
        X_new = X @ (2 * I - A @ X)
        if np.linalg.norm(X_new - X) < tol:
            return X_new
        X = X_new

    return X


#POWER METHOD
def power_method(A, tol=1e-6, max_iter=1000):
    n = A.shape[0]
    x = np.random.rand(n)
    x = x / np.linalg.norm(x)

    for _ in range(max_iter):
        x_new = A @ x
        x_new = x_new / np.linalg.norm(x_new)

        if np.linalg.norm(x_new - x) < tol:
            break
        x = x_new

    eigenvalue = x.T @ A @ x
    return eigenvalue, x


#JACOBI METHOD
def jacobi_method(A, tol=1e-6, max_iter=100):
    n = A.shape[0]
    V = np.eye(n)
    A = A.copy()

    for _ in range(max_iter):
        off_diag = np.triu(np.abs(A), 1)
        i, j = np.unravel_index(np.argmax(off_diag), A.shape)

        if abs(A[i, j]) < tol:
            break

        if A[i, i] == A[j, j]:
            theta = np.pi / 4
        else:
            theta = 0.5 * np.arctan(2 * A[i, j] / (A[i, i] - A[j, j]))

        c = np.cos(theta)
        s = np.sin(theta)

        J = np.eye(n)
        J[i, i] = c
        J[j, j] = c
        J[i, j] = -s
        J[j, i] = s

        A = J.T @ A @ J
        V = V @ J

    eigenvalues = np.diag(A)
    return eigenvalues, V

# TEST
if __name__ == "__main__":
    A = np.array([
        [4, 1, 2],
        [1, 3, 0],
        [2, 0, 5]
    ], dtype=float)

    print("Original matrix A:\n", A)

    print("\nInverse using LU factorization:")
    print(inverse_lu(A))

    print("\nInverse using Iterative method:")
    print(inverse_iterative(A))

    eigval_power, eigvec_power = power_method(A)
    print("\nPower Method:")
    print("Largest eigenvalue:", eigval_power)
    print("Eigenvector:", eigvec_power)

    eigvals_jacobi, eigvecs_jacobi = jacobi_method(A)
    print("\nJacobi Method:")
    print("Eigenvalues:", eigvals_jacobi)
    print("Eigenvectors:\n", eigvecs_jacobi)
