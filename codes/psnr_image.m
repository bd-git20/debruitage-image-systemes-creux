function p = psnr_image(u, f)
% PSNR_IMAGE  PSNR (en dB) entre une image restauree u et l'image nette f (valeurs dans [0,1]).
%   PSNR = 10*log10(1/MSE),  MSE = moyenne des carres des ecarts pixel par pixel.
    e = mean((u(:) - f(:)).^2);
    if e == 0, p = Inf; else, p = 10*log10(1/e); end
end
