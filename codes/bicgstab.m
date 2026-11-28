function [x, r, p, nr, N] = bicgstab(A, b, x_0, tol, itmax)
n = length(b);
x = zeros(n, itmax + 1);
r = zeros(n, itmax + 1);
p = zeros(n, itmax + 1);
r_bas = zeros(n, itmax + 1);
x(:,1) = x_0;
r(:,1) = b - A * x(:,1);
p(:,1) = r(:,1);
r_bas(:,1) = r(:,1);
nr_0 = norm(r(:,1), 2);
nr = zeros(itmax, 1);
N = itmax;
for k = 1:itmax
    apk = A * p(:,k);
    r_bas_zero_tr_r_k = r_bas(:,1)' * r(:,k);
    alpha = r_bas_zero_tr_r_k / (r_bas(:,1)' * apk);
    s(:,k) = r(:,k) - alpha * apk;
    as_k = A*s(:,k) ;
    n_as_k = as_k' * as_k ;
    s_tr_a_s = s(:,k)' * as_k ;
    w = s_tr_a_s / n_as_k ;
    x(:,k+1) = x(:,k) + alpha * p(:,k) + w*s(:,k);
    r(:,k+1) = s(:,k) - w * as_k ;
    nr(k) = norm(r(:,k+1), 2);
if (nr(k) <= tol * nr_0)
        N = k;
break;
end
    r_bas_zero_tr_k_new = r_bas(:,1)' * r(:,k+1);
    beta = (r_bas_zero_tr_k_new / r_bas_zero_tr_r_k) *( alpha/w);
    p(:,k+1) = r(:,k+1) + beta * (p(:,k) - w*apk);
end
x = x(:, 1:N+1); r = r(:, 1:N+1); p = p(:, 1:N+1);
end
