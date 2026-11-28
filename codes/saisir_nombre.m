function val = saisir_nombre(msg, defaut)
% Entrée seule = valeur par défaut
    s = input(sprintf('%s [%g] : ', msg, defaut), 's');
    if isempty(strtrim(s))
        val = defaut;
    else
        val = str2double(s);
        if isnan(val)
            disp('  Entrée invalide -> valeur par défaut utilisée.');
            val = defaut;
        end
    end
end
