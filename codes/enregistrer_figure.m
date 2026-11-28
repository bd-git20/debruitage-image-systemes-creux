function enregistrer_figure(fig, nom, dossier)
% ENREGISTRER_FIGURE  Enregistre une figure en PNG (200 dpi) dans le dossier de resultats.
    if ~exist(dossier, 'dir'), mkdir(dossier); end
    chemin = fullfile(dossier, [nom '.png']);
    try
        exportgraphics(fig, chemin, 'Resolution', 200);
    catch
        print(fig, chemin, '-dpng', '-r200');
    end
    fprintf('  -> figure enregistree : %s\n', chemin);
end
