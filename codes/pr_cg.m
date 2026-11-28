function [x, r, p, nr, N] = pr_cg(A, b, x_0, tol, itmax)
% Préconditionneur de Cholesky incomplet
L = ichol(A);
% Initialisation
x(:,1) = x_0;
r(:,1) = b - A*x(:,1);
z = L' \ (L \ r(:,1));
p(:,1) = z;
nr_0 = norm(r(:,1), 2);
nr = zeros(itmax, 1);
N = itmax;
for k = 1:itmax
% Calcul du coefficient alpha
    rtz = r(:,k)' * z;
    apk = A*p(:,k);
    alpha = rtz / (p(:,k)' * apk);
% Mise à jour de la solution et du résidu
    x(:,k+1) = x(:,k) + alpha*p(:,k);
    r(:,k+1) = r(:,k) - alpha*apk;
% Norme du résidu réel
    nr(k) = norm(r(:,k+1), 2);
% Test d'arrêt
if nr(k) <= tol*nr_0
        N = k;
break;
end
% Nouveau résidu préconditionné
    z_new = L' \ (L \ r(:,k+1));
    rtz_new = r(:,k+1)' * z_new;
% Calcul de beta et nouvelle direction
    beta = rtz_new / rtz;
    p(:,k+1) = z_new + beta*p(:,k);
    z = z_new;
end
% Conserver seulement les itérations réellement effectuées
x = x(:,1:N+1);
r = r(:,1:N+1);
p = p(:,1:N);
nr = nr(1:N);
end
