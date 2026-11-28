function [x, r, p, nr, N] = bicg(A, b, x_0, tol, itmax)
n = length(b);
x = zeros(n, itmax + 1);
r = zeros(n, itmax + 1);
p = zeros(n, itmax + 1);
r_bas = zeros(n, itmax + 1);
p_bas = zeros(n, itmax + 1);
x(:,1) = x_0;
r(:,1) = b - A * x(:,1);
p(:,1) = r(:,1);
r_bas(:,1) = r(:,1);
p_bas(:,1) = r_bas(:,1);
nr_0 = norm(r(:,1), 2);
nr = zeros(itmax, 1);
N = itmax;
for k = 1:itmax
    apk = A * p(:,k);
    r_bastr = r_bas(:,k)' * r(:,k);
    alpha = r_bastr / (p_bas(:,k)' * apk);
    x(:,k+1) = x(:,k) + alpha * p(:,k);
    r(:,k+1) = r(:,k) - alpha * apk;
    atp_bas = A' * p_bas(:,k);
    r_bas(:,k+1) = r_bas(:,k) - alpha * atp_bas;
    r_bastr_new = r_bas(:,k+1)' * r(:,k+1);
    nr(k) = norm(r(:,k+1), 2);
if (nr(k) <= tol * nr_0)
        N = k;
break;
end
    beta = r_bastr_new / r_bastr;
    p(:,k+1) = r(:,k+1) + beta * p(:,k);
    p_bas(:,k+1) = r_bas(:,k+1) + beta * p_bas(:,k);
end
x = x(:, 1:N+1); r = r(:, 1:N+1); p = p(:, 1:N+1);
end
