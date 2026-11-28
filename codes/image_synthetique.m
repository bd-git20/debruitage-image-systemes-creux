function f = image_synthetique(N)
% IMAGE_SYNTHETIQUE  Image de test (degrade, disque, rectangle, bande rayee), valeurs dans [0,1].
% Utilisee uniquement si aucune image reelle n'est disponible.
    [X, Y] = meshgrid(linspace(0,1,N));
    f = 0.25 + 0.35*X;
    f(((X-0.3).^2 + (Y-0.35).^2) < 0.04) = 0.85;
    f(Y > 0.6 & Y < 0.85 & X > 0.5 & X < 0.9) = 0.15;
    f = f + 0.08*sin(2*pi*8*X).*(Y > 0.85);
    f = min(max(f, 0), 1);
end
