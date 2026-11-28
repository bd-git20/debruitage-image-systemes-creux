function projet_image(mode, chemin)
% PROJET_IMAGE  Debruitage d'image par regularisation de Tikhonov et methodes de Krylov.
%
%   projet_image                 menu interactif en console
%   projet_image('auto')         lance tous les tests avec les valeurs par defaut
%   projet_image('auto', 'photo.png')   idem, avec une autre image
%
% Probleme : g = f + bruit  ->  on resout (I + lambda*L) u = g  (matrice creuse SPD)
% avec cg, pr_cg, bicg, bicgstab (tes fonctions) et A\b comme reference.
% Les figures sont enregistrees dans le dossier "resultats".

    if nargin < 1, mode = 'menu'; end
    close all;
    prm = parametres_defaut();
    if nargin >= 2, prm.chemin = chemin; end

    if strcmpi(mode, 'auto')
        tous_les_tests(prm);
        return;
    end

    clc;
    while true
        afficher_etat(prm);
        c = saisir_choix('=== PROJET IMAGE : MENU ===', { ...
            'T1 - Restauration visuelle (image nette / bruitee / restauree)', ...
            'T2 - Role de lambda', ...
            'T3 - Effet du niveau de bruit', ...
            'T4 - Comparaison des solveurs (cg, pr_cg, bicg, bicgstab, A\b)', ...
            'T5 - Effet de la taille de l''image', ...
            'T6 - Matrice creuse contre matrice pleine', ...
            'T7 - Bords Dirichlet contre bords reflechis (Neumann)', ...
            'T8 - Autre image (chemin a saisir)', ...
            'Structure de la matrice (spy)', ...
            'Lancer TOUS les tests (valeurs par defaut)', ...
            'Modifier les parametres', ...
            'Quitter'}, 1);
        if c == 12, disp('Au revoir.'); break; end
        try
            switch c
                case 1, test_restauration(prm, 'fig1_restauration');
                case 2, test_role_lambda(prm);
                case 3, test_bruit(prm);
                case 4, test_solveurs(prm);
                case 5, test_taille(prm);
                case 6, test_sparse_full(prm);
                case 7, test_bords(prm);
                case 8, test_autre_image(prm);
                case 9, test_structure(prm);
                case 10, prm = tous_les_tests(prm);
                case 11, prm = modifier_parametres(prm);
            end
        catch ME
            fprintf('  [Erreur] %s\n', ME.message);
        end
    end
end

%=====================================================================
%  Parametres
%=====================================================================
function prm = parametres_defaut()
    prm = struct('N', 256, 'sigma', 0.1, 'lambda', 1, 'bords', 'neumann', ...
        'tol', 1e-8, 'itmax', 100, 'nb_rep', 3, 'graine', 0, ...
        'dossier', 'resultats', 'chemin', '', 'garder_hist', false);
end

function afficher_etat(prm)
    if isempty(prm.chemin), src = 'cameraman.tif'; else, src = prm.chemin; end
    fprintf('\nImage : %s | N=%d | sigma=%g | lambda=%g | bords=%s\n', src, prm.N, prm.sigma, prm.lambda, prm.bords);
    fprintf('Solveur : tol=%g | itmax=%d | repetitions=%d | graine=%d\n', prm.tol, prm.itmax, prm.nb_rep, prm.graine);
end

function prm = modifier_parametres(prm)
    prm.N      = saisir_nombre('Taille N de l''image (N x N)', prm.N);
    prm.sigma  = saisir_nombre('Ecart-type du bruit sigma', prm.sigma);
    prm.lambda = saisir_nombre('Parametre de regularisation lambda', prm.lambda);
    b = saisir_choix('Bords :', {'neumann (reflechis)', 'dirichlet (noirs)'}, 1);
    if b == 1, prm.bords = 'neumann'; else, prm.bords = 'dirichlet'; end
    prm.tol    = saisir_nombre('Tolerance relative sur le residu', prm.tol);
    prm.itmax  = saisir_nombre('itmax (attention : bicg/bicgstab stockent n x itmax)', prm.itmax);
    prm.nb_rep = max(1, round(saisir_nombre('Repetitions du chronometrage (moyenne)', prm.nb_rep)));
    prm.graine = saisir_nombre('Graine du bruit (reproductibilite)', prm.graine);
    s = strtrim(input('Chemin d''une image (Entree = cameraman.tif) : ', 's'));
    prm.chemin = strrep(s, '"', '');
end

function prm = tous_les_tests(prm)
    fprintf('\n===== TOUS LES TESTS (resultats dans "%s") =====\n', prm.dossier);
    lam_etoile = test_role_lambda(prm);
    prm.lambda = lam_etoile;
    fprintf('\n-> lambda* retenu pour la suite : %g\n', lam_etoile);
    test_restauration(prm, 'fig1_restauration');
    test_bruit(prm);
    test_solveurs(prm);
    test_taille(prm);
    test_sparse_full(prm);
    test_bords(prm);
    test_structure(prm);
    fprintf('\n===== FIN : figures dans le dossier "%s" =====\n', prm.dossier);
end

%=====================================================================
%  T1 : restauration visuelle
%=====================================================================
function test_restauration(prm, nom_fig)
    f = charger_image(prm.chemin, prm.N);
    S = systeme_image(f, prm.sigma, prm.lambda, prm.bords, prm.graine);
    [U, it, p, t] = restaurer_cg(S, prm.tol, prm.itmax);
    fprintf('\n--- T1 : restauration (N=%d, sigma=%g, lambda=%g, bords=%s) ---\n', S.N, S.sigma, S.lambda, S.bords);
    fprintf('PSNR image bruitee   : %.2f dB\n', S.psnr_bruit);
    fprintf('PSNR image restauree : %.2f dB  (gain : %+.2f dB)\n', p, p - S.psnr_bruit);
    fprintf('CG : %d iterations, %.4f s\n', it, t);
    fig = figure('Name', 'Restauration', 'Position', [100 100 1200 420]);
    subplot(1,3,1); afficher_image(f, 'Image originale');
    subplot(1,3,2); afficher_image(S.g, sprintf('Image bruitée (σ = %g)\nPSNR = %.1f dB', S.sigma, S.psnr_bruit));
    subplot(1,3,3); afficher_image(U, sprintf('Image restaurée (λ = %g)\nPSNR = %.1f dB, %d itérations', S.lambda, p, it));
    enregistrer_figure(fig, nom_fig, prm.dossier);
end

%=====================================================================
%  T2 : role de lambda
%=====================================================================
function lam_etoile = test_role_lambda(prm)
    lambdas = [0.05 0.1 0.2 0.5 1 2 5 10 20];
    f = charger_image(prm.chemin, prm.N);
    L = laplacien_2d(prm.N, prm.bords);
    nl = numel(lambdas); P = zeros(1,nl); IT = zeros(1,nl); T = zeros(1,nl); Us = cell(1,nl);
    fprintf('\n--- T2 : role de lambda (N=%d, sigma=%g, bords=%s) ---\n', prm.N, prm.sigma, prm.bords);
    fprintf('%8s %12s %10s %10s\n', 'lambda', 'iterations', 'PSNR(dB)', 'temps(s)');
    for i = 1:nl
        S = systeme_image(f, prm.sigma, lambdas(i), prm.bords, prm.graine, L);
        [Us{i}, IT(i), P(i), T(i)] = restaurer_cg(S, prm.tol, prm.itmax);
        fprintf('%8g %12d %10.2f %10.4f\n', lambdas(i), IT(i), P(i), T(i));
    end
    [pmax, imax] = max(P); lam_etoile = lambdas(imax);
    fprintf('PSNR image bruitee : %.2f dB | meilleur lambda = %g (PSNR %.2f dB)\n', S.psnr_bruit, lam_etoile, pmax);

    montre = [0.2 1 10];
    fig = figure('Name', 'Role de lambda (images)', 'Position', [100 100 1500 360]);
    subplot(1,5,1); afficher_image(f, 'Image d''origine');
    subplot(1,5,2); afficher_image(S.g, sprintf('Image bruitée\nPSNR = %.1f dB', S.psnr_bruit));
    for k = 1:3
        i = find(abs(lambdas - montre(k)) < 1e-12, 1);
        subplot(1,5,2+k); afficher_image(Us{i}, sprintf('λ = %g\nPSNR = %.1f dB, %d it.', lambdas(i), P(i), IT(i)));
    end
    enregistrer_figure(fig, 'fig2_role_lambda', prm.dossier);

    fig = figure('Name', 'PSNR et iterations selon lambda', 'Position', [100 100 1000 380]);
    subplot(1,2,1); semilogx(lambdas, P, '-o', 'LineWidth', 1.5); hold on;
    semilogx(lambdas([1 end]), [S.psnr_bruit S.psnr_bruit], '--', 'Color', [0.5 0.5 0.5]);
    grid on; xlabel('λ'); ylabel('PSNR (dB)');
    title('Qualité en fonction de λ (pointillé : image bruitée)');
    subplot(1,2,2); semilogx(lambdas, IT, '-s', 'LineWidth', 1.5, 'Color', [0.85 0.4 0.1]);
    grid on; xlabel('λ'); ylabel('Itérations de CG'); title('Coût en fonction de λ');
    enregistrer_figure(fig, 'fig3_psnr_iterations', prm.dossier);
end

%=====================================================================
%  T3 : effet du bruit
%=====================================================================
function test_bruit(prm)
    sigmas = [0.05 0.1 0.2];
    lambdas = [0.05 0.1 0.2 0.5 1 2 5 10];
    f = charger_image(prm.chemin, prm.N);
    L = laplacien_2d(prm.N, prm.bords);
    fprintf('\n--- T3 : effet du bruit (N=%d, bords=%s) ---\n', prm.N, prm.bords);
    fprintf('%8s %14s %10s %16s %10s\n', 'sigma', 'PSNR bruit(dB)', 'lambda*', 'PSNR restaure', 'gain(dB)');
    fig = figure('Name', 'Effet du bruit', 'Position', [100 100 700 420]); hold on;
    coul = lines(numel(sigmas)); leg = cell(1, numel(sigmas));
    for s = 1:numel(sigmas)
        P = zeros(1, numel(lambdas));
        for i = 1:numel(lambdas)
            S = systeme_image(f, sigmas(s), lambdas(i), prm.bords, prm.graine, L);
            [~, ~, P(i)] = restaurer_cg(S, prm.tol, prm.itmax);
        end
        [pm, im] = max(P);
        fprintf('%8g %14.2f %10g %16.2f %10.2f\n', sigmas(s), S.psnr_bruit, lambdas(im), pm, pm - S.psnr_bruit);
        semilogx(lambdas, P, '-o', 'Color', coul(s,:), 'LineWidth', 1.5);
        leg{s} = sprintf('σ = %g', sigmas(s));
    end
    set(gca, 'XScale', 'log'); grid on; legend(leg, 'Location', 'best');
    xlabel('λ'); ylabel('PSNR (dB)'); title('PSNR selon λ pour trois niveaux de bruit');
    enregistrer_figure(fig, 'fig3b_effet_bruit', prm.dossier);
end

%=====================================================================
%  T4 : comparaison des solveurs
%=====================================================================
function test_solveurs(prm)
    close all;
    f = charger_image(prm.chemin, prm.N);
    S = systeme_image(f, prm.sigma, prm.lambda, prm.bords, prm.graine);
    fprintf('\n--- T4 : comparaison des solveurs (N=%d, n=%d, lambda=%g) ---\n', S.N, S.n, S.lambda);
    fprintf('Solution exacte du systeme (A\\b) en cours...\n');
    tic; uref = S.A \ S.b; t_dir = toc;
    M = struct('A', S.A, 'b', S.b, 'x_exact', uref, ...
        'nom', sprintf('debruitage N=%d, lambda=%g', S.N, S.lambda), 'n', S.n, 'sym', true, 'spd', true);
    p2 = prm; p2.x0 = S.b; p2.garder_hist = false;
    res = comparer_methodes(M, {'cg', 'pr_cg', 'bicg', 'bicgstab'}, {'sparse'}, p2);

    fprintf('\nPSNR de l''image restauree par chaque solveur (reference : image nette)\n');
    for i = 1:numel(res)
        R = res{i};
        if ~isempty(R.x_final)
            fprintf('  %-10s : %.3f dB\n', R.methode, psnr_image(reshape(R.x_final, S.N, S.N), S.f));
        else
            fprintf('  %-10s : (pas de solution : %s)\n', R.methode, R.statut);
        end
    end
    fprintf('  %-10s : %.3f dB   (A\\b : %.4f s, solution de reference)\n', 'direct', psnr_image(reshape(uref, S.N, S.N), S.f), t_dir);

    enregistrer_figures_nommees(prm.dossier, {'Convergence', 'fig4_residus'; ...
        'Erreur', 'fig4b_erreur_reelle'; 'Temps', 'fig5_cout_solveurs'});
end

%=====================================================================
%  T5 : effet de la taille
%=====================================================================
function test_taille(prm)
    Ns = [64 128 256 512];
    nN = numel(Ns);
    IT = zeros(2, nN); TT = zeros(3, nN);
    fprintf('\n--- T5 : effet de la taille (lambda=%g) ---\n', prm.lambda);
    fprintf('(les images plus petites ou plus grandes que la source sont redimensionnees : N grand mesure le COUT, pas plus de details)\n');
    fprintf('%6s %9s %8s %10s %8s %10s %10s\n', 'N', 'n', 'it(cg)', 't cg(s)', 'it(pr)', 't pr_cg(s)', 't A\b(s)');
    for k = 1:nN
        f = charger_image(prm.chemin, Ns(k));
        S = systeme_image(f, prm.sigma, prm.lambda, prm.bords, prm.graine);
        tic; uref = S.A \ S.b; TT(3,k) = toc;
        p2 = prm; p2.x0 = S.b;
        Rc = lancer_methode('cg', S.A, S.b, uref, p2);
        Rp = lancer_methode('pr_cg', S.A, S.b, uref, p2);
        IT(:,k) = [Rc.N; Rp.N]; TT(1,k) = Rc.temps_mur; TT(2,k) = Rp.temps_mur;
        fprintf('%6d %9d %8d %10.4f %8d %10.4f %10.4f\n', Ns(k), S.n, Rc.N, Rc.temps_mur, Rp.N, Rp.temps_mur, TT(3,k));
    end
    fig = figure('Name', 'Effet de la taille', 'Position', [100 100 1000 380]);
    subplot(1,2,1); plot(Ns, IT(1,:), '-o', Ns, IT(2,:), '-s', 'LineWidth', 1.5); grid on;
    xlabel('N (image N × N)'); ylabel('Itérations'); legend('cg', 'pr\_cg', 'Location', 'best');
    title('Itérations selon la taille');
    subplot(1,2,2); loglog(Ns.^2, TT(1,:), '-o', Ns.^2, TT(2,:), '-s', Ns.^2, TT(3,:), '-^', 'LineWidth', 1.5); grid on;
    xlabel('n = N^2 (nombre de pixels)'); ylabel('Temps mur (s)'); legend('cg', 'pr\_cg', 'A\\b', 'Location', 'northwest');
    title('Temps selon la taille');
    enregistrer_figure(fig, 'fig6_taille', prm.dossier);
end

%=====================================================================
%  T6 : creux contre plein
%=====================================================================
function test_sparse_full(prm)
    close all;
    N6 = 64;
    f = charger_image(prm.chemin, N6);
    S = systeme_image(f, prm.sigma, prm.lambda, prm.bords, prm.graine);
    fprintf('\n--- T6 : creux contre plein (N=%d, n=%d ; matrice pleine : %.0f Mo) ---\n', N6, S.n, S.n^2*8/1e6);
    fprintf('(a N=256 la matrice pleine occuperait %.1f Go : impossible)\n', 256^4*8/1e9);
    uref = S.A \ S.b;
    M = struct('A', S.A, 'b', S.b, 'x_exact', uref, 'nom', sprintf('debruitage N=%d, lambda=%g', N6, S.lambda), ...
        'n', S.n, 'sym', true, 'spd', true);
    p2 = prm; p2.x0 = S.b;
    comparer_methodes(M, {'cg', 'bicgstab'}, {'sparse', 'full'}, p2);
    enregistrer_figures_nommees(prm.dossier, {'Temps', 'fig7_sparse_full'});
end

%=====================================================================
%  T7 : bords Dirichlet / Neumann
%=====================================================================
function test_bords(prm)
    f = charger_image(prm.chemin, prm.N);
    N = prm.N; masque = true(N); masque(2:end-1, 2:end-1) = false;
    types = {'dirichlet', 'neumann'}; U = cell(1,2); P = zeros(1,2); EB = zeros(1,2); IT = zeros(1,2);
    fprintf('\n--- T7 : bords (N=%d, sigma=%g, lambda=%g) ---\n', N, prm.sigma, prm.lambda);
    for k = 1:2
        S = systeme_image(f, prm.sigma, prm.lambda, types{k}, prm.graine);
        [U{k}, IT(k), P(k)] = restaurer_cg(S, prm.tol, prm.itmax);
        EB(k) = sqrt(mean((U{k}(masque) - f(masque)).^2));
        fprintf('%-10s : PSNR %.2f dB | erreur RMS sur les pixels du bord : %.4f | %d iterations\n', types{k}, P(k), EB(k), IT(k));
    end
    fig = figure('Name', 'Bords', 'Position', [100 100 1300 420]);
    subplot(1,3,1); afficher_image(U{1}, sprintf('Bords de Dirichlet (noirs)\nPSNR = %.1f dB, erreur au bord = %.3f', P(1), EB(1)));
    subplot(1,3,2); afficher_image(U{2}, sprintf('Bords réfléchis (Neumann)\nPSNR = %.1f dB, erreur au bord = %.3f', P(2), EB(2)));
    subplot(1,3,3); imagesc(abs(U{1} - U{2})); colormap(gca, hot); colorbar; axis image off;
    title('Différence absolue entre les deux restaurations', 'FontSize', 9);
    enregistrer_figure(fig, 'fig8_bords', prm.dossier);
end

%=====================================================================
%  T8 : autre image
%=====================================================================
function test_autre_image(prm)
    s = strtrim(input('Chemin de l''image (Entree = annuler) : ', 's'));
    s = strrep(s, '"', '');
    if isempty(s), disp('  Annule.'); return; end
    prm.chemin = s;
    test_restauration(prm, 'fig10_autre_image');
end

%=====================================================================
%  Structure de la matrice
%=====================================================================
function test_structure(prm)
    N = 8;
    A = speye(N^2) + prm.lambda*laplacien_2d(N, prm.bords);
    fprintf('\n--- Structure de A pour une image %dx%d (lambda=%g) ---\n', N, N, prm.lambda);
    fprintf('n = %d | nnz = %d | densite = %.2f %% | symetrique : %d\n', N^2, nnz(A), 100*nnz(A)/N^4, norm(A - A', 1) < 1e-12);
    fig = figure('Name', 'Structure', 'Position', [100 100 520 520]);
    spy(A); title(sprintf('Structure de A (image %d×%d : %d inconnues, %d non nuls)', N, N, N^2, nnz(A)), 'FontSize', 9);
    enregistrer_figure(fig, 'fig9_structure', prm.dossier);
end

%=====================================================================
%  Utilitaire : enregistrer des figures retrouvees par leur nom
%=====================================================================
function enregistrer_figures_nommees(dossier, correspondance)
    fh = findall(0, 'Type', 'figure');
    for k = 1:size(correspondance, 1)
        for i = 1:numel(fh)
            nom_f = get(fh(i), 'Name');   % comparaison sur le debut du nom (independant des accents)
            if strncmp(nom_f, correspondance{k,1}, numel(correspondance{k,1}))
                enregistrer_figure(fh(i), correspondance{k,2}, dossier);
                break;
            end
        end
    end
end
