function out = enh_msr(I, sigmas)
%ENH_MSR  Multi-Scale Retinex (MSR) on the V channel (Week 3 - Spatial Filtering).
%   Retinex model:  I(x,y) = R(x,y) * L(x,y)
%   The illumination L is estimated with Gaussian low-pass filters at several
%   scales; reflectance is recovered in the log domain:
%       R_MSR = sum_k w_k [ log V - log(G_sigma_k * V) ],   w_k = 1/K
%   This is the classical counterpart of the Retinex idea that
%   Retinexformer [Cai et al., ICCV 2023] builds on.
%
%   Author: Enes Ozdemir (own code)

if nargin < 2, sigmas = [15 80 250]; end

hsv = rgb2hsv(I);
V = hsv(:,:,3);
logV = log(V + 1e-3);

R = zeros(size(V));
for s = sigmas
    Lest = imgaussfilt(V, s, 'Padding', 'symmetric');   % illumination estimate
    R = R + (logV - log(Lest + 1e-3));
end
R = R / numel(sigmas);

% map log-reflectance back to [0,1] with 1%/99% saturation
R = rescale(R);
R = imadjust(R, stretchlim(R, [0.01 0.99]), []);

out = restore_color(I, V, R);
end
