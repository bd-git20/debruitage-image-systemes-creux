function [x, nr, N] = cg(A, b, x_0, tol, itmax)
x = x_0;
r = b - A * x;
p = r;
nr_0 = norm(r, 2);
nr = zeros(itmax, 1);
N = itmax;
for k = 1:itmax
    rtr = r' * r;
    apk = A * p;
    alpha = rtr / (p' * apk);
    x = x + alpha * p;
    r = r - alpha * apk;
    rtr_new = r' * r;
    nr(k) = sqrt(rtr_new);
if nr(k) <= tol * nr_0
        N = k;
        nr = nr(1:k);
break;
end
    beta = rtr_new / rtr;
    p = r + beta * p;
end
end
