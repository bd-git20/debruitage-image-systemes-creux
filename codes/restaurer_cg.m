function [U, it, p, t] = restaurer_cg(S, tol, itmax)
% RESTAURER_CG  Resout A u = b avec le gradient conjugue (cg.m), point de depart x0 = b.
%   U : image restauree (N x N) ; it : iterations ; p : PSNR (dB) ; t : temps (s).
    tic;
    [x, ~, it] = cg(S.A, S.b, S.b, tol, itmax);
    t = toc;
    U = reshape(x, S.N, S.N);
    p = psnr_image(U, S.f);
end
