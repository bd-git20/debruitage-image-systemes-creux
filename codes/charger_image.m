function [f, source] = charger_image(chemin, N)
% CHARGER_IMAGE  Charge une image, la met en niveaux de gris, valeurs dans [0,1], taille N x N.
%   chemin vide -> 'cameraman.tif' (fournie avec la Image Processing Toolbox).
%   Si l'image est introuvable, une image synthetique est utilisee (avec un message).
    if nargin < 1 || isempty(chemin), chemin = 'cameraman.tif'; end
    source = chemin;
    try
        A = imread(chemin);
    catch
        fprintf('  [Info] Image "%s" introuvable : image synthetique utilisee.\n', chemin);
        f = image_synthetique(N); source = 'synthetique'; return;
    end
    if isa(A, 'uint8')
        A = double(A)/255;
    elseif isa(A, 'uint16')
        A = double(A)/65535;
    else
        A = double(A); if max(A(:)) > 1, A = A/255; end
    end
    if ndims(A) == 3                                   % couleur -> gris
        A = 0.2989*A(:,:,1) + 0.5870*A(:,:,2) + 0.1140*A(:,:,3);
    end
    [m, n] = size(A); s = min(m, n);                   % recadrage carre au centre
    r0 = floor((m-s)/2); c0 = floor((n-s)/2);
    A = A(r0+1:r0+s, c0+1:c0+s);
    if s ~= N, A = redimensionner(A, N); end
    f = min(max(A, 0), 1);
end
