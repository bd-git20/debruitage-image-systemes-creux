function B = redimensionner(A, N)
% REDIMENSIONNER  Redimensionne une image carree en N x N (imresize si disponible, sinon interp2).
    if exist('imresize', 'file')
        B = imresize(A, [N N]);
    else
        [m, n] = size(A);
        [X, Y] = meshgrid(linspace(1, n, N), linspace(1, m, N));
        B = interp2(A, X, Y, 'linear');
    end
    B = min(max(B, 0), 1);
end
