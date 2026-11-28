function R = lancer_methode(nom, A, b, x_exact, prm)
% nom : 'cg' | 'cg_hist' | 'bicg' | 'bicgstab' | 'pr_cg'
% Le temps affiché est la MOYENNE sur prm.nb_rep résolutions.
    n = length(b);
    x0 = zeros(n,1);
    if isfield(prm, 'x0') && ~isempty(prm.x0), x0 = prm.x0(:); end   % AJOUT : point de depart optionnel
    itmax = prm.itmax; if itmax <= 0, itmax = min(n, 1000); end

    R = struct('methode', nom, 'format', '', 'statut', '', 'N', 0, 'itmax', itmax, ...
        'tol', prm.tol, 'nr', [], 'nr_rel', [], 'nr0', 0, 'temps_cpu', NaN, ...
        'temps_mur', NaN, 'res_vrai', NaN, 'err_finale', NaN, 'err_hist', [], ...
        'x_hist', [], 'r_hist', [], 'p_hist', [], 'x_final', []);

    nr0 = norm(b - A*x0);
    try
        c0 = cputime; tic;
        for rep = 1:prm.nb_rep
            switch nom
                case 'cg'
                    [xf, nr, N] = cg(A, b, x0, prm.tol, itmax);
                    xh = []; rh = []; ph = [];
                case 'cg_hist'
                    [xh, rh, ph, nr, N] = cg_hist(A, b, x0, prm.tol, itmax);
                case 'bicg'
                    [xh, rh, ph, nr, N] = bicg(A, b, x0, prm.tol, itmax);
                case 'bicgstab'
                    [xh, rh, ph, nr, N] = bicgstab(A, b, x0, prm.tol, itmax);
                case 'pr_cg'
                    [xh, rh, ph, nr, N] = pr_cg(A, b, x0, prm.tol, itmax);
                otherwise
                    error('Méthode inconnue : %s', nom);
            end
        end
        t_mur = toc / prm.nb_rep;
        t_cpu = (cputime - c0) / prm.nb_rep;
    catch ME
        R.statut = ['erreur : ' ME.message];
        return;
    end

    if ~isempty(xh), xf = xh(:, end); end
    nr = nr(1:N); nr = nr(:);

    R.x_final = xf;                                                   % AJOUT : solution finale
    R.N = N; R.nr = nr; R.nr0 = nr0; R.nr_rel = nr / nr0;
    R.temps_cpu = t_cpu; R.temps_mur = t_mur;
    R.res_vrai = norm(b - A*xf) / norm(b);
    R.err_finale = norm(xf - x_exact) / norm(x_exact);
    if ~isempty(xh)
        R.err_hist = sqrt(sum((xh - x_exact).^2, 1)) / norm(x_exact);
    end
    if any(~isfinite(nr))
        R.statut = 'rupture (NaN/Inf)';
    elseif nr(end) <= prm.tol * nr0
        R.statut = 'converge';
    else
        R.statut = 'non converge (itmax)';
    end
    if isfield(prm, 'garder_hist') && prm.garder_hist
        R.x_hist = xh; R.r_hist = rh; R.p_hist = ph;
    end
end
