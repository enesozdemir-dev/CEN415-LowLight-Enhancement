function out = enh_he(I)
%ENH_HE  Global Histogram Equalization on the brightness (V) channel of HSV
%   (Week 2 - Point Operations, Week 1 - Color Processing).
%   Hue and saturation are kept, so colors are not distorted the way
%   per-channel RGB equalization distorts them.
%
%   T(r_k) = sum_{j=0..k} p_r(r_j)     (cumulative histogram mapping)
%
%   Author: Enes Ozdemir (own code)

hsv = rgb2hsv(I);
hsv(:,:,3) = histeq(hsv(:,:,3));
out = hsv2rgb(hsv);
end
