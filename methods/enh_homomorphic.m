function out = enh_homomorphic(I, gL, gH, D0, c)
%ENH_HOMOMORPHIC  Homomorphic filtering on the V channel
%   (Week 4 - Frequency Domain Filtering).
%   Same illumination-reflectance model as Retinex:  f = i * r
%       z = ln f = ln i + ln r
%       S(u,v) = H(u,v) Z(u,v)
%       H(u,v) = (gH - gL) [1 - exp(-c D^2(u,v) / D0^2)] + gL
%   gL < 1 attenuates slowly varying illumination (low frequencies),
%   gH > 1 boosts reflectance details (high frequencies).
%
%   Author: Enes Ozdemir (own code)

if nargin < 2, gL = 0.5; end
if nargin < 3, gH = 1.5; end
if nargin < 4, D0 = 30;  end
if nargin < 5, c  = 1;   end

hsv = rgb2hsv(I);
V = hsv(:,:,3);
[M, N] = size(V);

z  = log(V + 1e-3);
zp = padarray(z, [M N], 'symmetric', 'post');   % pad to 2M x 2N (avoid wrap-around)
[P, Q] = size(zp);

% frequency grid in un-shifted FFT order
u = [0:floor(P/2)-1, -ceil(P/2):-1];
v = [0:floor(Q/2)-1, -ceil(Q/2):-1];
[Vg, Ug] = meshgrid(v, u);
D2 = Ug.^2 + Vg.^2;

H = (gH - gL) .* (1 - exp(-c * D2 / D0^2)) + gL;

s = real(ifft2(H .* fft2(zp)));
g = exp(s(1:M, 1:N));

g = rescale(g);
g = imadjust(g, stretchlim(g, [0.01 0.99]), []);

out = restore_color(I, V, g);
end
