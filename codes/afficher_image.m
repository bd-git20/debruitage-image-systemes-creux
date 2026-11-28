function afficher_image(I, titre)
% AFFICHER_IMAGE  Affiche une image en niveaux de gris (echelle fixe [0,1]), sans axes.
    imagesc(I, [0 1]); colormap(gray); axis image off; title(titre, 'FontSize', 9);
end
