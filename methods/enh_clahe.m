function out = enh_clahe(I, clipLimit, numTiles)
%ENH_CLAHE  Contrast Limited Adaptive Histogram Equalization on the L channel
%   of CIE L*a*b* (Week 2 - Point Operations, Week 1 - Color Processing).
%   The image is split into tiles, each tile is equalized with a clipped
%   histogram (limits noise amplification) and tiles are bilinearly blended.
%
%   Author: Enes Ozdemir (own code)

if nargin < 2, clipLimit = 0.01;  end
if nargin < 3, numTiles  = [8 8]; end

lab = rgb2lab(I);
L = lab(:,:,1) / 100;                         % L* is in [0,100]
L = adapthisteq(L, 'ClipLimit', clipLimit, 'NumTiles', numTiles);
lab(:,:,1) = L * 100;
out = min(max(lab2rgb(lab), 0), 1);
end
