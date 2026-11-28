function [x, r, p, nr, N] = cg_hist(A, b, x_0, tol, itmax)
n = length(b);
x = zeros(n, itmax + 1);
r = zeros(n, itmax + 1);
p = zeros(n, itmax + 1);
x(:,1) = x_0;
r(:,1) = b - A * x(:,1);
p(:,1) = r(:,1);
nr_0 = norm(r(:,1), 2);
nr = zeros(itmax, 1);
N = itmax;
for k = 1:itmax
    rtr = r(:,k)' * r(:,k);
    apk = A * p(:,k);
    alpha = rtr / (p(:,k)' * apk);
    x(:,k+1) = x(:,k) + alpha * p(:,k);
    r(:,k+1) = r(:,k) - alpha * apk;
    rtr_new = r(:,k+1)' * r(:,k+1);
    nr(k) = sqrt(rtr_new);
    if nr(k) <= tol * nr_0
        N = k;
        break;
    end
    beta = rtr_new / rtr;
    p(:,k+1) = r(:,k+1) + beta * p(:,k);
end
x = x(:, 1:N+1); r = r(:, 1:N+1); p = p(:, 1:N+1);
nr = nr(1:N);
end
