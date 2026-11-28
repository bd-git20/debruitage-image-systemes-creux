function L = laplacien_2d(N, bords)
% LAPLACIEN_2D  Matrice creuse du Laplacien discret 2D (5 points) pour une image N x N.
%   bords = 'neumann'   : bords reflechis (l'image se prolonge par symetrie)
%   bords = 'dirichlet' : image entouree de pixels noirs (= gallery('poisson',N))
% Les pixels sont numerotes colonne par colonne : pixel (i,j) -> k = i + N*(j-1).
    if nargin < 2, bords = 'neumann'; end
    e = ones(N,1);
    T = spdiags([-e 2*e -e], -1:1, N, N);      % matrice 1D : 2 sur la diagonale, -1 voisins
    switch lower(bords)
        case 'neumann'
            T(1,1) = 1;  T(N,N) = 1;           % aux extremites : 1 seul voisin
        case 'dirichlet'
            % rien : diagonale = 2 partout
        otherwise
            error('Type de bords inconnu : %s (neumann ou dirichlet)', bords);
    end
    L = kron(speye(N), T) + kron(T, speye(N)); % somme des differences verticales et horizontales
end
