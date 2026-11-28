function S = systeme_image(f, sigma, lambda, bords, graine, L)
% SYSTEME_IMAGE  Construit le probleme de debruitage  A u = b  a partir d'une image nette f.
%   g = f + sigma*randn   (image bruitee)
%   A = I + lambda*L      (matrice creuse SPD, 5 coefficients par ligne)
%   b = g(:)              (image bruitee vectorisee, colonne par colonne)
% L (optionnel) : Laplacien deja construit, pour ne pas le recalculer dans une boucle sur lambda.
    N = size(f, 1);
    rng(graine);                                  % bruit reproductible
    g = f + sigma*randn(N);
    if nargin < 6 || isempty(L), L = laplacien_2d(N, bords); end
    S.A = speye(N^2) + lambda*L;
    S.b = g(:);
    S.f = f; S.g = g; S.N = N; S.n = N^2;
    S.lambda = lambda; S.sigma = sigma; S.bords = bords;
    S.psnr_bruit = psnr_image(g, f);
end
