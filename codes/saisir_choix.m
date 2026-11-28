function idx = saisir_choix(titre, options, defaut)
    fprintf('\n%s\n', titre);
    for i = 1:numel(options)
        fprintf('  %d. %s\n', i, options{i});
    end
    idx = saisir_nombre('Votre choix', defaut);
    if idx < 1 || idx > numel(options) || idx ~= round(idx)
        disp('  Choix invalide -> valeur par défaut.');
        idx = defaut;
    end
end
