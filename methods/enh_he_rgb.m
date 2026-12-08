function out = enh_he_rgb(I)
%ENH_HE_RGB  Naive global Histogram Equalization applied to each RGB channel
%   independently (Week 2 - Point Operations).
%   Kept as a "what NOT to do" baseline: equalizing R, G, B separately
%   changes their ratios and therefore shifts hue (Week 1 - Color Processing).
%
%   I   : RGB image, double in [0,1]
%   out : enhanced RGB image, double in [0,1]
%
%   Author: Enes Ozdemir (own code)

out = zeros(size(I));
for c = 1:3
    out(:,:,c) = histeq(I(:,:,c));
end
end
