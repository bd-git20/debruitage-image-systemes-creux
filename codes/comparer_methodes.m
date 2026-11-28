function res = comparer_methodes(M, methodes, formats, prm)
% methodes : cellule de noms ; formats : {'sparse'} et/ou {'full'}
    res = {};
    for f = 1:numel(formats)
        if strcmp(formats{f}, 'full'), Af = full(M.A); else, Af = M.A; end
        for m = 1:numel(methodes)
            if strcmp(methodes{m}, 'pr_cg') && strcmp(formats{f}, 'full')
                fprintf('  pr_cg ignoré en format full (ichol exige une matrice creuse).\n');
                continue;
            end
            fprintf('  -> %s (%s) ...\n', methodes{m}, formats{f});
            R = lancer_methode(methodes{m}, Af, M.b, M.x_exact, prm);
            R.format = formats{f};
            res{end+1} = R; %#ok<AGROW>
        end
    end
    afficher_tableau(M, res);
    tracer_comparaison(M, res);
end

function afficher_tableau(M, res)
    fprintf('\nMatrice : %s (n = %d)\n', M.nom, M.n);
    fprintf('%-10s %-7s %6s %13s %13s %11s %11s  %s\n', 'Methode', 'Format', 'Iter', ...
        'CPU(s)', 'Mur(s)', 'Res.vrai', 'Err.rel', 'Statut');
    for i = 1:numel(res)
        R = res{i};
        fprintf('%-10s %-7s %6d %13.6e %13.6e %11.3e %11.3e  %s\n', R.methode, R.format, ...
            R.N, R.temps_cpu, R.temps_mur, R.res_vrai, R.err_finale, R.statut);
    end
end

function tracer_comparaison(M, res)
    ok = cellfun(@(R) ~isempty(R.nr), res);
    res = res(ok);
    if isempty(res), return; end
    noms = cellfun(@(R) R.methode, res, 'UniformOutput', false);
    [~, ~, ic] = unique(noms);
    coul = lines(max(ic));
    etiq = cell(1, numel(res));

    % 1. Résidus
    figure('Name', 'Convergence des résidus'); hold on;
    for i = 1:numel(res)
        R = res{i};
        ls = '-'; if strcmp(R.format, 'full'), ls = '--'; end
        plot(1:R.N, R.nr_rel, ls, 'Color', coul(ic(i),:), 'LineWidth', 1.5);
        etiq{i} = sprintf('%s (%s)', R.methode, R.format);
    end
    plot([1 max(cellfun(@(R) R.N, res))], [res{1}.tol res{1}.tol], 'k:');
    set(gca, 'YScale', 'log'); grid on;
    legend([etiq, {'tol'}], 'Interpreter', 'none');
    xlabel('Itération k'); ylabel('||r_k|| / ||r_0||');
    title(['Évolution du résidu : ' M.nom], 'Interpreter', 'none');

    % 2. Erreurs réelles (méthodes avec historique)
    avec = find(cellfun(@(R) ~isempty(R.err_hist), res));
    if ~isempty(avec)
        figure('Name', 'Erreur réelle'); hold on;
        for i = avec
            R = res{i};
            ls = '-'; if strcmp(R.format, 'full'), ls = '--'; end
            plot(0:R.N, R.err_hist, ls, 'Color', coul(ic(i),:), 'LineWidth', 1.5);
        end
        set(gca, 'YScale', 'log'); grid on;
        legend(etiq(avec), 'Interpreter', 'none');
        xlabel('Itération k'); ylabel('||x_k - x_{exact}|| / ||x_{exact}||');
        title('Erreur réelle (solution exacte connue)');
    end

    % 3. Temps CPU et itérations
    figure('Name', 'Temps et itérations');
    subplot(1,2,1); bar(cellfun(@(R) R.temps_cpu, res));
    set(gca, 'XTick', 1:numel(res), 'XTickLabel', etiq, 'XTickLabelRotation', 30);
    ylabel('Temps CPU (s)'); title('Temps CPU'); grid on;
    subplot(1,2,2); bar(cellfun(@(R) R.N, res));
    set(gca, 'XTick', 1:numel(res), 'XTickLabel', etiq, 'XTickLabelRotation', 30);
    ylabel('Itérations'); title('Nombre d''itérations'); grid on;
end
